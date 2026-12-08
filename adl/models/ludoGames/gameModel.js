import db from "../../config/db.js";

 
export const createGameDB = async (roomId) => {
  const [res] = await db.query(`
    INSERT INTO ludogames (room_id, status, total_players)
    VALUES (?, 'waiting', 0)
  `, [roomId]);

  return res.insertId; // 🔥 gameId
};

export const getGameByRoom = async (roomId) => {
  const [rows] = await db.query(
    "SELECT * FROM ludogames WHERE room_id=?",
    [roomId]
  );
  return rows[0];
};
export const updateGameState = async (gameId, data) => {
  await db.query(`
    UPDATE ludogames 
    SET current_turn=?, dice_value=?, total_players=?, updated_at=NOW()
    WHERE id=?
  `, [
    data.currentTurn,
    data.dice,
    data.totalPlayers,
    gameId
  ]);
};