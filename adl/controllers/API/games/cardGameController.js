import * as GameRoundModel from '../../../models/games/GameRoundModel.js';
import * as GameConfigModel from '../../../models/games/GameConfigModel.js';

/**
 * Get last 10 closed card game rounds
 * GET /api/game/getLastTenGame
 */
export const getLastTenGame = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit || 11, 10);
    const rounds = await GameRoundModel.getLastClosedRounds('card_game', limit);

    // Format to match expected client response
    const formatted = rounds.map(r => ({
      _id: r.id,
      id: r.id,
      gameSrNumber: r.round_number,
      gameStatus: 'closed',
      winnerSeat: r.winner_seat,
      winnerLevel: r.winner_level,
      coinsEarning: Number(r.coins_earning || 0),
      createdAt: r.created_at,
      cardGameDetails: {
        totalSeatACoins: Number(r.total_seat_a_coins || 0),
        totalSeatBCoins: Number(r.total_seat_b_coins || 0),
        totalSeatCCoins: Number(r.total_seat_c_coins || 0)
      }
    }));

    return res.status(200).json({
      err: false,
      msg: 'Retrieve History.',
      gameHistory: formatted
    });
  } catch (err) {
    console.error('Error in getLastTenGame:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get today's total card game earnings
 * GET /api/game/getTodayGameHistory
 */
export const getTodayGameHistory = async (req, res) => {
  try {
    const summary = await GameRoundModel.getTodayGameSummary('card_game');
    const recentToday = await GameRoundModel.getLastClosedRounds('card_game', 50);

    return res.status(200).json({
      err: false,
      msg: 'Retrieve History.',
      totalRounds: summary.total_rounds,
      totalBets: summary.total_bets,
      totalEarning: { total: summary.total_earnings },
      gameHistory: recentToday
    });
  } catch (err) {
    console.error('Error in getTodayGameHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get user card game history
 * GET /api/game/getGameHistory/:userId
 */
export const getUserGameHistory = async (req, res) => {
  try {
    const userId = req.params.userId || req.user?.id;
    if (!userId) {
      return res.status(400).json({ err: true, msg: 'User ID is required.' });
    }

    const limit = parseInt(req.query.limit || 50, 10);
    const history = await GameRoundModel.getUserGameHistory(userId, 'card_game', limit);

    return res.status(200).json({
      err: false,
      msg: 'Successfully Found',
      gameHistory: history
    });
  } catch (err) {
    console.error('Error in getUserGameHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get Card Game Configuration
 * GET /api/game/getGameConfig
 */
export const getGameConfig = async (req, res) => {
  try {
    const config = await GameConfigModel.getGameConfig('card_game');
    if (!config) {
      return res.status(404).json({ err: true, msg: 'Game config not found.' });
    }

    return res.status(200).json({
      err: false,
      msg: 'Retrieve Game config.',
      gameConfig: config
    });
  } catch (err) {
    console.error('Error in getGameConfig:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Update Card Game Configuration
 * POST /api/game/updateGameConfig
 */
export const updateGameConfig = async (req, res) => {
  try {
    const updateData = req.body;
    const success = await GameConfigModel.updateGameConfig('card_game', updateData);

    if (!success) {
      return res.status(400).json({ err: true, msg: 'Failed to update game config.' });
    }

    const updated = await GameConfigModel.getGameConfig('card_game');
    return res.status(200).json({
      err: false,
      msg: 'Game config updated.',
      gameConfig: updated
    });
  } catch (err) {
    console.error('Error in updateGameConfig:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};
