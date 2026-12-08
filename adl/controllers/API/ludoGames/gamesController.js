import {
  createRoomService,
  joinRoomService,
  cancelRoomService
} from "../../../services/LudoService.js";
import pool from "../../../config/db.js";
import sendResponse from '../../../utils/sendResponse.js';
import { v4 as uuidv4 } from 'uuid';

export const createLudoRoom = async (req, res) => {
  try {
     const { userId,bet_amount } = req.body;
     const result = await createRoomService(userId, bet_amount);
     return sendResponse(res, 200, "Room created", result);
  } catch (err) {
    return sendResponse(res, 400, err.message);
  }
};

export const joinLudoRoom = async (req, res) => {
//   try {
     const { userId,room_code } = req.body;

   const result = await joinRoomService(userId, room_code);

    return sendResponse(res, 200, "Joined room", result);

//   } catch (err) {
//     return sendResponse(res, 400, err.message);
//   }
};

export const cancelLudoRoom = async (req, res) => {
  try {
    const { game_id, bet_amount } = req.body;

    await cancelRoomService(req.user, game_id, bet_amount);

    return sendResponse(res, 200, "Room cancelled");

  } catch (err) {
    return sendResponse(res, 400, err.message);
  }
};

export const getCoinsValues = async (req, res) => {
  try {
    const [rows] = await pool.execute(
      'SELECT * FROM buy_coins WHERE is_active = TRUE ORDER BY amount ASC'
    );

    return sendResponse(res, 200, 'coins values fetched', rows);

  } catch (error) {
    console.error("❌ BET ERROR:", error);
    return sendResponse(res, 500, 'Failed to fetch coins values');
  }
};
