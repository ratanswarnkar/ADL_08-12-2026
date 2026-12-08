import db from '../../config/db.js';

class chessGame {

  // 🔍 Find waiting room
  static async findWaitingRoom() {
    const [rows] = await db.query(
      "SELECT * FROM chessgames WHERE status=0 LIMIT 1"
    );
    return rows[0];
  }

  // 🔍 Find room by userId
  static async findRoomByUserId(userId) {
    const [rows] = await db.query(
      `SELECT * FROM chessgames 
       WHERE JSON_SEARCH(player_data, 'one', ?) IS NOT NULL`,
      [userId]
    );
    return rows[0];
  }
  static async findByRoom(roomId) {
    const [rows] = await db.query(
      "SELECT * FROM chessgames WHERE room_id=?",
      [roomId]
    );
    return rows[0];
  }


  // ➕ Create room
  static async createRoom(roomId, players) {
    await db.query(
      "INSERT INTO chessgames (room_id, player_data, status) VALUES (?, ?, 0)",
      [roomId, JSON.stringify(players)]
    );
  }

  // 🔄 Update room
  static async updateRoom(roomId, data) {
    await db.query(
      `UPDATE chessgames 
       SET player_data=?, status=?, turn_player_id=?, is_white_turn=? 
       WHERE room_id=?`,
      [
        JSON.stringify(data.players),
        data.status,
        data.turnPlayerId,
        data.isWhiteTurn,
        roomId
      ]
    );
  }
  static async updateMove(roomId, move, nextPlayerId, isWhiteTurn) {
      await db.query(
        `UPDATE chessgames
         SET moves = ?, 
             turn_player_id = ?, 
             is_white_turn = ?
         WHERE room_id = ?`,
        [
          JSON.stringify(move),
          nextPlayerId,
          isWhiteTurn,
          roomId
        ]
      );
    
    }
    static async updateBoard(roomId, board) {
      await db.query(
        "UPDATE chessgames SET board = ? WHERE room_id = ?",
        [board, roomId]
      );
    
    }
     static async setWinner(roomId, winnerId, loserId,roomCode) {
        await db.query(
          `UPDATE chessgames 
           SET winner_id=?, loser_id=?, status=2 
           WHERE room_id=?`,
          [winnerId, loserId, roomId]
        );
        await db.query(`UPDATE rooms SET game_data=NULL WHERE room_code='roomCode'`);
       }
   // ==========================================
// MODEL
// ==========================================

    static async getLeaderboardModel({
  limit = 100,
  filter = "all",
  type = "chess"
}) {

  // ==========================================
  // VARIABLES
  // ==========================================

  let query = "";
  let dateFilter = "";

  // ==========================================
  // DATE FILTER
  // ==========================================

  if (filter === "day") {

    dateFilter = `
      AND GAME_TABLE.created_at >= NOW() - INTERVAL 1 DAY
    `;

  } else if (filter === "week") {

    dateFilter = `
      AND GAME_TABLE.created_at >= NOW() - INTERVAL 7 DAY
    `;

  } else if (filter === "month") {

    dateFilter = `
      AND GAME_TABLE.created_at >= NOW() - INTERVAL 30 DAY
    `;

  }

  // ==========================================
  // CHESS LEADERBOARD
  // ==========================================

  if (type === "chess") {

    query = `
    
      SELECT 
          u.id AS user_id,
          u.name,
          u.avatar_url,
          u.userid,

          SUM(
            CASE 
              WHEN cg.winner_id = u.id THEN 1
              ELSE 0
            END
          ) AS total_wins,

          SUM(
            CASE 
              WHEN cg.loser_id = u.id THEN 1
              ELSE 0
            END
          ) AS total_losses,

          COUNT(cg.id) AS total_matches,

          ROUND(
            (
              SUM(
                CASE 
                  WHEN cg.winner_id = u.id THEN 1
                  ELSE 0
                END
              ) / NULLIF(COUNT(cg.id), 0)
            ) * 100,
            2
          ) AS win_percentage,

          RANK() OVER (
            ORDER BY 
              SUM(
                CASE 
                  WHEN cg.winner_id = u.id THEN 1
                  ELSE 0
                END
              ) DESC
          ) AS ranking

      FROM users u

      LEFT JOIN chessgames cg
      ON (
        u.id = cg.winner_id
        OR u.id = cg.loser_id
      )

      WHERE 1=1
      ${dateFilter.replaceAll("GAME_TABLE", "cg")}

      GROUP BY 
        u.id,
        u.name,
        u.avatar_url,
        u.userid

      HAVING total_matches > 0

      ORDER BY total_wins DESC

      LIMIT ?

    `;

  }

  // ==========================================
  // LUDO LEADERBOARD
  // ==========================================

  else if (type === "ludo") {

    query = `
    
      SELECT 
          u.id AS user_id,
          u.name,
          u.avatar_url,
          u.userid,

          COUNT(lgr.winner_id) AS total_wins,

          SUM(
            CASE 
              WHEN g.winner_id != u.id
              THEN 1
              ELSE 0
            END
          ) AS total_losses,

          COUNT(g.id) AS total_matches,

          ROUND(
            (
              COUNT(lgr.winner_id) /
              NULLIF(COUNT(g.id), 0)
            ) * 100,
            2
          ) AS win_percentage,

          COALESCE(SUM(g.bet_amount), 0) AS total_bet_amount,

          RANK() OVER (
            ORDER BY COUNT(lgr.winner_id) DESC
          ) AS ranking

      FROM users u

      LEFT JOIN ludo_game_results lgr
      ON u.id = lgr.winner_id

      LEFT JOIN games g
      ON g.room_code = lgr.room_code

      WHERE 1=1
      ${dateFilter.replaceAll("GAME_TABLE", "lgr")}

      GROUP BY
        u.id,
        u.name,
        u.avatar_url,
        u.userid

      HAVING total_matches > 0

      ORDER BY total_wins DESC

      LIMIT ?

    `;

  }

  // ==========================================
  // INVALID TYPE
  // ==========================================

  else {

    throw new Error("Invalid leaderboard type");

  }

  // ==========================================
  // EXECUTE QUERY
  // ==========================================

  const [rows] = await db.query(
    query,
    [Number(limit)]
  );

  return rows;
}
    static async getPlayerRankModel(playerId){

  const [rows] = await db.query(`
    
    SELECT * FROM
    (
      SELECT 
          u.id AS player_id,
          u.name,

          COUNT(cg.winner_id) AS total_wins,

          (
            SELECT COUNT(*)
            FROM chessgames cg2
            WHERE cg2.loser_id = u.id
          ) AS total_losses,

          (
            SELECT COUNT(*)
            FROM chessgames cg3
            WHERE cg3.winner_id = u.id
            OR cg3.loser_id = u.id
          ) AS total_matches,

          ROUND(
            (
              COUNT(cg.winner_id) /
              NULLIF(
                (
                  SELECT COUNT(*)
                  FROM chessgames cg4
                  WHERE cg4.winner_id = u.id
                  OR cg4.loser_id = u.id
                ),
                0
              )
            ) * 100,
            2
          ) AS win_percentage,

          RANK() OVER (
            ORDER BY COUNT(cg.winner_id) DESC
          ) AS ranking

      FROM users u

      LEFT JOIN chessgames cg
      ON u.id = cg.winner_id

      GROUP BY u.id

    ) leaderboard

    WHERE player_id = ?

  `, [playerId]);

  return rows[0];
}
}

export default chessGame;