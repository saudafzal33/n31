import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engines/calorie_movement_engine.dart';
import '../storage/encrypted_local_store.dart';
import '../services/step_service.dart';
import '../services/notification_service.dart';
import '../engines/weekly_engine.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = context.watch<StepService>().stepsToday;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: FutureBuilder(
        future: _load(context),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snap.data as _DashData;
          final rec = CalorieMovementEngine.recommend(
            sex: data.sex,
            age: data.age,
            heightCm: data.heightCm,
            weightKg: data.weightKg,
            activityLevel: data.activityLevel,
            caloriesIn: data.todayCalories,
            stepsSoFar: steps,
            minutesSoFar: 0,
          );

          final weekly = WeeklyEngine.compute(
            dailyTargets: data.weekTargets,
            dailyCaloriesIn: data.weekCalories,
            dailySteps: data.weekSteps,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NutriWalk AI', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Today: ${data.todayCalories.toStringAsFixed(0)} kcal in'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatCard(title: 'Steps', value: '$steps'),
                  _StatCard(title: 'Target kcal', value: rec.calorieTarget.toStringAsFixed(0)),
                  _StatCard(title: 'Weekly deficit', value: weekly.weeklyDeficit.toStringAsFixed(0)),
                  _StatCard(title: 'Dynamic step target', value: '${data.dynamicStepTarget}'),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Movement recommendation', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('If you ate over target, here is a gentle alignment (not punishment).'),
                      const SizedBox(height: 8),
                      Text('Extra walk: ${rec.kmNeeded.toStringAsFixed(2)} km'),
                      Text('Steps: ${rec.stepsNeeded}'),
                      Text('Minutes: ${rec.minutesNeeded}'),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () async {
                  final notifications = context.read<NotificationService>();
                  await notifications.scheduleDailyEveningNudge(
                    title: 'NutriWalk AI: evening check',
                    body: 'Open NutriWalk to align steps with today\'s intake.',
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Evening nudge scheduled (8:15 PM daily).')),
                    );
                  }
                },
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Enable evening nudges'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_DashData> _load(BuildContext context) async {
    final store = context.read<EncryptedLocalStore>();
    final meals = await store.readMeals();
    final profile = await store.readProfile();
    final behavior = await store.readBehavior();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayCalories = meals
        .where((m) {
          final d = DateTime(m.dateTime.year, m.dateTime.month, m.dateTime.day);
          return d == today;
        })
        .fold<double>(0, (a, b) => a + b.totalCalories);

    // Weekly quick calc: last 7 days.
    final weekDays = List.generate(7, (i) => today.subtract(Duration(days: i)));
    final dayCalories = <double>[];
    final dayTargets = <double>[];
    final daySteps = <int>[];

    for (final day in weekDays) {
      final cals = meals
          .where((m) {
            final d = DateTime(m.dateTime.year, m.dateTime.month, m.dateTime.day);
            return d == day;
          })
          .fold<double>(0, (a, b) => a + b.totalCalories);

      final rec = CalorieMovementEngine.recommend(
        sex: profile.sex,
        age: profile.age,
        heightCm: profile.heightCm,
        weightKg: profile.weightKg,
        activityLevel: profile.activityLevel,
        caloriesIn: 0,
        stepsSoFar: 0,
        minutesSoFar: 0,
      );

      dayCalories.add(cals);
      dayTargets.add(rec.calorieTarget);
      // Steps are not persisted yet in MVP, so this is a placeholder.
      daySteps.add(0);
    }

    return _DashData(
      todayCalories: todayCalories,
      sex: profile.sex,
      age: profile.age,
      heightCm: profile.heightCm,
      weightKg: profile.weightKg,
      activityLevel: profile.activityLevel,
      dynamicStepTarget: behavior.dynamicStepTarget,
      weekCalories: dayCalories,
      weekTargets: dayTargets,
      weekSteps: daySteps,
    );
  }
}

class _DashData {
  final double todayCalories;
  final String sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final String activityLevel;
  final int dynamicStepTarget;

  final List<double> weekCalories;
  final List<double> weekTargets;
  final List<int> weekSteps;

  _DashData({
    required this.todayCalories,
    required this.sex,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.dynamicStepTarget,
    required this.weekCalories,
    required this.weekTargets,
    required this.weekSteps,
  });
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
