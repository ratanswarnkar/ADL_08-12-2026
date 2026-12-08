/**
 * Pure ES-Module Teen Patti Solver
 * Computes official Teen Patti hand ranks, scores, and comparisons.
 * Hand hierarchy: Trio (Trail) > Pure Sequence > Sequence > Color (Flush) > Pair > High Card
 */

export const SUITS = ['c', 'd', 'h', 's'];
export const RANKS = ['A', '2', '3', '4', '5', '6', '7', '8', '9', 'T', 'J', 'Q', 'K'];

export const DECK = RANKS.flatMap(rank => SUITS.map(suit => `${rank}${suit}`));

/**
 * Parse card code (e.g. 'Ac', 'Td') into numerical rank and suit
 */
export const parseCard = (card) => {
  if (!card || card.length < 2) return { number: 0, color: '', value: card };
  const rankChar = card[0].toUpperCase();
  const suitChar = card[1].toUpperCase();

  let number = 0;
  if (rankChar === 'A') number = 1;
  else if (rankChar === 'T') number = 10;
  else if (rankChar === 'J') number = 11;
  else if (rankChar === 'Q') number = 12;
  else if (rankChar === 'K') number = 13;
  else number = parseInt(rankChar, 10);

  const suitMap = { 'C': 'Clubs', 'D': 'Diamonds', 'H': 'Hearts', 'S': 'Spades' };
  return {
    number,
    color: suitMap[suitChar] || suitChar,
    value: card
  };
};

/**
 * Score a 3-card hand according to Teen Patti rules
 * @param {string[]} playerCards - Array of 3 card strings e.g. ['Ac', 'Kd', 'Qh']
 * @returns {{ name: string, score: number, cards: string[], card1: number, card2: number, card3: number }}
 */
export const scoreHand = (playerCards) => {
  if (!playerCards || playerCards.length !== 3) {
    throw new Error('scoreHand requires exactly 3 cards');
  }

  const cards = playerCards.map(parseCard).sort((a, b) => a.number - b.number);

  const byNumber = {};
  const byColor = {};
  for (const c of cards) {
    byNumber[c.number] = (byNumber[c.number] || 0) + 1;
    byColor[c.color] = (byColor[c.color] || 0) + 1;
  }

  const sameNumberCount = Object.keys(byNumber).length;
  const sameColorCount = Object.keys(byColor).length;

  const diff1 = cards[1].number - cards[0].number;
  const diff2 = cards[2].number - cards[1].number;
  const isSequence =
    (diff1 === 1 && diff2 === 1) ||
    (cards[0].number === 1 && cards[1].number === 12 && cards[2].number === 13) ||
    (cards[0].number === 1 && cards[1].number === 2 && cards[2].number === 3);

  let no = 0;
  let name = 'High Card';
  let card1 = 0, card2 = 0, card3 = 0;

  // High card default
  if (cards[0].number === 1) {
    card1 = 14;
    card2 = cards[2].number;
    card3 = cards[1].number;
  } else {
    card1 = cards[2].number;
    card2 = cards[1].number;
    card3 = cards[0].number;
  }

  // Pair (2 of same rank)
  if (sameNumberCount === 2) {
    name = 'Pair';
    no = 1;
    for (const [k, count] of Object.entries(byNumber)) {
      const num = parseInt(k, 10);
      const val = num === 1 ? 14 : num;
      if (count === 2) card1 = val;
      else card2 = val;
    }
    card3 = 0;
  }

  // Color / Flush (3 of same suit)
  if (sameColorCount === 1) {
    no = 2;
    name = 'Color';
  }

  // Sequence / Straight
  if (isSequence) {
    no = 3;
    name = 'Sequence';
    if (cards[0].number === 1 && cards[1].number === 2 && cards[2].number === 3) {
      card1 = 14; card2 = 3; card3 = 2;
    } else if (cards[0].number === 1 && cards[1].number === 12 && cards[2].number === 13) {
      card1 = 14; card2 = 13; card3 = 12;
    }
  }

  // Pure Sequence (Straight Flush)
  if (sameColorCount === 1 && isSequence) {
    no = 4;
    name = 'Pure Sequence';
  }

  // Trio / Trail (3 of same rank)
  if (sameNumberCount === 1) {
    no = 5;
    name = 'Trio';
    const num = cards[0].number;
    card1 = num === 1 ? 14 : num;
    card2 = 0;
    card3 = 0;
  }

  const score = no * 1000000 + card1 * 10000 + card2 * 100 + card3;

  return {
    name,
    score,
    cards: playerCards,
    card1,
    card2,
    card3
  };
};

/**
 * Draw N unique random cards from standard 52-card deck
 */
export const drawUniqueCards = (count = 9) => {
  const deckCopy = [...DECK];
  const drawn = [];
  while (drawn.length < count && deckCopy.length > 0) {
    const idx = Math.floor(Math.random() * deckCopy.length);
    drawn.push(deckCopy.splice(idx, 1)[0]);
  }
  return drawn;
};
