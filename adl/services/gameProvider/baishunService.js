import crypto from 'crypto';
import axios from 'axios';
import pool from '../../config/db.js';
import {
  BAISHUN_ERROR,
  generateBaishunSignature,
  generateSignatureNonce,
  getBaishunConfig,
} from './baishunConfigService.js';

const SS_TOKEN_TTL_MS = 24 * 60 * 60 * 1000; // 24 hours
const AUTH_CODE_TTL_SEC = 120; // 2 minutes for one-time handshake

const BOT_MSG_TYPES = new Set([
  'robot_bet',
  'robot_result',
  'crash_robot_result',
  'robot_top_jackpot',
]);

async function fetchUserProfileAndBalance(connOrPool, userId) {
  const [users] = await connOrPool.query(
    `SELECT id, username, name, first_name, avatar_url, status, deleted_at
     FROM users WHERE id = ? LIMIT 1`,
    [userId]
  );

  if (!users.length) {
    return { error: BAISHUN_ERROR.DATA_ERROR, message: 'User not found' };
  }

  const user = users[0];
  if (user.deleted_at !== null || Number(user.status) === 0) {
    return { error: BAISHUN_ERROR.USER_BANNED, message: 'User banned' };
  }

  const [wallets] = await connOrPool.query(
    'SELECT golds, diamonds FROM user_wallets WHERE user_id = ? LIMIT 1',
    [userId]
  );

  // App's getWalletByUser exposes (golds + diamonds) as unified Diamonds/Coins balance
  const balance = wallets.length
    ? Number(wallets[0].diamonds || 0) + Number(wallets[0].golds || 0)
    : 0;
  const displayName =
    user.name || user.first_name || user.username || `User_${user.id}`;

  return {
    user_id: String(user.id),
    user_name: displayName,
    user_avatar: user.avatar_url || '',
    balance,
    user_type: 1,
  };
}

/**
 * 1. Issue a one-time authentication code for Flutter -> H5 getConfig()
 */
export async function issueAuthCode(userId, gameId, roomId = '') {
  const code = crypto.randomBytes(24).toString('base64url');
  await pool.query(
    `INSERT INTO baishun_auth_codes (code, user_id, game_id, room_id, expires_at)
     VALUES (?, ?, ?, ?, DATE_ADD(NOW(), INTERVAL ? SECOND))`,
    [code, userId, Number(gameId), String(roomId || ''), AUTH_CODE_TTL_SEC]
  );
  return code;
}

/**
 * 2. /v1/api/get_sstoken
 * Atomically consumes one-time code and returns ss_token + expire_date + user_info
 */
export async function consumeAuthCodeAndIssueSSToken({ userId, code }) {
  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();

    const [codes] = await conn.query(
      `SELECT code, user_id, game_id, used_at, expires_at
       FROM baishun_auth_codes
       WHERE code = ? AND user_id = ? FOR UPDATE`,
      [String(code), userId]
    );

    if (!codes.length) {
      await conn.rollback();
      return { error: BAISHUN_ERROR.DATA_ERROR, message: 'Invalid auth code' };
    }

    const record = codes[0];
    if (record.used_at !== null || new Date(record.expires_at).getTime() <= Date.now()) {
      await conn.rollback();
      return {
        error: BAISHUN_ERROR.DATA_ERROR,
        message: 'Auth code already used or expired',
      };
    }

    await conn.query('UPDATE baishun_auth_codes SET used_at = NOW() WHERE code = ?', [
      record.code,
    ]);

    const userProfile = await fetchUserProfileAndBalance(conn, userId);
    if (userProfile.error) {
      await conn.rollback();
      return userProfile;
    }

    const ssToken = crypto.randomBytes(32).toString('hex');
    const expireDate = Date.now() + SS_TOKEN_TTL_MS;

    await conn.query(
      `INSERT INTO baishun_ss_tokens (ss_token, user_id, game_id, expire_date)
       VALUES (?, ?, ?, ?)`,
      [ssToken, userId, Number(record.game_id || 0), expireDate]
    );

    await conn.commit();

    return {
      error: BAISHUN_ERROR.SUCCESS,
      data: {
        ss_token: ssToken,
        expire_date: expireDate,
      },
      user_info: {
        user_id: userProfile.user_id,
        user_name: userProfile.user_name,
        user_avatar: userProfile.user_avatar,
        balance: userProfile.balance,
      },
    };
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
}

/**
 * 3. /v1/api/get_user_info
 */
