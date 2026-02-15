import '../models/behavior_profile.dart';

class LearningEngine {
  static BehaviorProfile adapt({
    required BehaviorProfile current,
    required double complianceRate,
    required double ignoreRate,
    required double avgSteps7d,
    required int preferredActiveHour,
  }) {
    int target = current.dynamicStepTarget;

    if (complianceRate >= 0.7) {
      target = (target + 500).clamp(8000, 12000);
    } else if (complianceRate <= 0.4) {
      target = (target - 500).clamp(8000, 12000);
    }

    return BehaviorProfile(
      avgSteps7d: avgSteps7d,
      complianceRate: complianceRate,
      ignoreRate: ignoreRate,
      dynamicStepTarget: target,
      preferredActiveHour: preferredActiveHour,
    );
  }
}
