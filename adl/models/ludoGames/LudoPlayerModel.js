import pool from "../../config/db.js";

export const addLudoPlayer = async (
  connection,
  gameId,
  userId,
  color,
  username,
  isHost = 0
) => {
  try {
    // Get room bet amount
    const [games] = await connection.query(
      "SELECT bet_amount FROM games WHERE id = ?",
      [gameId]
    );

    if (!games.length) {
      throw new Error("Game not found");
    }

    const betAmount = Number(games[0].bet_amount || 0);

    // Get user wallet
    const [wallets] = await connection.query(
      "SELECT golds, diamonds FROM user_wallets WHERE user_id = ?",
      [userId]
    );

    if (!wallets.length) {
      throw new Error("Wallet not found");
    }

    let { golds, diamonds } = wallets[0];

    const totalBalance = Number(golds) + Number(diamonds);

    if (totalBalance < betAmount) {
      throw new Error("Insufficient balance");
    }

    // Deduct amount (golds first)
    let newGolds = golds;
    let newDiamonds = diamonds;

    if (golds >= betAmount) {
      newGolds = golds - betAmount;
    } else {
      const remaining = betAmount - golds;
      newGolds = 0;
      newDiamonds = diamonds - remaining;
    }

    // Update wallet
    await connection.query(
      "UPDATE user_wallets SET golds = ?, diamonds = ? WHERE user_id = ?",
      [newGolds, newDiamonds, userId]
    );

    // Add player
    const [res] = await connection.query(
      `INSERT INTO game_players
       (game_id, user_id, color, username, is_host)
       VALUES (?, ?, ?, ?, ?)`,
      [gameId, userId, color, username, isHost]
    );

    return {
      success: true,
      playerId: res.insertId,
      remainingGolds: newGolds,
      remainingDiamonds: newDiamonds
    };
  } catch (err) {
    return {
      success: false,
      message: err.message
    };
  }
};

export const getPlayersByGame = async (gameId) => {
  const [rows] = await pool.query(
    "SELECT * FROM game_players WHERE game_id=?",
    [gameId]
  );
  return rows;
};
export const getRoomPlayers = async (roomCode) => {
  const [rows] = await pool.query(`
    SELECT 
      gp.*, 
      u.avatar_url,
      u.name AS username,
      g.id AS game_id,
      g.status AS game_status
    FROM game_players gp
    JOIN games g ON g.id = gp.game_id
    JOIN users u ON u.id = gp.user_id
    WHERE g.room_code = ?
  `, [roomCode]);

  return rows;
};
