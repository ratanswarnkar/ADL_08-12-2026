import express from 'express';
import { verifyBaishunSignature } from '../middleware/baishunAuth.js';
import { verifyToken } from '../utils/jwt.js';
import {
  getSSToken,
  getUserInfo,
  handleChangeBalance,
  launchGame,
  listGames,
  updateSSToken,
} from '../controllers/API/games/baishunController.js';

// Mounted at /v1/api (BAISHUN server -> Merchant server callbacks)
export const baishunMerchantRouter = express.Router();
baishunMerchantRouter.post('/get_sstoken', verifyBaishunSignature, getSSToken);
baishunMerchantRouter.post('/get_user_info', verifyBaishunSignature, getUserInfo);
baishunMerchantRouter.post('/update_sstoken', verifyBaishunSignature, updateSSToken);
baishunMerchantRouter.post('/change_balance', verifyBaishunSignature, handleChangeBalance);

// Mounted at /api/baishun (Flutter app -> Merchant server)
export const baishunAppRouter = express.Router();
baishunAppRouter.get('/games', verifyToken, listGames);
baishunAppRouter.post('/launch', verifyToken, launchGame);

