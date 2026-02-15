import '../models/weight_log.dart';

class PlateauDetector {
  // Plateau if no meaningful decrease for 14 consecutive days.
  // "Meaningful" here: -0.2kg or more over the window.
  static bool isPlateau(List<WeightLog> logs) {
    if (logs.length < 14) return false;

    final sorted = [...logs]..sort((a, b) => a.date.compareTo(b.date));
    final last14 = sorted.sublist(sorted.length - 14);

    final start = last14.first.weightKg;
    final end = last14.last.weightKg;

    return (start - end) < 0.2;
  }

  static List<double> movingAverage7(List<WeightLog> logs) {
    final sorted = [...logs]..sort((a, b) => a.date.compareTo(b.date));
    final values = sorted.map((e) => e.weightKg).toList();

    final out = <double>[];
    for (int i = 0; i < values.length; i++) {
      final start = (i - 6).clamp(0, i);
      final window = values.sublist(start, i + 1);
      out.add(window.reduce((a, b) => a + b) / window.length);
    }
    return out;
  }
}
