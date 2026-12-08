import * as SpinGameModel from '../../../models/games/SpinGameModel.js';
import * as GameConfigModel from '../../../models/games/GameConfigModel.js';
import { executeSpinGameTransaction } from '../../../services/games/gameWalletService.js';
import pool from '../../../config/db.js';

/**
 * Seed default items for a tier if none exist yet
 */
const ensureSpinItemsExist = async (tier) => {
  const existing = await SpinGameModel.getSpinItemsByTier(tier);
  if (existing.length > 0) return existing;

  const baseMultiplier = tier === '10000' ? 100 : (tier === '1000' ? 10 : 1);

  const defaultItems = [
    { name: `${500 * baseMultiplier} Golds`, type: 'gold', val: 500 * baseMultiplier, prob: 10.0 },
    { name: `${200 * baseMultiplier} Golds`, type: 'gold', val: 200 * baseMultiplier, prob: 20.0 },
    { name: `${100 * baseMultiplier} Golds`, type: 'gold', val: 100 * baseMultiplier, prob: 30.0 },
    { name: `${50 * baseMultiplier} Golds`, type: 'gold', val: 50 * baseMultiplier, prob: 25.0 },
    { name: `${10 * baseMultiplier} Diamonds`, type: 'diamond', val: 10 * baseMultiplier, prob: 10.0 },
    { name: 'Better Luck Next Time', type: 'empty', val: 0, prob: 5.0 }
  ];

  for (const item of defaultItems) {
    await pool.query(
      `INSERT INTO live_spin_items (tier, item_name, item_type, reward_value, probability, is_active)
       VALUES (?, ?, ?, ?, ?, 1)`,
      [tier, item.name, item.type, item.val, item.prob]
    );
  }

  return await SpinGameModel.getSpinItemsByTier(tier);
};

/**
 * Pick an item based on percentage probability
 */
const pickWeightedItem = (items) => {
  const totalWeight = items.reduce((sum, item) => sum + Number(item.probability || 0), 0);
  let random = Math.random() * totalWeight;

  for (const item of items) {
    random -= Number(item.probability || 0);
    if (random <= 0) {
      return item;
    }
  }

  return items[items.length - 1];
};

/**
 * Get active spin items for a tier
 * GET /api/game/spin/items/:tier
 */
export const getSpinItems = async (req, res) => {
  try {
    const tier = req.params.tier || '100';
    const items = await ensureSpinItemsExist(tier);

    return res.status(200).json({
      err: false,
      msg: 'Spin items retrieved.',
      tier,
      items
    });
  } catch (err) {
    console.error('Error in getSpinItems:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Execute Spin Wheel game
 * POST /api/game/spin
 */
export const playSpin = async (req, res) => {
  try {
    const userId = req.body.userId || req.user?.id;
    const tier = String(req.body.tier || '100');
    const spinCost = parseInt(tier, 10);

    if (!userId) {
      return res.status(400).json({ err: true, msg: 'User ID is required.' });
    }

    if (![100, 1000, 10000].includes(spinCost)) {
      return res.status(400).json({ err: true, msg: 'Invalid tier. Allowed: 100, 1000, 10000.' });
    }

    // Check if spin game is enabled
    const config = await GameConfigModel.getGameConfig('spin');
    if (config && !config.is_enabled) {
      return res.status(403).json({ err: true, msg: 'Spin game is currently disabled.' });
    }

    const items = await ensureSpinItemsExist(tier);
    if (!items.length) {
      return res.status(500).json({ err: true, msg: 'No spin items available.' });
    }

    // Pick winning item
    const winningItem = pickWeightedItem(items);

    // Execute atomic transaction (deduct spin cost, credit reward)
    const result = await executeSpinGameTransaction({
      userId,
      tier,
      spinCost,
      item: winningItem
    });

    if (!result.success) {
      return res.status(400).json({ err: true, msg: result.message, code: result.code });
    }

    return res.status(200).json({
      err: false,
      msg: 'Spin successful!',
      reward: {
        id: winningItem.id,
        name: winningItem.item_name,
        type: winningItem.item_type,
        value: winningItem.reward_value,
        icon: winningItem.icon_url
      },
      wallet: result.wallet
    });
  } catch (err) {
    console.error('Error in playSpin:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get user spin history
 * GET /api/game/spin/history/:userId
 */
export const getUserSpinHistory = async (req, res) => {
  try {
    const userId = req.params.userId || req.user?.id;
    const limit = parseInt(req.query.limit || 50, 10);
    const history = await SpinGameModel.getUserSpinHistory(userId, limit);

    return res.status(200).json({
      err: false,
      msg: 'Spin history retrieved.',
      data: history
    });
  } catch (err) {
    console.error('Error in getUserSpinHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get today's spin stats
 * GET /api/game/spin/getTodaySpinHistory
 */
export const getTodaySpinHistory = async (req, res) => {
  try {
    const stats = await SpinGameModel.getTodaySpinHistory();

    return res.status(200).json({
      err: false,
      msg: 'Today spin history retrieved.',
      data: stats
    });
  } catch (err) {
    console.error('Error in getTodaySpinHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get Spin Config
 * GET /api/game/spin/getSpinGameConfig
 */
export const getSpinConfig = async (req, res) => {
  try {
    const config = await GameConfigModel.getGameConfig('spin');
    return res.status(200).json({
      err: false,
      msg: 'Spin config retrieved.',
      gameConfig: config
    });
  } catch (err) {
    console.error('Error in getSpinConfig:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};
