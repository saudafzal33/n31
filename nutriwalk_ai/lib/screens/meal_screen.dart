import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/meal_log.dart';
import '../services/meal_recognition_service.dart';
import '../storage/encrypted_local_store.dart';
import '../utils/ids.dart';

class MealScreen extends StatefulWidget {
  const MealScreen({super.key});

  @override
  State<MealScreen> createState() => _MealScreenState();
}

class _MealScreenState extends State<MealScreen> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AI Meal Recognition', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Photo → backend → calories. If your backend is not set up yet, use manual add. '
            'Humans love skipping steps, so we accommodate.',
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
              ),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : () => _pickAndAnalyze(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Capture'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _pickAndAnalyze(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _busy ? null : _manualAdd,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Manual add'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: FutureBuilder(
              future: context.read<EncryptedLocalStore>().readMeals(),
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final meals = (snap.data as List<MealLog>)..sort((a, b) => b.dateTime.compareTo(a.dateTime));
                if (meals.isEmpty) {
                  return const Center(child: Text('No meals logged yet.'));
                }
                return ListView.separated(
                  itemCount: meals.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final m = meals[i];
                    return Card(
                      child: ListTile(
                        title: Text('${m.totalCalories.toStringAsFixed(0)} kcal'),
                        subtitle: Text('${m.dateTime}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final store = context.read<EncryptedLocalStore>();
                            final all = await store.readMeals();
                            all.removeWhere((x) => x.id == m.id);
                            await store.writeMeals(all);
                            if (mounted) setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final picker = ImagePicker();
      final x = await picker.pickImage(source: source, imageQuality: 85);
      if (x == null) return;

      final file = File(x.path);
      final svc = MealRecognitionService();
      final meal = await svc.analyzeMealPhoto(file);

      await _saveMeal(meal);
      if (mounted) setState(() {});
    } catch (e) {
      setState(() {
        _error = 'Meal analysis failed. If backend is not running, use Manual add.\n\nDetails: $e';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _manualAdd() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Manual calories'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Calories (kcal)'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add')),
          ],
        );
      },
    );

    if (ok != true) return;

    final cals = double.tryParse(controller.text.trim());
    if (cals == null || cals <= 0) return;

    final meal = MealLog(
      id: Ids.ulid(),
      dateTime: DateTime.now(),
      items: [
        MealItem(
          name: 'Manual entry',
          calories: cals,
          protein: 0,
          carbs: 0,
          fat: 0,
          confidence: 1,
        )
      ],
      totalCalories: cals,
    );

    await _saveMeal(meal);
    if (mounted) setState(() {});
  }

  Future<void> _saveMeal(MealLog meal) async {
    final store = context.read<EncryptedLocalStore>();
    final all = await store.readMeals();
    all.add(meal);
    await store.writeMeals(all);
  }
}
