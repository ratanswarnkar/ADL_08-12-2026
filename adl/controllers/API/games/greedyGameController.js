import * as GameRoundModel from '../../../models/games/GameRoundModel.js';
import * as GameConfigModel from '../../../models/games/GameConfigModel.js';
import { GREEDY_MULTIPLIERS, BODGIE_NAMES } from '../../../services/games/greedyService.js';

/**
 * Get last closed Greedy rounds
 * GET /api/greedy/getAll
 */
export const getAll = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit || 20, 10);
    const rounds = await GameRoundModel.getLastClosedRounds('greedy', limit);

    const formatted = rounds.map(r => ({
      _id: r.id,
      id: r.id,
      greedySrNumber: r.round_number,
      gameStatus: 'closed',
      winnerBodgie: r.winner_seat ? parseInt(r.winner_seat, 10) : 0,
      winnerMultiplier: r.winner_seat ? (GREEDY_MULTIPLIERS[r.winner_seat] || 2) : 2,
      winnerName: r.winner_seat ? (BODGIE_NAMES[r.winner_seat] || '') : '',
      winnerLevel: r.winner_level,
      coinsEarning: Number(r.coins_earning || 0),
      createdAt: r.created_at
    }));

    return res.status(200).json({
      err: false,
      msg: 'Successfully Retrieve',
      data: formatted
    });
  } catch (err) {
    console.error('Error in greedy getAll:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get today's total Greedy earnings
 * GET /api/greedy/getEarning
 */
export const getEarning = async (req, res) => {
  try {
    const summary = await GameRoundModel.getTodayGameSummary('greedy');

    return res.status(200).json({
      err: false,
      msg: 'Retrieve Earning.',
      totalRounds: summary.total_rounds,
      totalBets: summary.total_bets,
      totalPayout: summary.total_payout,
      totalEarning: { total: summary.total_earnings }
    });
  } catch (err) {
    console.error('Error in greedy getEarning:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get Greedy Game Config
 * GET /api/greedy/getConfig
 */
export const getConfig = async (req, res) => {
  try {
    const config = await GameConfigModel.getGameConfig('greedy');
    if (!config) {
      return res.status(404).json({ err: true, msg: 'Greedy config not found.' });
    }

    return res.status(200).json({
      err: false,
      msg: 'Successfully Retrieve',
      data: config
    });
  } catch (err) {
    console.error('Error in greedy getConfig:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Update Greedy Game Config
 * POST /api/greedy/updateGreedyConfig
 */
export const updateGreedyConfig = async (req, res) => {
  try {
    const updateData = req.body;
    const success = await GameConfigModel.updateGameConfig('greedy', updateData);

    if (!success) {
      return res.status(400).json({ err: true, msg: 'Failed to update greedy config.' });
    }

    const updated = await GameConfigModel.getGameConfig('greedy');
    return res.status(200).json({
      err: false,
      msg: 'Greedy config updated.',
      data: updated
    });
  } catch (err) {
    console.error('Error in updateGreedyConfig:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get user's greedy bet history
 * GET /api/greedy/getUserHistory/:userId
 */
export const getUserGreedyHistory = async (req, res) => {
  try {
    const userId = req.params.userId || req.user?.id;
    if (!userId) {
      return res.status(400).json({ err: true, msg: 'User ID is required.' });
    }

    const limit = parseInt(req.query.limit || 50, 10);
    const history = await GameRoundModel.getUserGameHistory(userId, 'greedy', limit);

    return res.status(200).json({
      err: false,
      msg: 'Successfully Found',
      data: history
    });
  } catch (err) {
    console.error('Error in getUserGreedyHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};