export async function getUserInfoBySSToken({ userId, ssToken, gameId }) {
  const [tokens] = await pool.query(
    `SELECT ss_token, expire_date FROM baishun_ss_tokens
     WHERE ss_token = ? AND user_id = ? LIMIT 1`,
    [String(ssToken), userId]
  );

  if (!tokens.length || Number(tokens[0].expire_date) <= Date.now()) {
    return {
      error: BAISHUN_ERROR.DATA_ERROR,
      message: 'Invalid or expired ss_token',
    };
  }

  if (gameId) {
    const [games] = await pool.query(
      'SELECT is_enabled, is_maintenance FROM baishun_games WHERE game_id = ? LIMIT 1',
      [Number(gameId)]
    );
    if (games.length && Number(games[0].is_maintenance) === 1) {
      return {
        error: BAISHUN_ERROR.GAME_MAINTENANCE,
        message: 'Game under maintenance',
      };
    }
  }

  const userProfile = await fetchUserProfileAndBalance(pool, userId);
  if (userProfile.error) {
    return userProfile;
  }

  return {
    error: BAISHUN_ERROR.SUCCESS,
    data: userProfile,
  };
}

/**
 * 4. /v1/api/update_sstoken
 */
export async function refreshSSToken({ userId, ssToken, gameId }) {
  const [tokens] = await pool.query(
    `SELECT ss_token FROM baishun_ss_tokens
     WHERE ss_token = ? AND user_id = ? LIMIT 1`,
    [String(ssToken), userId]
  );

  if (!tokens.length) {
    return { error: BAISHUN_ERROR.DATA_ERROR, message: 'Invalid ss_token' };
  }

  const newToken = crypto.randomBytes(32).toString('hex');
  const newExpireDate = Date.now() + SS_TOKEN_TTL_MS;

  await pool.query(
    `INSERT INTO baishun_ss_tokens (ss_token, user_id, game_id, expire_date)
     VALUES (?, ?, ?, ?)`,
    [newToken, userId, Number(gameId || 0), newExpireDate]
  );

  return {
    error: BAISHUN_ERROR.SUCCESS,
    data: {
      ss_token: newToken,
      expire_date: newExpireDate,
    },
  };
}

/**
 * 5. /v1/api/change_balance
 * Concurrency-safe (SELECT ... FOR UPDATE) + Idempotent on order_id
 */
