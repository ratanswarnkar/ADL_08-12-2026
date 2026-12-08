import * as DiceGameModel from '../../../models/games/DiceGameModel.js';
import * as GameConfigModel from '../../../models/games/GameConfigModel.js';
import { executeDiceGameTransaction } from '../../../services/games/gameWalletService.js';

/**
 * Play Lucky Dice Game
 * POST /api/dice/playDiceGame
 */
export const playDiceGame = async (req, res) => {
  try {
    const userId = req.body.userId || req.user?.id;
    const betCoins = Math.floor(Number(req.body.betCoins || req.body.coins || req.body.betAmount || 0));
    const selected = req.body.selectedNumber !== undefined ? req.body.selectedNumber : req.body.selectedNumbers;

    if (!userId) {
      return res.status(400).json({ err: true, msg: 'User ID is required.' });
    }

    if (!betCoins || betCoins <= 0) {
      return res.status(400).json({ err: true, msg: 'Invalid bet amount.' });
    }

    if (selected === undefined || selected === null) {
      return res.status(400).json({ err: true, msg: 'Selected number or numbers are required.' });
    }

    // Check config
    const config = await GameConfigModel.getGameConfig('dice');
    if (config) {
      if (!config.is_enabled) {
        return res.status(403).json({ err: true, msg: 'Dice game is currently disabled.' });
      }
      if (betCoins < config.min_bet) {
        return res.status(400).json({ err: true, msg: `Minimum bet is ${config.min_bet} golds.` });
      }
      if (betCoins > config.max_bet) {
        return res.status(400).json({ err: true, msg: `Maximum bet is ${config.max_bet} golds.` });
      }
    }

    // Roll standard 6-sided dice (1 to 6)
    const diceResult = Math.floor(Math.random() * 6) + 1;

    // Evaluate selection
    let isWin = false;
    let multiplier = 2.0;

    if (Array.isArray(selected)) {
      isWin = selected.map(Number).includes(diceResult);
      // Multiplier inversely proportional to selected numbers count
      multiplier = selected.length <= 1 ? 5.5 : (selected.length === 2 ? 2.8 : 1.9);
    } else {
      const singleNum = Number(selected);
      isWin = (singleNum === diceResult);
      multiplier = 5.5; // Single exact number pays 5.5x
    }

    // Execute wallet deduction and win credit atomically
    const tx = await executeDiceGameTransaction({
      userId,
      betAmount: betCoins,
      selectedNumbers: selected,
      diceResult,
      isWin,
      multiplier
    });

    if (!tx.success) {
      return res.status(400).json({ err: true, msg: tx.message, code: tx.code });
    }

    return res.status(200).json({
      err: false,
      msg: isWin ? 'Congratulations! You won.' : 'Better luck next time!',
      diceResult,
      isWin,
      winAmount: tx.winAmount,
      remainingGolds: tx.remainingGolds
    });
  } catch (err) {
    console.error('Error in playDiceGame:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get all recent dice rolls history
 * GET /api/dice/getAllDiceHistory
 */
export const getAllDiceHistory = async (req, res) => {
  try {
    const limit = parseInt(req.query.limit || 50, 10);
    const history = await DiceGameModel.getAllDiceHistory(limit);

    return res.status(200).json({
      err: false,
      msg: 'Retrieve Dice History.',
      diceHistory: history
    });
  } catch (err) {
    console.error('Error in getAllDiceHistory:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get dice history for a specific user
 * GET /api/dice/getDiceHistoryByUserId/:userId
 */
export const getDiceHistoryByUserId = async (req, res) => {
  try {
    const userId = req.params.userId || req.user?.id;
    const limit = parseInt(req.query.limit || 50, 10);
    const history = await DiceGameModel.getDiceHistoryByUser(userId, limit);

    return res.status(200).json({
      err: false,
      msg: 'Retrieve Dice History by User.',
      diceHistory: history
    });
  } catch (err) {
    console.error('Error in getDiceHistoryByUserId:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};

/**
 * Get today's total dice game earnings / profit
 * GET /api/dice/getDiceEarning
 */
export const getDiceEarning = async (req, res) => {
  try {
    const earnings = await DiceGameModel.getTodayDiceEarnings();

    return res.status(200).json({
      err: false,
      msg: 'Retrieve Dice Earning.',
      data: earnings
    });
  } catch (err) {
    console.error('Error in getDiceEarning:', err);
    return res.status(500).json({ err: true, msg: err.message });
  }
};
