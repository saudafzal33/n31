class MealItem {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double confidence;

  const MealItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.confidence,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'confidence': confidence,
      };

  factory MealItem.fromJson(Map<String, dynamic> json) => MealItem(
        name: json['name'] as String,
        calories: (json['calories'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fat: (json['fat'] as num).toDouble(),
        confidence: (json['confidence'] as num).toDouble(),
      );
}

class MealLog {
  final String id;
  final DateTime dateTime;
  final List<MealItem> items;
  final double totalCalories;

  const MealLog({
    required this.id,
    required this.dateTime,
    required this.items,
    required this.totalCalories,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTime': dateTime.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'totalCalories': totalCalories,
      };

  factory MealLog.fromJson(Map<String, dynamic> json) => MealLog(
        id: json['id'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        items: (json['items'] as List)
            .map((e) => MealItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        totalCalories: (json['totalCalories'] as num).toDouble(),
      );
}
