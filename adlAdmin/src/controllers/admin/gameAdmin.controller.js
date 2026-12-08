import pool from '../../config/db.js';

/**
 * ============================================================================
 * GAME ADMIN CONTROLLER
 * Controls live game switches, betting limits, RTP tuning, and rounds analytics.
 * ============================================================================
 */

/**
 * Game Settings & Switches Page
 * GET /admin/games/settings
 */
export const gamesSettingsPage = async (req, res) => {
  try {
    const [configs] = await pool.query(
      "SELECT * FROM live_game_configs WHERE game_type IN ('card_game', 'greedy', 'spin', 'dice') ORDER BY id ASC"
    );

    res.render('admin/games/settings', {
      pageTitle: 'Game Settings & Controls',
      activePage: 'games_settings',
      configs,
      flash: req.flash ? req.flash() : {}
    });
  } catch (error) {
    console.error('Error loading game settings page:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

/**
 * Update Game Switch / Settings Process
 * POST /admin/games/settings/update
 */
export const updateGameConfigProcess = async (req, res) => {
  try {
    const { game_type, is_enabled, min_bet, max_bet, commission_rate } = req.body;

    await pool.query(
      `UPDATE live_game_configs 
       SET is_enabled = ?, min_bet = ?, max_bet = ?, commission_rate = ?
       WHERE game_type = ?`,
      [
        is_enabled === '1' || is_enabled === 'on' || is_enabled === true ? 1 : 0,
        Number(min_bet || 100),
        Number(max_bet || 10000000),
        parseFloat(commission_rate || 10.0),
        game_type
      ]
    );

    if (req.toast) {
      req.toast('success', `${game_type.toUpperCase()} settings updated successfully!`);
    }

    res.redirect('/admin/games/settings');
  } catch (error) {
    console.error('Error updating game settings:', error);
    if (req.toast) req.toast('error', error.message);
    res.redirect('/admin/games/settings');
  }
};

/**
 * RTP & House Margin Tuning Page
 * GET /admin/games/rtp
 */
export const gameRtpPage = async (req, res) => {
  try {
    const [configs] = await pool.query(
      "SELECT * FROM live_game_configs WHERE game_type IN ('card_game', 'greedy', 'spin', 'dice') ORDER BY id ASC"
    );

    res.render('admin/games/rtp', {
      pageTitle: 'RTP & Margin Configuration',
      activePage: 'games_rtp',
      configs,
      flash: req.flash ? req.flash() : {}
    });
  } catch (error) {
    console.error('Error loading RTP page:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

/**
 * Update RTP Configuration Process
 * POST /admin/games/rtp/update
 */
export const updateRtpProcess = async (req, res) => {
  try {
    const { game_type, low_percentage, medium_percentage, high_percentage, total_game_count } = req.body;

    const low = parseInt(low_percentage, 10) || 0;
    const med = parseInt(medium_percentage, 10) || 0;
    const high = parseInt(high_percentage, 10) || 0;
    const total = parseInt(total_game_count, 10) || 500;

    if (low + med + high !== 100) {
      if (req.toast) req.toast('error', 'Total percentage (Low + Medium + High) must equal 100%!');
      return res.redirect('/admin/games/rtp');
    }

    const lowCount = Math.round((total * low) / 100);
    const medCount = Math.round((total * med) / 100);
    const highCount = Math.round((total * high) / 100);

    await pool.query(
      `UPDATE live_game_configs 
       SET low_percentage = ?, medium_percentage = ?, high_percentage = ?,
           low_count = ?, medium_count = ?, high_count = ?, total_game_count = ?
       WHERE game_type = ?`,
      [low, med, high, lowCount, medCount, highCount, total, game_type]
    );

    if (req.toast) {
      req.toast('success', `RTP distribution updated for ${game_type.toUpperCase()}!`);
    }

    res.redirect('/admin/games/rtp');
  } catch (error) {
    console.error('Error updating RTP:', error);
    if (req.toast) req.toast('error', error.message);
    res.redirect('/admin/games/rtp');
  }
};

/**
 * Live Rounds & Daily Analytics Page
 * GET /admin/games/rounds
 */
export const gameRoundsPage = async (req, res) => {
  try {
    const gameType = req.query.game_type || 'card_game';
    const page = parseInt(req.query.page || 1, 10);
    const limit = 20;
    const offset = (page - 1) * limit;

    // 1. Fetch Today's Overall Stats
    const [[stats]] = await pool.query(
      `SELECT 
         COUNT(*) AS total_rounds_today,
         COALESCE(SUM(total_bets_amount), 0) AS total_bets_today,
         COALESCE(SUM(total_payout_amount), 0) AS total_payout_today,
         COALESCE(SUM(coins_earning), 0) AS net_profit_today
       FROM live_game_rounds 
       WHERE status = 'closed' AND created_at >= CURDATE()`
    );

    // 2. Fetch Paginated Rounds for selected game
    const [rounds] = await pool.query(
      `SELECT * FROM live_game_rounds 
       WHERE game_type = ?
       ORDER BY id DESC LIMIT ? OFFSET ?`,
      [gameType, limit, offset]
    );

    const [[countRow]] = await pool.query(
      `SELECT COUNT(*) AS total FROM live_game_rounds WHERE game_type = ?`,
      [gameType]
    );

    const totalPages = Math.ceil((countRow?.total || 0) / limit);

    res.render('admin/games/rounds', {
      pageTitle: 'Game Rounds & Analytics',
      activePage: 'games_rounds',
      gameType,
      stats: stats || { total_rounds_today: 0, total_bets_today: 0, total_payout_today: 0, net_profit_today: 0 },
      rounds,
      currentPage: page,
      totalPages,
      totalCount: countRow?.total || 0
    });
  } catch (error) {
    console.error('Error loading rounds page:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};

/**
 * User Bets History Page
 * GET /admin/games/bets
 */
export const gameBetsPage = async (req, res) => {
  try {
    const searchUserId = req.query.user_id ? Number(req.query.user_id) : null;
    const searchRound = req.query.round_number || null;
    const page = parseInt(req.query.page || 1, 10);
    const limit = 30;
    const offset = (page - 1) * limit;

    let whereClause = '1=1';
    const params = [];

    if (searchUserId) {
      whereClause += ' AND b.user_id = ?';
      params.push(searchUserId);
    }
    if (searchRound) {
      whereClause += ' AND r.round_number LIKE ?';
      params.push(`%${searchRound}%`);
    }

    const [bets] = await pool.query(
      `SELECT b.*, r.round_number, r.winner_seat, u.name AS user_name, u.phone AS user_phone
       FROM live_game_bets b
       JOIN live_game_rounds r ON r.id = b.round_id
       LEFT JOIN users u ON u.id = b.user_id
       WHERE ${whereClause}
       ORDER BY b.id DESC LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    const [[countRow]] = await pool.query(
      `SELECT COUNT(*) AS total 
       FROM live_game_bets b
       JOIN live_game_rounds r ON r.id = b.round_id
       WHERE ${whereClause}`,
      params
    );

    const totalPages = Math.ceil((countRow?.total || 0) / limit);

    res.render('admin/games/bets', {
      pageTitle: 'User Bets Inspection',
      activePage: 'games_bets',
      bets,
      searchUserId,
      searchRound,
      currentPage: page,
      totalPages,
      totalCount: countRow?.total || 0
    });
  } catch (error) {
    console.error('Error loading bets page:', error);
    res.status(500).render('admin/pages/500', { pageTitle: 'Server Error' });
  }
};
