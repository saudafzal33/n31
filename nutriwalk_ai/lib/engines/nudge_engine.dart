import '../models/nudge_log.dart';

class NudgeDecision {
  final bool shouldNudge;
  final String reason;
  final String tone; // gentle / firm

  const NudgeDecision({required this.shouldNudge, required this.reason, required this.tone});
}

class NudgeEngine {
  static NudgeDecision decide({
    required DateTime now,
    required double caloriesIn,
    required double calorieTarget,
    required int steps,
    required int dynamicStepTarget,
    required double weeklyDeficit,
    required List<NudgeLog> logs,
  }) {
    // Window 8-9 PM
    if (now.hour < 20 || now.hour >= 21) {
      return const NudgeDecision(shouldNudge: false, reason: 'Outside window', tone: 'gentle');
    }

    // Max 1/day
    final today = DateTime(now.year, now.month, now.day);
    final already = logs.any((l) {
      final d = DateTime(l.dateTime.year, l.dateTime.month, l.dateTime.day);
      return d == today;
    });
    if (already) {
      return const NudgeDecision(shouldNudge: false, reason: 'Already nudged today', tone: 'gentle');
    }

    // Suppress after 3 ignored in 7 days
    final weekAgo = now.subtract(const Duration(days: 7));
    final last7 = logs.where((l) => l.dateTime.isAfter(weekAgo)).toList();
    final ignored = last7.where((l) => l.userAction == 'ignored').length;
    if (ignored >= 3) {
      return const NudgeDecision(shouldNudge: false, reason: 'Suppressed due to fatigue', tone: 'gentle');
    }

    final overCalories = caloriesIn > calorieTarget;
    final underSteps = steps < dynamicStepTarget;
    final weakWeekly = weeklyDeficit < 500;

    if (!(overCalories && underSteps && weakWeekly)) {
      return const NudgeDecision(shouldNudge: false, reason: 'Conditions not met', tone: 'gentle');
    }

    final tone = ignored >= 2 ? 'gentle' : 'firm';
    return NudgeDecision(shouldNudge: true, reason: 'Evening alignment needed', tone: tone);
  }
}
