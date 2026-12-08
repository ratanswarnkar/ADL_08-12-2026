export function calculateProfileMatch(user, opponent) {
  let score = 0;
  let totalWeight = 0;

  // =========================
  // 1️⃣ Interest Match (40%)
  // =========================
  totalWeight += 40;
  if (user.interests && opponent.interests) {
    const userInterests = new Set(user.interests);
    const opponentInterests = new Set(opponent.interests);

    const common = [...userInterests].filter(i =>
      opponentInterests.has(i)
    );

    const interestScore =
      (common.length / Math.max(userInterests.size, 1)) * 40;

    score += interestScore;
  }

  // =========================
  // 2️⃣ Gender Preference (30%)
  // =========================
  totalWeight += 30;
  if (
    user.gender_preference?.includes(opponent.gender) &&
    opponent.gender_preference?.includes(user.gender)
  ) {
    score += 30;
  }

  // =========================
  // 3️⃣ Age Range Match (15%)
  // =========================
  totalWeight += 15;
  if (
    opponent.age >= user.min_age &&
    opponent.age <= user.max_age &&
    user.age >= opponent.min_age &&
    user.age <= opponent.max_age
  ) {
    score += 15;
  }

  // =========================
  // 4️⃣ Location Match (10%)
  // =========================
  totalWeight += 10;
  if (user.city && user.city === opponent.city) {
    score += 10;
  }

  // =========================
  // 5️⃣ Profile Completion (5%)
  // =========================
  totalWeight += 5;
  if (opponent.profile_completed) {
    score += 5;
  }

  // =========================
  // 🎯 Final Percentage
  // =========================
  return Math.round((score / totalWeight) * 100);
}
