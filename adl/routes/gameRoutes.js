import express from 'express';
import * as cardGameController from '../controllers/API/games/cardGameController.js';
import * as greedyGameController from '../controllers/API/games/greedyGameController.js';
import * as spinGameController from '../controllers/API/games/spinGameController.js';
import * as diceGameController from '../controllers/API/games/diceGameController.js';
import { verifyToken } from '../utils/jwt.js';

const router = express.Router();

/**
 * ============================================================================
 * 1. CARD GAME (Teen Patti Lucky 3: Seats A, B, C)
 * ============================================================================
 */
router.get('/game/getLastTenGame', cardGameController.getLastTenGame);
router.get('/game/getTodayGameHistory', cardGameController.getTodayGameHistory);
router.get('/game/getGameHistory/:userId', cardGameController.getUserGameHistory);
router.get('/game/getGameConfig', cardGameController.getGameConfig);
router.post('/game/updateGameConfig', cardGameController.updateGameConfig);
router.get('/game/gameEarning', cardGameController.getTodayGameHistory);
router.post('/game/getGameEarning', cardGameController.getTodayGameHistory);

/**
 * ============================================================================
 * 2. GREEDY GAME (Fruit & Car 8-Slot Roulette)
 * ============================================================================
 */
router.get('/greedy/getAll', greedyGameController.getAll);
router.get('/greedy/getAllForWeb', greedyGameController.getAll);
router.get('/greedy/getEarning', greedyGameController.getEarning);
router.get('/greedy/getConfig', greedyGameController.getConfig);
router.post('/greedy/updateGreedyConfig', greedyGameController.updateGreedyConfig);
router.get('/greedy/getUserHistory/:userId', greedyGameController.getUserGreedyHistory);

/**
 * ============================================================================
 * 3. LUCKY SPIN WHEEL
 * ============================================================================
 */
router.get('/game/spin/items/:tier', spinGameController.getSpinItems);
router.post('/game/spin', spinGameController.playSpin);
router.get('/game/spin/history/:userId', spinGameController.getUserSpinHistory);
router.get('/game/spin/getTodaySpinHistory', spinGameController.getTodaySpinHistory);
router.get('/game/spin/getSpinGameConfig', spinGameController.getSpinConfig);

/**
 * ============================================================================
 * 4. LUCKY DICE ROLL
 * ============================================================================
 */
router.post('/dice/playDiceGame', diceGameController.playDiceGame);
router.get('/dice/getAllDiceHistory', diceGameController.getAllDiceHistory);
router.get('/dice/getDiceHistoryByUserId/:userId', diceGameController.getDiceHistoryByUserId);
router.get('/dice/getDiceEarning', diceGameController.getDiceEarning);

export default router;
