import pool from "../config/db.js";
import { createLudoGame, getGameByRoomCode, deleteGame,startGameDB,getPlayersForGame,deleteRoomDB,removePlayerDB,getGameWithPlayers,updateDiceDB,getGameByRoom} from "../models/ludoGames/LudoGameModel.js";
import { addLudoPlayer, getPlayersByGame,getRoomPlayers } from "../models/ludoGames/LudoPlayerModel.js";

export const createRoomService = async (userId, betAmount) => {

  const connection = await pool.getConnection();

  try {
    await connection.beginTransaction();
    const [u] = await connection.query(
          `SELECT (golds + diamonds) AS golds, golds AS goldss , diamonds
           FROM user_wallets
           WHERE user_id = ?`,
          [userId]
        );
     if (!u.length) throw new Error("User not found");
    console.log(u[0],'get user wallet details');
    if (u[0].golds < betAmount) {
      throw new Error("Insufficient coins");
    }
    
    let newGolds = u[0].goldss;
    let newDiamonds = u[0].diamonds;
     if (u[0].goldss >= betAmount) {
      newGolds = u[0].goldss - betAmount;
     } else {
  
      newDiamonds = u[0].diamonds - betAmount;
     }
    const roomId = Math.random().toString(36).substring(2, 8);
    const gameId = await createLudoGame(connection, roomId, betAmount);

    // 🔥 add host player
    await addLudoPlayer(
      connection,
      gameId,
      userId,
      "red",
      userId,
      1
    );

    await connection.commit();
    const game = await getGameByRoomCode(roomId);
    return game;
    connection.release();
  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
};
export const joinRoomService = async (userId, roomId) => {

  try {

    const game = await getGameByRoomCode(roomId);

    if (!game) {
      return {
        success: false,
        message: "Room not found"
      };
    }

    const players = await getPlayersByGame(game.id);

    if (players.length >= 4) {
      return {
        success: false,
        message: "Room full"
      };
    }

    // Prevent duplicate join
    if (players.find(p => Number(p.user_id) === Number(userId))) {
      return {
        success: false,
        message: "Already joined"
      };
    }

    const playerCount = players.length;

    // 🎨 COLOR LOGIC
    let colorPool = [];

    // =========================
    // 👥 2 PLAYER MODE
    // =========================
    if (playerCount === 0 || playerCount === 1) {

      const twoPlayerPairs = [
        ["red", "yellow"],
        ["green", "blue"]
      ];

      const hostColor = players[0]?.color;

      let selectedPair = twoPlayerPairs.find(pair =>
        pair.includes(hostColor)
      );

      // first player
      if (!selectedPair) {
        selectedPair =
          twoPlayerPairs[
            Math.floor(Math.random() * twoPlayerPairs.length)
          ];
      }

      colorPool = selectedPair;
    }

    // =========================
    // 👥👥👥 3 PLAYER MODE
    // =========================
    else if (playerCount === 2) {

      colorPool = ["blue", "red", "green"];

    }

    // =========================
    // 👥👥👥👥 4 PLAYER MODE
    // =========================
    else {

      colorPool = ["red", "blue", "green", "yellow"];

    }

    // Used colors
    const usedColors = players.map(p => p.color);

    // Available color
    const color = colorPool.find(c => !usedColors.includes(c));

    if (!color) {
      return {
        success: false,
        message: "Color assignment failed"
      };
    }

    // Insert player
    await addLudoPlayer(
      pool,
      game.id,
      userId,
      color,
      userId
    );

    // Update player count
    await pool.query(
      "UPDATE games SET total_players = total_players + 1 WHERE id=?",
      [game.id]
    );

    return {
      success: true,
      message: "Joined successfully",
      game,
      color
    };

  } catch (error) {

    console.log("joinRoomService Error:", error);

    return {
      success: false,
      message: error.message || "Internal server error"
    };
  }
};

export const cancelRoomService = async (userId, gameId, betAmount) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();

    const [player] = await connection.query(
      "SELECT * FROM game_players WHERE game_id=? AND user_id=?",
      [gameId, userId]
    );

    if (!player.length || player[0].is_host !== 1) {
      throw new Error("Not allowed");
    }

    await deleteGame(connection, gameId);

    await connection.query(
      "UPDATE users SET coins = coins + ? WHERE id=?",
      [betAmount, userId]
    );

    await connection.commit();

  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
};

