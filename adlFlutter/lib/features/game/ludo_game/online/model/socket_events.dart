// ================================================================
// socket_events.dart — All Socket.IO event names
//
// ARCHITECTURE:
//   Client → Server: EMIT events
//   Server → Client: ON/LISTEN events
//
// FLOW:
//   1. createRoom / joinRoom → roomUpdated
//   2. setReady → roomUpdated
//   3. startGame (host) → gameStarted
//   4. rollDice → diceRolled → movePiece → pieceMoved
//   5. turnChanged → next player ka turn
//   6. gameOver → rankings
// ================================================================

class SocketEvents {
  SocketEvents._();

  // ── Connection ──
  static const String connect = 'connect';
  static const String disconnect = 'disconnect';
  static const String connectError = 'connect_error';

  // ── Room: Client → Server ──
  // static const String createRoom       = 'create_room';
  static const String joinRoom = 'join_room';
  static const String leaveRoom = 'leave_room';
  // static const String setReady         = 'set_ready';
  static const String startGame = 'start_game';

  // ── Room: Server → Client ──
  static const String roomCreated = 'room_created';
  static const String roomJoined = 'room_joined';
  static const String roomUpdated =
      'ludo_room_updated'; // player join/leave/ready
  static const String roomError = 'room_error';
  static const String playerJoined = 'player_joined';
  static const String playerLeft = 'player_left';
  static const String playerDisconnected = 'player_disconnected';
  static const String playerReconnected = 'player_reconnected';

  // ── Game: Client → Server ──
  static const String rollDice = 'roll_dice';
  static const String movePiece = 'move_piece';

  // ── Game: Server → Client ──
  static const String gameStarted = 'game_started'; // full game state
  static const String diceRolled = 'dice_rolled'; // who rolled, value
  static const String pieceMoved = 'piece_moved'; // piece new position
  static const String pieceKilled = 'piece_killed'; // kill event
  static const String turnChanged = 'turn_changed'; // whose turn now
  static const String gameOver = 'game_over'; // rankings
  static const String playerWon = 'player_won'; // intermediate rank
  static const String noValidMoves = 'no_valid_moves'; // skip turn

  // ── Chat (optional) ──
  static const String sendMessage = 'send_message';
  static const String newMessage = 'new_message';

  // ── Ping ──
  static const String ping = 'ping';
  static const String pong = 'pong';
}

// ════════════════════════════════════════════════════════════════
// SocketPayloadKeys — Payload mein use hone wali sari keys
// ════════════════════════════════════════════════════════════════
class SocketPayloadKeys {
  SocketPayloadKeys._();

  // ── Har event mein common ──
  static const String roomCode = 'roomCode';
  static const String playerId = 'playerId';
  static const String socketId = 'socketId';

  // ── Room / Lobby ──
  static const String playerName = 'playerName';
  static const String players = 'players';
  static const String hostSocketId = 'hostSocketId';
  static const String maxPlayers = 'maxPlayers';
  static const String status = 'status';
  static const String message = 'message';
  static const String errorCode = 'errorCode';

  // ── Player fields ──
  static const String id = 'id';
  // static const String name               = 'name';
  static const String name = 'username';
  static const String color = 'color';
  static const String type = 'type';
  static const String pieces = 'pieces';
  static const String score = 'score';
  static const String isReady = 'is_ready';
  static const String isHost = 'is_host';
  static const String isConnected = 'isConnected';
  static const String isLocalPlayer = 'isLocalPlayer';
  static const String eliminated = 'eliminated';
  static const String avatarUrl = 'avatarUrl';
  static const String seatIndex = 'seatIndex';

  // ── Piece fields ──
  static const String pieceId = 'pieceId';
  static const String position = 'position';
  static const String isCompleted = 'isCompleted';
  static const String homeSlotIndex = 'homeSlotIndex';

  // ── Game start ──
  static const String currentPlayerIndex = 'currentPlayerIndex';

  // ── Dice ──
  static const String diceValue = 'diceValue';
  static const String consecutiveSixes = 'consecutiveSixes';

  // ── Movement ──
  static const String positions = 'positions'; // List<int>
  static const String isHomeToStart = 'isHomeToStart'; // bool

  // ── Turn ──
  static const String isExtraTurn = 'isExtraTurn'; // bool

  // ── Win / Rankings ──
  static const String rank = 'rank';
  static const String rankings = 'rankings'; // [{playerId, rank}]
  static const String winnerId = 'winnerId';
  static const String winnerRank = 'winnerRank';
  static const String winAmount = 'winAmount';
  static const String prizePool = 'prizePool';
}

// ════════════════════════════════════════════════════════════════
// RoomErrorCode — Server error codes
// ════════════════════════════════════════════════════════════════
class RoomErrorCode {
  RoomErrorCode._();

  static const String roomNotFound = 'ROOM_NOT_FOUND';
  static const String roomFull = 'ROOM_FULL';
  static const String gameAlreadyStarted = 'GAME_ALREADY_STARTED';
  static const String notYourTurn = 'NOT_YOUR_TURN';
  static const String invalidMove = 'INVALID_MOVE';
  static const String notHost = 'NOT_HOST';
  static const String alreadyInRoom = 'ALREADY_IN_ROOM';
}
