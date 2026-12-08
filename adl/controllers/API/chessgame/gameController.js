import chessGame from '../../../models/chessgame/chessModel.js';
import pool from "../../../config/db.js";


class chessGameController {
  static async getRoomWithUsers(room) {

  let players = JSON.parse(room.player_data || "[]");

  const userIds = players.map(p => p.userId);

  // 🔥 fetch users data
  const [users] = await pool.query(
    `SELECT id, name, avatar_url FROM users WHERE id IN (?)`,
    [userIds]
  );

  // 🔄 map user data
  const playersWithDetails = players.map(p => {
    const user = users.find(u => u.id === p.userId);

    return {
      ...p,
      name: user?.name || p.name,
      avatar_url: user?.avatar_url || null
    };
  });

  return {
    roomId: room.room_id,
    status: room.status,
    turnPlayerId: room.turn_player_id,
    isWhiteTurn: room.is_white_turn,
    players: playersWithDetails
  };
}
  static async findOrCreateGame({ userId, name }) {

  let room = await chessGame.findWaitingRoom();

  if (room) {
    let players = JSON.parse(room.player_data || "[]");

    if (players.length < 2) {
      players.push({ userId, name, isWhite: false });

      const firstPlayer = players[0].userId;

      await chessGame.updateRoom(room.room_id, {
        players,
        status: 1,
        turnPlayerId: firstPlayer,
        isWhiteTurn: true
      });

      return {
        roomId: room.room_id,
        turnPlayerId: firstPlayer
      };
    }

    return {
      roomId: room.room_id,
      turnPlayerId: room.turn_player_id
    };

  } else {

    const roomId = Math.random().toString(36).substring(2, 8);

    const players = [{
      userId,
      name,
      isWhite: true
    }];

    await chessGame.createRoom(roomId, players);

    // ✅ FIRST PLAYER TURN
    return {
      roomId,
      turnPlayerId: userId
    };
  }
}
  static async joinByRoomId({ userId, name, roomId }) {

      // 🔍 find room
      const room = await chessGame.findByRoom(roomId);
    
      if (!room) {
        return { error: "Room not found" };
      }
    
      let players = JSON.parse(room.player_data || "[]");
    
      // ❌ room full
      if (players.length >= 2) {
        return { error: "Room full" };
      }
    
      // ❌ already joined
      if (players.find(p => p.userId === userId)) {
        return await this.getRoomWithUsers(room);
      }
    
      // ➕ add second player
      players.push({
        userId,
        name,
        isWhite: false
      });
    
      const firstPlayer = players[0].userId;
    
      await chessGame.updateRoom(room.room_id, {
        players,
        status: 1,
        turnPlayerId: firstPlayer,
        isWhiteTurn: true
      });
    
      // 🔄 get updated room
      const updatedRoom = await chessGame.findByRoom(roomId);
    
      return await this.getRoomWithUsers(updatedRoom);
    }

  // 🔹 JOIN BY USER ID
  static async joinByUserId({ userId, name, targetUserId }) {
    const room = await chessGame.findRoomByUserId(targetUserId);
    if (!room) {
      return { error: "Player not found" };
    }

    let players = JSON.parse(room.player_data || "[]");

    if (players.length >= 2) {
      return { error: "Room full" };
    }

    // Prevent duplicate join
    if (players.find(p => p.userId === userId)) {
      return { roomId: room.room_id };
    }

    players.push({
      userId,
      name,
      isWhite: false
    });

    await chessGame.updateRoom(room.room_id, {
      players,
      status: 1,
      turnPlayerId: players[0].userId,
      isWhiteTurn: true
    });

    return { roomId: room.room_id };
  }
  // 🔹 JOIN BY ROOM CODE
//   static async joinByRoomId({ userId, name, roomId }) {

//   // 🔍 find room
//   const room = await chessGame.findByRoom(roomId);

//   if (!room) {
//     return { error: "Room not found" };
//   }

//   let players = JSON.parse(room.player_data || "[]");

//   // ❌ room full
//   if (players.length >= 2) {
//     return { error: "Room full" };
//   }

//   // ❌ already joined
//   if (players.find(p => p.userId === userId)) {
//     return {
//       roomId: room.room_id,
//       turnPlayerId: room.turn_player_id
//     };
//   }

//   // ➕ add second player
//   players.push({
//     userId,
//     name,
//     isWhite: false
//   });

//   const firstPlayer = players[0].userId;

//   await chessGame.updateRoom(room.room_id, {
//     players,
//     status: 1,
//     turnPlayerId: firstPlayer,   // ✅ first player starts
//     isWhiteTurn: true
//   });

//   return {
//     roomId: room.room_id,
//     turnPlayerId: firstPlayer   // ✅ IMPORTANT
//   };
// }
 static async makeMove({ roomId, move, userId, board }) {

  const game = await chessGame.findByRoom(roomId);
  if (!game) return null;

  const players = JSON.parse(game.player_data || "[]");

  // ❌ BLOCK WRONG TURN
  if (game.turn_player_id !== userId) {
    return null;
  }

  // ✅ FIND NEXT PLAYER
  const nextPlayer = players.find(p => p.userId !== userId);
  const nextTurnId = nextPlayer?.userId;

  // ✅ UPDATE TURN ONLY
  await chessGame.updateMove(
    roomId,
    move,
    nextTurnId,
    !game.is_white_turn
  );

  return {
    move,
    board,                 // frontend board
    turnPlayerId: nextTurnId,
    playerId: userId
  };
}
  static async updateBoard({ roomId, board }) {
    if (!roomId) {
      console.log("❌ Missing roomId in updateBoard");
      return;
    }

    await chessGame.updateBoard(roomId, board);
  }
  static async gameOver({ roomId, winnerId, loserId,roomCode }) {
    await chessGame.setWinner(roomId, winnerId, loserId,roomCode);
  }

}
export default chessGameController;