class WeeklyInsight {
  final double weeklyDeficit;
  final double avgSteps;
  final bool gateAggressiveComp;

  const WeeklyInsight({
    required this.weeklyDeficit,
    required this.avgSteps,
    required this.gateAggressiveComp,
  });
}

class WeeklyEngine {
  static WeeklyInsight compute({
    required List<double> dailyTargets,
    required List<double> dailyCaloriesIn,
    required List<int> dailySteps,
  }) {
    final targetSum = dailyTargets.fold<double>(0, (a, b) => a + b);
    final inSum = dailyCaloriesIn.fold<double>(0, (a, b) => a + b);
    final deficit = targetSum - inSum;

    final double avgSteps = dailySteps.isEmpty
        ? 0.0
        : dailySteps.reduce((a, b) => a + b).toDouble() / dailySteps.length;

    // If weekly deficit is decent, don't punish a bad day with insane compensation.
    final gate = deficit >= 500;

    return WeeklyInsight(
      weeklyDeficit: deficit,
      avgSteps: avgSteps,
      gateAggressiveComp: gate,
    );
  }
}