export async function changeBalance(payload, io = null) {
  const {
    user_id: rawUserId,
    ss_token: ssToken,
    currency_diff: rawDiff,
    diff_msg: diffMsg,
    game_id: gameId,
    game_round_id: gameRoundId = '',
    room_id: roomId = '',
    change_time_at: changeTimeAt = null,
    order_id: orderId,
    extend = null,
    msg_type: msgType = '',
    currency_type: currencyType = null,
  } = payload;

  // Bot messages should never alter a real user's wallet
  if (msgType && BOT_MSG_TYPES.has(String(msgType))) {
    return {
      error: BAISHUN_ERROR.SUCCESS,
      data: { currency_balance: 0 },
    };
  }

  if (!orderId || !rawUserId || !ssToken || rawDiff === undefined || !diffMsg) {
    return { error: BAISHUN_ERROR.DATA_ERROR, message: 'Missing required fields' };
  }

  const userId = Number(rawUserId);
  const diff = Math.trunc(Number(rawDiff));
  if (!Number.isFinite(diff)) {
    return { error: BAISHUN_ERROR.DATA_ERROR, message: 'Invalid currency_diff' };
  }

  const [tokens] = await pool.query(
    `SELECT ss_token FROM baishun_ss_tokens
     WHERE ss_token = ? AND user_id = ? LIMIT 1`,
    [String(ssToken), userId]
  );
  if (!tokens.length) {
    return { error: BAISHUN_ERROR.DATA_ERROR, message: 'Invalid ss_token' };
  }

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();

    // Idempotency check (handles settlement retries with identical order_id)
    const [existingOrders] = await conn.query(
      'SELECT balance_after FROM baishun_balance_orders WHERE order_id = ? LIMIT 1',
      [String(orderId)]
    );
    if (existingOrders.length) {
      await conn.rollback();
      return {
        error: BAISHUN_ERROR.SUCCESS,
        data: { currency_balance: Number(existingOrders[0].balance_after) },
      };
    }

    // Ensure wallet row exists, then lock it
    await conn.query(
      'INSERT IGNORE INTO user_wallets (user_id, golds, diamonds) VALUES (?, 0, 0)',
      [userId]
    );

    const [wallets] = await conn.query(
      'SELECT golds, diamonds FROM user_wallets WHERE user_id = ? FOR UPDATE',
      [userId]
    );

    const goldsBefore = wallets.length ? Number(wallets[0].golds || 0) : 0;
    const diamondsBefore = wallets.length ? Number(wallets[0].diamonds || 0) : 0;
    const balanceBefore = goldsBefore + diamondsBefore;

    if (diff < 0 && balanceBefore < Math.abs(diff)) {
      await conn.rollback();
      return {
        error: BAISHUN_ERROR.INSUFFICIENT_BALANCE,
        message: 'Insufficient balance',
      };
    }

    let goldsAfter = goldsBefore;
    let diamondsAfter = diamondsBefore;
    let diamondDelta = 0;
    let goldDelta = 0;

    if (diff < 0) {
      const debitAmount = Math.abs(diff);
      const fromDiamonds = Math.min(diamondsBefore, debitAmount);
      const fromGolds = debitAmount - fromDiamonds;
      diamondsAfter = diamondsBefore - fromDiamonds;
      goldsAfter = goldsBefore - fromGolds;
      diamondDelta = -fromDiamonds;
      goldDelta = -fromGolds;
    } else if (diff > 0) {
      diamondsAfter = diamondsBefore + diff;
      diamondDelta = diff;
    }

    const balanceAfter = goldsAfter + diamondsAfter;

    await conn.query(
      'UPDATE user_wallets SET golds = ?, diamonds = ? WHERE user_id = ?',
      [goldsAfter, diamondsAfter, userId]
    );

    const resolvedCurrencyType =
      currencyType !== null && currencyType !== undefined ? Number(currencyType) : 2;

    const [orderRes] = await conn.query(
      `INSERT INTO baishun_balance_orders
       (order_id, user_id, game_id, room_id, game_round_id, diff_msg, currency_diff, balance_before, balance_after, currency_type, msg_type, extend, change_time_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        String(orderId),
        userId,
        Number(gameId || 0),
        String(roomId || ''),
        gameRoundId ? String(gameRoundId) : null,
        String(diffMsg),
        diff,
        balanceBefore,
        balanceAfter,
        resolvedCurrencyType,
        msgType ? String(msgType) : null,
        extend ? (typeof extend === 'string' ? extend : JSON.stringify(extend)) : null,
        changeTimeAt ? Number(changeTimeAt) : null,
      ]
    );

    const txReason = `BAISHUN ${diffMsg} (Game #${gameId || 0}, Order ${orderId})`.slice(0, 100);
    if (diamondDelta !== 0) {
      await conn.query(
        `INSERT INTO diamond_transactions (user_id, type, diamonds, reason, reference_id, reference_type)
         VALUES (?, ?, ?, ?, ?, 'baishun_game')`,
        [
          userId,
          diamondDelta < 0 ? 'debit' : 'credit',
          Math.abs(diamondDelta),
          txReason,
          orderRes.insertId,
        ]
      );
    }
    if (goldDelta !== 0) {
      await conn.query(
        `INSERT INTO gold_transactions (user_id, type, golds, reason, reference_id, reference_type)
         VALUES (?, ?, ?, ?, ?, 'baishun_game')`,
        [
          userId,
          goldDelta < 0 ? 'debit' : 'credit',
          Math.abs(goldDelta),
          txReason,
          orderRes.insertId,
        ]
      );
    }

    await conn.commit();

    if (io) {
      io.to(`user_${userId}`).emit('wallet_balance_updated', {
        userId,
        golds: goldsAfter,
        diamonds: diamondsAfter,
        balance: balanceAfter,
        source: 'baishun_game',
      });
    }

    return {
      error: BAISHUN_ERROR.SUCCESS,
      data: { currency_balance: balanceAfter },
    };
  } catch (err) {
    await conn.rollback();
    if (err.code === 'ER_DUP_ENTRY') {
      const [existing] = await pool.query(
        'SELECT balance_after FROM baishun_balance_orders WHERE order_id = ? LIMIT 1',
        [String(orderId)]
      );
      if (existing.length) {
        return {
          error: BAISHUN_ERROR.SUCCESS,
          data: { currency_balance: Number(existing[0].balance_after) },
        };
      }
    }
    throw err;
  } finally {
    conn.release();
  }
}

/**
 * 6. Outbound Signed Request Helper to BAISHUN Backend (Section 4)
 */
async function callBaishunApi(endpoint, extraParams = {}) {
  const config = await getBaishunConfig();
  if (!config.app_id || !config.app_key || !config.app_channel) {
    throw new Error('BAISHUN credentials (app_id, app_channel, app_key) are not configured');
  }

  const signatureNonce = generateSignatureNonce();
  const timestamp = Math.floor(Date.now() / 1000);
  const signature = generateBaishunSignature(signatureNonce, config.app_key, timestamp);

  const body = {
    app_channel: config.app_channel,
    app_id: config.app_id,
    signature_nonce: signatureNonce,
    timestamp,
    signature,
    ...extraParams,
  };

  const url = `${config.api_base_url}${endpoint}`;
  const response = await axios.post(url, body, {
    headers: { 'Content-Type': 'application/json' },
    timeout: 10000,
  });

  return response.data;
}

export async function fetchGameListFromBaishun(gameListType = 3) {
  return callBaishunApi('/v1/api/gamelist', {
    game_list_type: Number(gameListType),
  });
}

export async function fetchOneGameInfoFromBaishun(gameId) {
  return callBaishunApi('/v1/api/one_game_info', {
    game_id: Number(gameId),
  });
}

export async function fetchBuyInBalanceFromBaishun(userId) {
  return callBaishunApi('/v2/api/balance_info', {
    user_id: String(userId),
  });
}

/**
 * Sync games from BAISHUN /v1/api/gamelist into baishun_games table
 */
export async function syncGamesFromBaishun(gameListType = 3) {
  const result = await fetchGameListFromBaishun(gameListType);
  if (Number(result?.code) !== 0 || !Array.isArray(result?.data)) {
    throw new Error(result?.msg || result?.message || 'Failed to fetch BAISHUN game list');
  }

  let syncedCount = 0;
  for (const g of result.data) {
    await pool.query(
      `INSERT INTO baishun_games
       (game_id, name, preview_url, game_version, download_url, game_modes, game_orientation, safe_height, venue_levels)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE
         name = VALUES(name),
         preview_url = VALUES(preview_url),
         game_version = VALUES(game_version),
         download_url = VALUES(download_url),
         game_modes = VALUES(game_modes),
         game_orientation = VALUES(game_orientation),
         safe_height = VALUES(safe_height),
         venue_levels = VALUES(venue_levels)`,
      [
        Number(g.game_id),
        String(g.name || `Game ${g.game_id}`),
        g.preview_url || null,
        g.game_version || null,
        g.download_url || null,
        JSON.stringify(g.game_mode || [2, 3]),
        Number(g.game_orientation || 1),
        Number(g.safe_height || 0),
        JSON.stringify(g.venue_level || [0]),
      ]
    );
    syncedCount += 1;
  }

  return { syncedCount, games: result.data };
}

/**
 * 7. App-facing methods for Flutter
 */
export async function getEnabledGames() {
  const [rows] = await pool.query(
    `SELECT game_id, name, preview_url, game_version, download_url,
            game_modes, game_orientation, safe_height, venue_levels,
            default_game_mode, default_scene_mode, is_maintenance
     FROM baishun_games
     WHERE is_enabled = 1
     ORDER BY sort_order ASC, id ASC`
  );
  return rows;
}

export async function createLaunchSession({ userId, gameId, roomId = '', language = null, gameMode = null }) {
  const config = await getBaishunConfig();
  if (!config.is_active || !config.app_id || !config.app_channel) {
    throw new Error('BAISHUN gaming is not active or configured');
  }

  const [games] = await pool.query(
    'SELECT * FROM baishun_games WHERE game_id = ? LIMIT 1',
    [Number(gameId)]
  );
  if (!games.length || Number(games[0].is_enabled) !== 1) {
    throw new Error('Game not found or disabled');
  }

  const game = games[0];
  if (Number(game.is_maintenance) === 1) {
    throw new Error('Game is currently under maintenance');
  }

  const code = await issueAuthCode(userId, gameId, roomId);

  return {
    gameId: Number(game.game_id),
    name: game.name,
    downloadUrl: game.download_url,
    gameVersion: game.game_version || '1.0.0',
    gameOrientation: Number(game.game_orientation || 1),
    safeHeight: Number(game.safe_height || 0),
    config: {
      appChannel: config.app_channel,
      appId: config.app_id,
      userId: String(userId),
      code,
      roomId: String(roomId || ''),
      gameMode: String(gameMode || game.default_game_mode || '3'),
      language: String(language || config.default_language || '2'),
      gameConfig: {
        sceneMode: Number(game.default_scene_mode || 0),
        currencyIcon: config.currency_icon_url,
      },
      gsp: config.gsp,
    },
  };
}

