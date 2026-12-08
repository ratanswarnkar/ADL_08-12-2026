// ===============================
// controllers/chessController.js
// ===============================

import 
  chessGame
 from "../../models/chessgame/chessModel.js";



export const getLeaderboard = async (req, res) => {

  try {

    const limit = req.query.limit || 100;

    // day | week | month | all
    const filter = req.query.filter || "all";

    // chess | ludo
    const type = req.query.type || "chess";

    const leaderboard = await chessGame.getLeaderboardModel({
      limit,
      filter,
      type
    });

    return res.status(200).json({
      success: true,
      filter,
      type,
      count: leaderboard.length,
      data: leaderboard
    });

  } catch (error) {

    console.error(error);

    return res.status(500).json({
      success: false,
      message: error.message
    });

  }

};



export const getPlayerRank = async (req, res) => {

  try {

    const { playerId } = req.params;

    const player = await chessGame.getPlayerRankModel(playerId);

    if (!player) {
      return res.status(404).json({
        success: false,
        message: "Player not found"
      });
    }

    return res.status(200).json({
      success: true,
      data: player
    });

  } catch (error) {

    console.error(error);

    return res.status(500).json({
      success: false,
      message: error.message
    });

  }

};