class UserProfile {
  final String sex; // male/female
  final int age;
  final double heightCm;
  final double weightKg;
  final String activityLevel; // sedentary/light/moderate/active

  const UserProfile({
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
  });

  factory UserProfile.initial() => const UserProfile(
        sex: 'male',
        age: 30,
        heightCm: 170,
        weightKg: 75,
        activityLevel: 'sedentary',
      );

  Map<String, dynamic> toJson() => {
        'sex': sex,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'activityLevel': activityLevel,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        sex: (json['sex'] ?? 'male').toString(),
        age: (json['age'] ?? 30) as int,
        heightCm: (json['heightCm'] as num).toDouble(),
        weightKg: (json['weightKg'] as num).toDouble(),
        activityLevel: (json['activityLevel'] ?? 'sedentary').toString(),
      );

  UserProfile copyWith({
    String? sex,
    int? age,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
  }) =>
      UserProfile(
        sex: sex ?? this.sex,
        age: age ?? this.age,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        activityLevel: activityLevel ?? this.activityLevel,
      );
}
