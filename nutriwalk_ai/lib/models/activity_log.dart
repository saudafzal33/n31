class ActivityLog {
  final DateTime date;
  final int steps;
  final double distanceKm;
  final int activeMinutes;

  const ActivityLog({
    required this.date,
    required this.steps,
    required this.distanceKm,
    required this.activeMinutes,
  });

  Map<String, dynamic> toJson() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'steps': steps,
        'distanceKm': distanceKm,
        'activeMinutes': activeMinutes,
      };

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
        date: DateTime.parse(json['date'] as String),
        steps: (json['steps'] as num).toInt(),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        activeMinutes: (json['activeMinutes'] as num).toInt(),
      );
}
