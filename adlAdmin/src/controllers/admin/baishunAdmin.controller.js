import crypto from 'crypto';
import axios from 'axios';
import pool from '../../config/db.js';

/**
 * Generate BAISHUN MD5 signature: md5(signatureNonce + appKey + timestamp)
 */
function generateBaishunSignature(signatureNonce, appKey, timestamp) {
  return crypto
    .createHash('md5')
    .update(`${signatureNonce}${appKey}${timestamp}`, 'utf8')
    .digest('hex')
    .toLowerCase();
}

/**
 * GET /admin/games/baishun/settings
 */
export const baishunSettingsPage = async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM baishun_config WHERE id = 1 LIMIT 1');
    const config = rows[0] || {
      env: 'test',
      api_base_url: 'https://game-cn-test.jieyou.shop',
      app_id: 0,
      app_channel: '',
      app_key: '',
      gsp: 101,
      currency_icon_url: '',
      default_language: '2',
      is_active: 1,
    };

    res.render('admin/games/baishun-settings', {
      pageTitle: 'BAISHUN Provider Settings',
      activePage: 'baishun_settings',
      config,
      flash: req.flash ? req.flash() : {},
    });
  } catch (error) {
    console.error('Error loading BAISHUN settings:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

/**
 * POST /admin/games/baishun/settings/update
 */
export const updateBaishunConfig = async (req, res) => {
  try {
    const {
      env,
      api_base_url,
      app_id,
      app_channel,
      app_key,
      gsp,
      currency_icon_url,
      default_language,
      is_active,
    } = req.body;

    const cleanUrl = String(api_base_url || 'https://game-cn-test.jieyou.shop')
      .trim()
      .replace(/\/+$/, '');
    const activeFlag = is_active === '1' || is_active === 'on' || is_active === true ? 1 : 0;

    // Only update app_key if a new non-empty value was submitted
    if (app_key && String(app_key).trim() !== '') {
      await pool.query(
        `UPDATE baishun_config
         SET env = ?, api_base_url = ?, app_id = ?, app_channel = ?, app_key = ?,
             gsp = ?, currency_icon_url = ?, default_language = ?, is_active = ?
         WHERE id = 1`,
        [
          env === 'prod' ? 'prod' : 'test',
          cleanUrl,
          Number(app_id || 0),
          String(app_channel || '').trim(),
          String(app_key).trim(),
          Number(gsp || 101),
          String(currency_icon_url || '').trim(),
          String(default_language || '2').trim(),
          activeFlag,
        ]
      );
    } else {
      await pool.query(
        `UPDATE baishun_config
         SET env = ?, api_base_url = ?, app_id = ?, app_channel = ?,
             gsp = ?, currency_icon_url = ?, default_language = ?, is_active = ?
         WHERE id = 1`,
        [
          env === 'prod' ? 'prod' : 'test',
          cleanUrl,
          Number(app_id || 0),
          String(app_channel || '').trim(),
          Number(gsp || 101),
          String(currency_icon_url || '').trim(),
          String(default_language || '2').trim(),
          activeFlag,
        ]
      );
    }

    if (req.toast) {
      req.toast('success', 'BAISHUN configuration updated successfully!');
    }
    res.redirect('/admin/games/baishun/settings');
  } catch (error) {
    console.error('Error updating BAISHUN config:', error);
    if (req.toast) req.toast('error', error.message);
    res.redirect('/admin/games/baishun/settings');
  }
};

/**
 * GET /admin/games/baishun
 */
export const baishunGamesPage = async (req, res) => {
  try {
    const [games] = await pool.query(
      'SELECT * FROM baishun_games ORDER BY sort_order ASC, id ASC'
    );

    res.render('admin/games/baishun-games', {
      pageTitle: 'BAISHUN Games Catalog',
      activePage: 'baishun_games',
      games,
      flash: req.flash ? req.flash() : {},
    });
  } catch (error) {
    console.error('Error loading BAISHUN games:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

/**
 * POST /admin/games/baishun/sync
 * Calls BAISHUN /v1/api/gamelist and upserts into baishun_games
 */
export const syncBaishunGames = async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM baishun_config WHERE id = 1 LIMIT 1');
    const config = rows[0];
    if (!config || !config.app_id || !config.app_channel || !config.app_key) {
      if (req.toast) req.toast('error', 'Please configure App ID, App Channel, and App Key first.');
      return res.redirect('/admin/games/baishun/settings');
    }

    const gameListType = Number(req.body?.game_list_type || 3);
    const nonce = crypto.randomBytes(8).toString('hex');
    const timestamp = Math.floor(Date.now() / 1000);
    const signature = generateBaishunSignature(nonce, config.app_key, timestamp);

    const apiUrl = `${config.api_base_url.replace(/\/+$/, '')}/v1/api/gamelist`;
    const response = await axios.post(
      apiUrl,
      {
        game_list_type: gameListType,
        app_channel: config.app_channel,
        app_id: Number(config.app_id),
        signature_nonce: nonce,
        timestamp,
        signature,
      },
      { headers: { 'Content-Type': 'application/json' }, timeout: 10000 }
    );

    const result = response.data;
    if (Number(result?.code) !== 0 || !Array.isArray(result?.data)) {
      throw new Error(result?.msg || result?.message || 'BAISHUN API returned an error');
    }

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
    }

    if (req.toast) {
      req.toast('success', `Synced ${result.data.length} games from BAISHUN successfully!`);
    }
    res.redirect('/admin/games/baishun');
  } catch (error) {
    console.error('Error syncing BAISHUN games:', error);
    if (req.toast) req.toast('error', `Sync failed: ${error.message}`);
    res.redirect('/admin/games/baishun');
  }
};

/**
 * POST /admin/games/baishun/game/update
 */
export const updateBaishunGame = async (req, res) => {
  try {
    const {
      game_id,
      is_enabled,
      is_maintenance,
      default_game_mode,
      default_scene_mode,
      sort_order,
    } = req.body;

    await pool.query(
      `UPDATE baishun_games
       SET is_enabled = ?, is_maintenance = ?, default_game_mode = ?,
           default_scene_mode = ?, sort_order = ?
       WHERE game_id = ?`,
      [
        is_enabled === '1' || is_enabled === 'on' ? 1 : 0,
        is_maintenance === '1' || is_maintenance === 'on' ? 1 : 0,
        String(default_game_mode || '3'),
        Number(default_scene_mode || 0),
        Number(sort_order || 0),
        Number(game_id),
      ]
    );

    if (req.toast) req.toast('success', `Game #${game_id} updated.`);
    res.redirect('/admin/games/baishun');
  } catch (error) {
    console.error('Error updating BAISHUN game:', error);
    if (req.toast) req.toast('error', error.message);
    res.redirect('/admin/games/baishun');
  }
};

/**
 * GET /admin/games/baishun/transactions
 */
export const baishunTransactionsPage = async (req, res) => {
  try {
    const page = parseInt(req.query.page, 10) || 1;
    const limit = 25;
    const offset = (page - 1) * limit;

    const searchUserId = req.query.user_id || '';
    const searchGameId = req.query.game_id || '';
    const searchDiffMsg = req.query.diff_msg || '';
    const searchOrderId = req.query.order_id || '';

    const conditions = [];
    const params = [];

    if (searchUserId) {
      conditions.push('o.user_id = ?');
      params.push(Number(searchUserId));
    }
    if (searchGameId) {
      conditions.push('o.game_id = ?');
      params.push(Number(searchGameId));
    }
    if (searchDiffMsg) {
      conditions.push('o.diff_msg = ?');
      params.push(String(searchDiffMsg));
    }
    if (searchOrderId) {
      conditions.push('o.order_id LIKE ?');
      params.push(`%${searchOrderId}%`);
    }

    const whereClause = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';

    const [statsRows] = await pool.query(
      `SELECT
        COALESCE(SUM(CASE WHEN diff_msg = 'bet' THEN ABS(currency_diff) ELSE 0 END), 0) AS total_bets,
        COALESCE(SUM(CASE WHEN diff_msg = 'result' THEN currency_diff ELSE 0 END), 0) AS total_payouts,
        COALESCE(SUM(CASE WHEN diff_msg = 'refund' THEN currency_diff ELSE 0 END), 0) AS total_refunds,
        COUNT(DISTINCT user_id) AS unique_players
       FROM baishun_balance_orders o ${whereClause}`,
      params
    );
    const stats = statsRows[0] || {
      total_bets: 0,
      total_payouts: 0,
      total_refunds: 0,
      unique_players: 0,
    };
    stats.ggr = Number(stats.total_bets) - Number(stats.total_payouts) - Number(stats.total_refunds);

    const [orders] = await pool.query(
      `SELECT o.*, u.username AS user_name, g.name AS game_name
       FROM baishun_balance_orders o
       LEFT JOIN users u ON o.user_id = u.id
       LEFT JOIN baishun_games g ON o.game_id = g.game_id
       ${whereClause}
       ORDER BY o.id DESC
       LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    const [countResult] = await pool.query(
      `SELECT COUNT(*) AS total FROM baishun_balance_orders o ${whereClause}`,
      params
    );
    const totalCount = countResult[0]?.total || 0;

    res.render('admin/games/baishun-transactions', {
      pageTitle: 'BAISHUN Order Ledger & Reconciliation',
      activePage: 'baishun_transactions',
      orders,
      stats,
      searchUserId,
      searchGameId,
      searchDiffMsg,
      searchOrderId,
      currentPage: page,
      totalPages: Math.ceil(totalCount / limit),
      flash: req.flash ? req.flash() : {},
    });
  } catch (error) {
    console.error('Error loading BAISHUN transactions:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

