class CalorieMovementOutput {
  final double bmr;
  final double tdee;
  final double calorieTarget;
  final double kcalPerKm;
  final double stepsPerKm;
  final double kmNeeded;
  final int stepsNeeded;
  final int minutesNeeded;

  const CalorieMovementOutput({
    required this.bmr,
    required this.tdee,
    required this.calorieTarget,
    required this.kcalPerKm,
    required this.stepsPerKm,
    required this.kmNeeded,
    required this.stepsNeeded,
    required this.minutesNeeded,
  });
}

class CalorieMovementEngine {
  // Mifflin-St Jeor
  static double bmr({
    required String sex, // 'male' or 'female'
    required int age,
    required double heightCm,
    required double weightKg,
  }) {
    final s = sex.toLowerCase() == 'male' ? 5 : -161;
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + s;
  }

  static double activityMultiplier(String level) {
    switch (level) {
      case 'sedentary':
        return 1.2;
      case 'light':
        return 1.375;
      case 'moderate':
        return 1.55;
      case 'active':
        return 1.725;
      default:
        return 1.2;
    }
  }

  static CalorieMovementOutput recommend({
    required String sex,
    required int age,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
    required double caloriesIn,
    required int stepsSoFar,
    required int minutesSoFar,
    double deficit = 500,
  }) {
    final b = bmr(sex: sex, age: age, heightCm: heightCm, weightKg: weightKg);
    final t = b * activityMultiplier(activityLevel);
    final target = (t - deficit).clamp(1200, 5000).toDouble();

    final surplus = (caloriesIn - target).clamp(0, 99999).toDouble();

    // kcal/km ≈ 0.7 × weight
    final kcalPerKm = 0.7 * weightKg;

    // Steps/km based on height (rough: stride length ~ 0.415*height for females, 0.413*height for males)
    // km steps = 100000cm / stride(cm)
    final stride = (sex.toLowerCase() == 'male' ? 0.413 : 0.415) * heightCm;
    final stepsPerKm = 100000 / stride;

    final double kmNeeded = surplus == 0 ? 0.0 : (surplus / kcalPerKm).toDouble();
    final stepsNeeded = (kmNeeded * stepsPerKm).round();

    // walking ~ 100 steps/min (very rough)
    final minutesNeeded = (stepsNeeded / 100).ceil();

    return CalorieMovementOutput(
      bmr: b,
      tdee: t,
      calorieTarget: target,
      kcalPerKm: kcalPerKm,
      stepsPerKm: stepsPerKm,
      kmNeeded: kmNeeded,
      stepsNeeded: stepsNeeded,
      minutesNeeded: minutesNeeded,
    );
  }
}
