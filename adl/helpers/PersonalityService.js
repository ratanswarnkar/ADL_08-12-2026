export const PersonalityService = {
  computeScores(answers, options) {
    let totalScore = 0;
    let maxScore = answers.length * 5; // since max score per question = 5

    answers.forEach(ans => {
      const opt = options.find(o => o.id === ans.option_id);
      if (!opt) return;

      // convert position → score automatically
      const score = positionToScore(opt.position);
      totalScore += score;
    });

    // calculate percent
    const percent = (totalScore / maxScore) * 100;

    return {
      totalScore,
      maxScore,
      percent: Math.round(percent)
    };
  }
};

// helper function
function positionToScore(position) {
  if (position >= 90) return 5;
  if (position >= 60) return 4;
  if (position >= 40) return 3;
  if (position >= 20) return 2;
  return 1;
}
