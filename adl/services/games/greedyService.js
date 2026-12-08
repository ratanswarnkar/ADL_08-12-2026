import * as GameConfigModel from '../../models/games/GameConfigModel.js';

/**
 * ============================================================================
 * GREEDY GAME SERVICE (Fruit & Car 8-Slot Roulette)
 * 8 Bodgies with multipliers: [45x, 2x, 20x, 3x, 12x, 5x, 3x, 7x]
 * ============================================================================
 */

export const GREEDY_MULTIPLIERS = {
  0: 45, // Super Car / Gold Fruit (45x)
  1: 2,  // Basic Fruit (2x)
  2: 20, // Luxury Car (20x)
  3: 3,  // Watermelon (3x)
  4: 12, // Sports Car (12x)
  5: 5,  // Orange (5x)
  6: 3,  // Apple (3x)
  7: 7   // Grape / Sedan (7x)
};

export const BODGIE_NAMES = {
  0: 'Ferrari / Golden Dragon (45x)',
  1: 'Lime / Strawberry (2x)',
  2: 'Lamborghini / Phoenix (20x)',
  3: 'Watermelon (3x)',
  4: 'BMW / Tiger (12x)',
  5: 'Orange (5x)',
  6: 'Apple (3x)',
  7: 'Grape / Audi (7x)'
};

/**
 * Pick RTP level (low, medium, high) for Greedy game
 */
export const pickGreedyRtpLevel = async () => {
  let config = await GameConfigModel.getGameConfig('greedy');
  if (!config) return 'low';

  const available = [];
  if (config.low_count > 0) available.push('low');
  if (config.medium_count > 0) available.push('medium');
  if (config.high_count > 0) available.push('high');

  if (available.length === 0) {
    await GameConfigModel.refillLevelCounts('greedy', 2000);
    config = await GameConfigModel.getGameConfig('greedy');
    if (config.low_count > 0) available.push('low');
    if (config.medium_count > 0) available.push('medium');
    if (config.high_count > 0) available.push('high');
  }

  if (available.length === 0) return 'low';

  const chosenLevel = available[Math.floor(Math.random() * available.length)];
  await GameConfigModel.decrementLevelCount('greedy', chosenLevel);
  return chosenLevel;
};

/**
 * Calculate liabilities for all 8 bodgies based on user bets
 * @param {Array<{ bet_target: string|number, bet_amount: number }>} bets
 * @returns {Array<{ bodgie: number, totalBet: number, multiplier: number, liability: number }>}
 */
export const calculateBodgieLiabilities = (bets = []) => {
  const totals = { 0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0 };

  for (const bet of bets) {
    const target = parseInt(bet.bet_target, 10);
    if (!isNaN(target) && target >= 0 && target <= 7) {
      totals[target] = (totals[target] || 0) + Number(bet.bet_amount || 0);
    }
  }

  return Object.keys(totals).map(k => {
    const bodgie = parseInt(k, 10);
    const multiplier = GREEDY_MULTIPLIERS[bodgie] || 2;
    const totalBet = totals[bodgie];
    return {
      bodgie,
      totalBet,
      multiplier,
      liability: totalBet * multiplier
    };
  });
};

/**
 * Select winning bodgie (0 to 7) based on liabilities and RTP level
 *
 * @param {string} rtpLevel - 'low' | 'medium' | 'high'
 * @param {Array<Object>} liabilities - From calculateBodgieLiabilities
 * @returns {{ winnerBodgie: number, multiplier: number, rtpLevel: string }}
 */
export const selectWinningBodgie = (rtpLevel, liabilities) => {
  const totalPot = liabilities.reduce((sum, item) => sum + item.totalBet, 0);

  // If nobody bet, pick a random bodgie
  if (totalPot === 0) {
    const randomBodgie = Math.floor(Math.random() * 8);
    return {
      winnerBodgie: randomBodgie,
      multiplier: GREEDY_MULTIPLIERS[randomBodgie],
      rtpLevel
    };
  }

  // Sort ascending by payout liability (minimum payout first)
  const sortedByLiability = [...liabilities].sort((a, b) => a.liability - b.liability);

  if (rtpLevel === 'low') {
    // Low RTP: House keeps max profit -> Pick bodgie with minimum liability
    const minItem = sortedByLiability[0];
    return {
      winnerBodgie: minItem.bodgie,
      multiplier: minItem.multiplier,
      rtpLevel
    };
  } else if (rtpLevel === 'medium') {
    // Medium RTP: Allow reasonable payout if within 70% of total pot, else minimum liability
    const affordable = sortedByLiability.filter(item => item.liability <= totalPot * 0.70);
    const chosen = affordable.length > 0
      ? affordable[Math.floor(Math.random() * affordable.length)]
      : sortedByLiability[0];

    return {
      winnerBodgie: chosen.bodgie,
      multiplier: chosen.multiplier,
      rtpLevel
    };
  } else {
    // High RTP: Pick uniformly from all bodgies
    const randomItem = liabilities[Math.floor(Math.random() * liabilities.length)];
    return {
      winnerBodgie: randomItem.bodgie,
      multiplier: randomItem.multiplier,
      rtpLevel
    };
  }
};

/**
 * Resolve Greedy round
 */
export const resolveGreedyRound = async (bets = []) => {
  const rtpLevel = await pickGreedyRtpLevel();
  const liabilities = calculateBodgieLiabilities(bets);
  const result = selectWinningBodgie(rtpLevel, liabilities);

  return {
    winnerBodgie: result.winnerBodgie,
    winnerName: BODGIE_NAMES[result.winnerBodgie],
    multiplier: result.multiplier,
    winnerLevel: rtpLevel,
    liabilities
  };
};
