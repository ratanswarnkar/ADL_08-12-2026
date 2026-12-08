import { scoreHand, drawUniqueCards } from './teenPattiSolver.js';
import * as GameConfigModel from '../../models/games/GameConfigModel.js';

/**
 * ============================================================================
 * CARD GAME SERVICE (Teen Patti Lucky 3: Seat A, Seat B, Seat C)
 * Real-time 3-Card betting engine, card dealer, and RTP outcome controller.
 * ============================================================================
 */

/**
 * Deal 9 unique cards and score 3 distinct hands.
 * Re-deals if two hands tie for top score (ensuring outright visual winner).
 */
export const dealThreeHands = (maxAttempts = 50) => {
  for (let attempt = 0; attempt < maxAttempts; attempt++) {
    const cards = drawUniqueCards(9);
    const handA = scoreHand([cards[0], cards[1], cards[2]]);
    const handB = scoreHand([cards[3], cards[4], cards[5]]);
    const handC = scoreHand([cards[6], cards[7], cards[8]]);

    const sets = [handA, handB, handC];
    const topScore = Math.max(handA.score, handB.score, handC.score);
    const topSets = sets.filter(s => s.score === topScore);

    // Outright winner found
    if (topSets.length === 1) {
      const winnerIndex = sets.findIndex(s => s.score === topScore);
      return {
        sets,
        winnerIndex,
        winningHand: sets[winnerIndex],
        losingHands: sets.filter((_, idx) => idx !== winnerIndex)
      };
    }
  }

  throw new Error('Could not deal a hand with an outright winner after maximum attempts');
};

/**
 * Pick RTP level (low, medium, high) based on configured percentages & counters.
 * - 'low': House makes maximum profit (Seat with lowest coins wins).
 * - 'medium': Middle seat wins.
 * - 'high': Player-friendly seat (Seat with highest coins wins).
 */
export const pickRtpLevel = async () => {
  let config = await GameConfigModel.getGameConfig('card_game');
  if (!config) {
    return 'low';
  }

  // Check which buckets have remaining rounds
  const available = [];
  if (config.low_count > 0) available.push('low');
  if (config.medium_count > 0) available.push('medium');
  if (config.high_count > 0) available.push('high');

  // If all buckets exhausted, refill for next 2000 rounds
  if (available.length === 0) {
    await GameConfigModel.refillLevelCounts('card_game', 2000);
    config = await GameConfigModel.getGameConfig('card_game');
    if (config.low_count > 0) available.push('low');
    if (config.medium_count > 0) available.push('medium');
    if (config.high_count > 0) available.push('high');
  }

  if (available.length === 0) {
    return 'low';
  }

  // Draw randomly from available buckets and decrement atomically
  const chosenLevel = available[Math.floor(Math.random() * available.length)];
  await GameConfigModel.decrementLevelCount('card_game', chosenLevel);

  return chosenLevel;
};

/**
 * Determine winning seat ('A', 'B', or 'C') based on bet distribution and RTP level
 *
 * @param {string} rtpLevel - 'low' | 'medium' | 'high'
 * @param {{ totalSeatACoins: number, totalSeatBCoins: number, totalSeatCCoins: number }} seatCoins
 * @returns {'A' | 'B' | 'C'}
 */
export const selectWinningSeat = (rtpLevel, seatCoins) => {
  const coins = [
    { seat: 'A', coins: Number(seatCoins.totalSeatACoins || 0) },
    { seat: 'B', coins: Number(seatCoins.totalSeatBCoins || 0) },
    { seat: 'C', coins: Number(seatCoins.totalSeatCCoins || 0) }
  ];

  const totalPot = coins[0].coins + coins[1].coins + coins[2].coins;

  // If no one bet or all seats have equal coins, pick uniformly at random
  if (totalPot === 0 || (coins[0].coins === coins[1].coins && coins[1].coins === coins[2].coins)) {
    const seats = ['A', 'B', 'C'];
    return seats[Math.floor(Math.random() * seats.length)];
  }

  // Sort ascending by coins
  const sorted = [...coins].sort((a, b) => a.coins - b.coins);

  if (rtpLevel === 'low') {
    // Lowest coin pot wins -> House keeps maximum profit
    return sorted[0].seat;
  } else if (rtpLevel === 'medium') {
    // Middle pot wins
    return sorted[1].seat;
  } else {
    // 'high': Highest pot wins
    return sorted[2].seat;
  }
};

/**
 * Arrange dealt hands so that the declared winning seat receives the highest-scoring hand
 *
 * @param {'A' | 'B' | 'C'} winSeat
 * @param {Object} dealtResult - From dealThreeHands()
 * @returns {Array<Object>} [handForSeatA, handForSeatB, handForSeatC]
 */
export const alignHandsWithWinnerSeat = (winSeat, dealtResult) => {
  const winnerHand = dealtResult.winningHand;
  const loser1 = dealtResult.losingHands[0];
  const loser2 = dealtResult.losingHands[1];

  if (winSeat === 'A') {
    return [winnerHand, loser1, loser2];
  } else if (winSeat === 'B') {
    return [loser1, winnerHand, loser2];
  } else {
    // Seat C
    return [loser1, loser2, winnerHand];
  }
};

/**
 * Execute full card round resolution:
 * 1. Picks RTP level
 * 2. Selects winning seat based on actual coins placed
 * 3. Deals cards and aligns winning hand to winner seat
 * 4. Returns payload ready for socket emission and DB settlement
 */
export const resolveCardGameRound = async (seatCoins) => {
  const rtpLevel = await pickRtpLevel();
  const winSeat = selectWinningSeat(rtpLevel, seatCoins);
  const dealt = dealThreeHands();
  const finalHands = alignHandsWithWinnerSeat(winSeat, dealt);

  return {
    winnerSeat: winSeat,
    winnerLevel: rtpLevel,
    winnerHandDesc: dealt.winningHand.name,
    hands: {
      seatA: finalHands[0],
      seatB: finalHands[1],
      seatC: finalHands[2]
    },
    clientWinnerSet: finalHands
  };
};
