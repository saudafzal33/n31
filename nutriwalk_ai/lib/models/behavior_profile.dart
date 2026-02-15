class BehaviorProfile {
  final double avgSteps7d;
  final double complianceRate;
  final double ignoreRate;
  final int dynamicStepTarget;
  final int preferredActiveHour;

  const BehaviorProfile({
    required this.avgSteps7d,
    required this.complianceRate,
    required this.ignoreRate,
    required this.dynamicStepTarget,
    required this.preferredActiveHour,
  });

  factory BehaviorProfile.initial() => const BehaviorProfile(
        avgSteps7d: 0,
        complianceRate: 0.5,
        ignoreRate: 0,
        dynamicStepTarget: 9000,
        preferredActiveHour: 18,
      );

  Map<String, dynamic> toJson() => {
        'avgSteps7d': avgSteps7d,
        'complianceRate': complianceRate,
        'ignoreRate': ignoreRate,
        'dynamicStepTarget': dynamicStepTarget,
        'preferredActiveHour': preferredActiveHour,
      };

  factory BehaviorProfile.fromJson(Map<String, dynamic> json) => BehaviorProfile(
        avgSteps7d: (json['avgSteps7d'] as num).toDouble(),
        complianceRate: (json['complianceRate'] as num).toDouble(),
        ignoreRate: (json['ignoreRate'] as num).toDouble(),
        dynamicStepTarget: (json['dynamicStepTarget'] as num).toInt(),
        preferredActiveHour: (json['preferredActiveHour'] as num).toInt(),
      );
}
