import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engines/weekly_engine.dart';
import '../storage/encrypted_local_store.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: FutureBuilder(
        future: _load(context),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());

          final d = snap.data as _InsightData;
          final weekly = WeeklyEngine.compute(
            dailyTargets: d.dailyTargets,
            dailyCaloriesIn: d.dailyCalories,
            dailySteps: d.dailySteps,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Weekly Intelligence', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Weekly deficit: ${weekly.weeklyDeficit.toStringAsFixed(0)} kcal'),
                      Text('Avg steps: ${weekly.avgSteps.toStringAsFixed(0)}'),
                      const SizedBox(height: 8),
                      Text(
                        weekly.gateAggressiveComp
                            ? 'You\'re in a good weekly range. No need for harsh daily compensation.'
                            : 'Weekly deficit is small. Aim for gentle consistency (not punishment).',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Behavior profile', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('Avg steps (7d): ${d.avgSteps7d.toStringAsFixed(0)}'),
                      Text('Compliance rate: ${(d.complianceRate * 100).toStringAsFixed(0)}%'),
                      Text('Ignore rate: ${(d.ignoreRate * 100).toStringAsFixed(0)}%'),
                      Text('Dynamic step target: ${d.dynamicStepTarget}'),
                      Text('Preferred active hour: ${d.preferredActiveHour}:00'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Note: In this MVP, steps are read live via pedometer fallback. '
                'Health Connect integration can be added (Android) once you provide package name + signing setup.',
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_InsightData> _load(BuildContext context) async {
    final store = context.read<EncryptedLocalStore>();
    final behavior = await store.readBehavior();

    // Placeholder weekly arrays (until steps/activity are persisted).
    final dailyTargets = List<double>.filled(7, 2000);
    final dailyCalories = List<double>.filled(7, 0);
    final dailySteps = List<int>.filled(7, 0);

    return _InsightData(
      dailyTargets: dailyTargets,
      dailyCalories: dailyCalories,
      dailySteps: dailySteps,
      avgSteps7d: behavior.avgSteps7d,
      complianceRate: behavior.complianceRate,
      ignoreRate: behavior.ignoreRate,
      dynamicStepTarget: behavior.dynamicStepTarget,
      preferredActiveHour: behavior.preferredActiveHour,
    );
  }
}

class _InsightData {
  final List<double> dailyTargets;
  final List<double> dailyCalories;
  final List<int> dailySteps;

  final double avgSteps7d;
  final double complianceRate;
  final double ignoreRate;
  final int dynamicStepTarget;
  final int preferredActiveHour;

  _InsightData({
    required this.dailyTargets,
    required this.dailyCalories,
    required this.dailySteps,
    required this.avgSteps7d,
    required this.complianceRate,
    required this.ignoreRate,
    required this.dynamicStepTarget,
    required this.preferredActiveHour,
  });
}
