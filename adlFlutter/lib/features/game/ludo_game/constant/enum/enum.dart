enum PlayerColor { red, green, yellow , blue}
enum PlayerType { human, bot }
enum GameMode { offline, online }



/// Represents different types of board cells
enum CellType {
  empty,
  homeArea,
  homePath,
  movementPath,
  startingPosition,
  safeSquare,
  commonStop,
  homeStop,
  arrowPoint,
}

/// Represents different home areas on the board
enum HomeArea { red, green, blue, yellow }

/// Represents different path types
enum PathType { movement, homePath, starting }

/// Game phase offline game using for dice move and turn
enum GamePhase {
  waitingForDice,
  diceRolling,
  selectingPiece,
  movingPiece,
  turnChange,
  gameOver,
}


// FLOW:
//   idle → loading → inLobby → playing → gameOver
//
//   idle     : User ne kuch nahi kiya
//   loading  : API call + socket connect ho raha hai
//   inLobby  : Room join ho gaya, players wait kar rahe hain
//   playing  : Game chalu hai (GamePhase andar handle karta hai)
//   gameOver : Game khatam, winner/loser show karo
// ────────────────────────────────────────────────────────────────
enum OnlineProviderState {
  idle,
  loading,
  inLobby,
  playing,
  gameOver,
}