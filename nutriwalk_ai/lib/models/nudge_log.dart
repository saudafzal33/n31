class NudgeLog {
  final String id;
  final DateTime dateTime;
  final String decision;
  final String userAction;

  const NudgeLog({
    required this.id,
    required this.dateTime,
    required this.decision,
    required this.userAction,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'decision': decision,
        'userAction': userAction,
      };

  factory NudgeLog.fromJson(Map<String, dynamic> json) => NudgeLog(
        id: json['id'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        decision: json['decision'] as String,
        userAction: json['userAction'] as String,
      );
}
