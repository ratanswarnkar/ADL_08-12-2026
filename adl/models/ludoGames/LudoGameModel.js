import pool from "../../config/db.js";

export const createLudoGame = async (connection, roomId, betAmount) => {
  const [res] = await connection.query(`
    INSERT INTO games (room_code, status, bet_amount, max_players)
    VALUES (?, 'waiting', ?, 4)
  `, [roomId, betAmount]);

  return res.insertId;
};

export const getGameByRoomCode = async (roomId) => {
  const [rows] = await pool.query(
    "SELECT * FROM games WHERE room_code = ? AND status='waiting'",
    [roomId]
  );
  return rows[0];
};
export const getGameByRoom = async (roomId) => {
  const [rows] = await pool.query(
    "SELECT * FROM games WHERE room_code = ?",
    [roomId]
  );
  return rows[0];
};

export const deleteGame = async (connection, gameId) => {
  await connection.query("DELETE FROM games WHERE id=?", [gameId]);
};

export const getPlayersForGame = async (roomCode) => {
  const [rows] = await pool.query(`
    SELECT gp.*,u.name as username ,u.avatar_url as profileImages, g.id AS game_id
    FROM game_players gp
    JOIN games g ON g.id = gp.game_id
    JOIN users u ON u.id = gp.user_id
    WHERE g.room_code = ?
    ORDER BY gp.id ASC
  `, [roomCode]);
  return rows;
};

// update game start
export const startGameDB = async (gameId, currentTurnUserId) => {
  await pool.query(`
    UPDATE games 
    SET status='playing', current_turn=?, updated_at=NOW()
    WHERE id=?
  `, [currentTurnUserId, gameId]);
};

export const getGameWithPlayers = async (roomCode) => {
  const [rows] = await pool.query(`
    SELECT gp.*,u.name as username ,u.avatar_url as profileImages, g.id as game_id, g.status as game_status,  g.bet_amount
    FROM game_players gp
    JOIN games g ON g.id = gp.game_id
    JOIN users u ON u.id = gp.user_id
    WHERE g.room_code = ?
  `, [roomCode]);

  return rows;
};
export const removePlayerDB = async (gameId, userId) => {
  await pool.query(`
    DELETE FROM game_players 
    WHERE game_id=? AND user_id=?
  `, [gameId, userId]);
};

// delete room
export const deleteRoomDB = async (gameId) => {
  await pool.query(`DELETE FROM games WHERE id=?`, [gameId]);
};
export const updateDiceDB = async (gameId, dice) => {
  await pool.query(
    "UPDATE games SET dice_value=? WHERE id=?",
    [dice, gameId]
  );
};

