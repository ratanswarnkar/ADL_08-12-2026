const games = {};
export const userSockets = {};

export const createGame = (roomId) => {
  games[roomId] = {
    roomId,
    players: [],
    turn: 0,
    dice: null
  };
  return games[roomId];
};

export const getGame = (roomId) => games[roomId];

export const addPlayer = (game, player) => {
  game.players.push({
    id: player.userId,
    socketId: player.socketId,
    name: player.name,
    tokens: [0,0,0,0],
    finished: [false,false,false,false],
    isTurn: game.players.length === 0
  });
};

export const rollDice = () => Math.floor(Math.random()*6)+1;

export const nextTurn = (game) => {
  game.turn = (game.turn + 1) % game.players.length;
  game.players.forEach((p,i)=> p.isTurn = i === game.turn);
};

export const moveToken = (game, player, tokenIndex) => {

  let dice = Number(game.dice);
  let from = Number(player.tokens[tokenIndex]);

  if (isNaN(dice) || isNaN(from)) {
    return { from: 0, to: 0 }; // safe fallback
  }

  let to = from === 0 ? 1 : from + dice;

  player.tokens[tokenIndex] = to;

  return { from, to };
};