export const joinRoomServiceLudo = async (roomCode) => {

  try {

    const players = await getRoomPlayers(roomCode);

    if (!players || players.length === 0) {

      return {
        success: false,
        message: "Room not found"
      };

    }

    return {
      success: true,
      roomCode,
      status: players[0].game_status,
      game_id: players[0].game_id,
      players
    };

  } catch (error) {
    return {
      success: false,
      message: error.message || "Internal server error"
    };
  }
};
export const startGameService = async (roomCode, playerId) => {

  const players = await getPlayersForGame(roomCode);

  if (!players.length) {
    throw new Error("Room not found");
  }

  // 🔥 minimum players
  if (players.length < 2) {
    throw new Error("Minimum 2 players required");
  }

  const host = players[0];

  // 🔥 host check
 
    if (parseInt(host.user_id) !== parseInt(playerId)) {
      throw new Error("Only host can start");
    }

  // 🔥 ready check
  const notReady = players.find(p => p.is_ready === 0);
  if (notReady) {
    throw new Error("All players not ready");
  }

  // 🔥 start game in DB
  await startGameDB(players[0].game_id, players[0].user_id);

  return {
    players,
    currentPlayer: players[0].user_id,
    gameId: players[0].game_id
  };
};
export const leaveRoomService = async (roomCode, playerId) => {
  const conn = await pool.getConnection();

  try {
    await conn.beginTransaction();

    const players = await getGameWithPlayers(roomCode);
    console.log(players, 'get players data');

    if (!players.length) {
      throw new Error("Room not found");
    }

    const gameId = players[0].game_id;
    const gameStatus = players[0].game_status;

    const currentPlayer = players.find(
      p => String(p.user_id) === String(playerId)
    );

    if (!currentPlayer) {
      throw new Error("Player not in room");
    }

    // Check if player is host

    const isHost = currentPlayer.is_host == 1;
    if (gameStatus === "waiting") {

      // Host leaves -> Close game
      if (isHost) {

        // Refund all players
        for (const player of players) {
          const betAmount = Number(player.bet_amount || 0);
 
          if (betAmount > 0) {
             await conn.query(
              `UPDATE user_wallets   
               SET golds = golds + ?
               WHERE user_id = ?`,
              [betAmount, player.user_id]
            );
          }
        }

        // Remove all players
        await conn.query(
          `DELETE FROM game_players
           WHERE game_id = ?`,
          [gameId]
        );

        // Close game
        await conn.query(
          `UPDATE games
           SET status = 'closed'
           WHERE id = ?`,
          [gameId]
        );

        await conn.commit();

        return {
          type: "GAME_CLOSED",
          gameId,
          reason: "HOST_LEFT",
          players: players
        };
      }

      // Normal player leaves

      const betAmount = Number(currentPlayer.bet_amount || 0);

      if (betAmount > 0) {
        await conn.query(
          `UPDATE user_wallets
           SET golds = golds + ?
           WHERE user_id = ?`,
          [betAmount, playerId]
        );
      }

      await conn.query(
        `DELETE FROM game_players
         WHERE game_id = ? AND user_id = ?`,
        [gameId, playerId]
      );

      await conn.commit();

      const updatedPlayers = players.filter(
        p => String(p.user_id) !== String(playerId)
      );

      return {
        type: "PLAYER_REMOVED",
        gameId,
        refundedAmount: betAmount,
        players: updatedPlayers
      };
    }

    // ===============================
    // 🔴 PLAYING STATE
    // ===============================
    if (gameStatus === "playing") {

      await conn.query(
        `UPDATE game_players
         SET is_left = 1
         WHERE game_id = ? AND user_id = ?`,
        [gameId, playerId]
      );

      await conn.commit();

      const updatedPlayers = players.map(player => {
        if (String(player.user_id) === String(playerId)) {
          return {
            ...player,
            is_left: 1
          };
        }
        return player;
      });

      return {
        type: "PLAYER_LEFT",
        gameId,
        players: updatedPlayers
      };
    }

    throw new Error(`Unhandled game status: ${gameStatus}`);

  } catch (error) {
    await conn.rollback();
    throw error;
  } finally {
    conn.release();
  }
};
export const startGameServiceludo = async (roomCode, playerId) => {
  const players = await getPlayersForGame(roomCode);
  console.log(roomCode,'get roomCode');
  if (!players.length) {
    throw new Error("Room not found");
  }
  if (players.length < 2) {
    throw new Error("Minimum 2 players required");
  }

  const host = players[0];

  // ✅ FIX TYPE ISSUE
  if (Number(host.user_id) !== Number(playerId)) {
    throw new Error("Only host can start");
  }

  const notReady = players.find(p => p.is_ready === 0);
  if (notReady) {
    throw new Error("All players not ready");
  }
  await startGameDB(host.game_id, host.user_id);
  const getPiecePrefix = (color) => color || "piece";
  const formattedPlayers = players.map((p, index) => {
    const prefix = getPiecePrefix(p.color);

    return {
      id: `p${index + 1}`,                      // internal player id
      user_id: p.user_id,
      username: p.username,
      color: p.color,
      socket_id: p.socket_id || null,          // if you store in DB/redis
      is_host: p.is_host === 1,
      is_ready: p.is_ready === 1,
      is_connected: true,                      // you can improve via redis later
      seatIndex: index,

      pieces: [0,1,2,3].map(i => ({
        id: `${prefix}_piece_${i}`,
        position: -1,                          // -1 = home
        isCompleted: false
      }))
    };
  });

  return {
    roomCode,
    hostSocketId: host.socket_id || null,      // ⚠️ depends on your storage
    currentPlayerIndex: 0,
    status: "playing",
    maxPlayers: 4,
    players: formattedPlayers
  };
};
export const rollDiceService = async (roomCode, playerId, consecutiveSixes = 0) => {

  // 🔥 1. Get game
  const game = await getGameByRoom(roomCode);

  if (!game) {
    throw new Error("Game not found");
  }

  if (game.status !== "playing") {
    throw new Error("Game not started");
  }

  // 🔥 2. Get players
  const players = await getPlayersForGame(roomCode);

  // 🔥 3. Find current turn
  const currentIndex = players.findIndex(
    p => Number(p.user_id) === Number(game.current_turn)
  );

  if (currentIndex === -1) {
    throw new Error("Invalid turn state");
  }

  const currentPlayer = players[currentIndex];

  // 🔥 4. Validate turn
  if (Number(currentPlayer.user_id) !== Number(playerId)) {
    throw new Error("Not your turn");
  }

  // 🔥 5. Prevent double roll
  if (game.dice_value !== null && game.dice_value !== 0) {
    throw new Error("Dice already rolled");
  }

  // 🎲 6. Generate dice (server controlled)
  let dice = Math.floor(Math.random() * 6) + 1;

  let updatedSixCount = consecutiveSixes || 0;

  // 🔥 7. Handle 6 rule
  if (dice === 6) {
    updatedSixCount++;

    if (updatedSixCount >= 3) {
      // ❌ cancel move after 3 sixes
      dice = 0;
      updatedSixCount = 0;
    }
  } else {
    updatedSixCount = 0;
  }

  // 💾 8. Save to DB
  await updateDiceDB(game.id, dice);

  // 🔥 9. Return structured response
  return {
    roomCode,
    gameId: game.id,
    diceValue: dice,
    currentPlayerId: playerId,
    currentPlayerIndex: currentIndex,
    consecutiveSixes: updatedSixCount
  };
};