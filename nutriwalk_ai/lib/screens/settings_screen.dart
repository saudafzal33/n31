import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/behavior_profile.dart';
import '../models/user_profile.dart';
import '../services/notification_service.dart';
import '../services/step_service.dart';
import '../storage/encrypted_local_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: FutureBuilder(
        future: _load(context),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data as _SettingsData;

          return ListView(
            children: [
              Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Profile'),
                  subtitle: Text('${d.profile.sex}, ${d.profile.age}y, ${d.profile.heightCm}cm, ${d.profile.weightKg}kg, ${d.profile.activityLevel}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editProfile(d.profile),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Reset learning'),
                  subtitle: const Text('Sets behavior profile back to defaults'),
                  trailing: const Icon(Icons.restart_alt),
                  onTap: () async {
                    final store = context.read<EncryptedLocalStore>();
                    await store.writeBehavior(BehaviorProfile.initial());
                    if (mounted) setState(() {});
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Delete all local data'),
                  subtitle: const Text('Meals, weights, behavior logs, nudges (encrypted)'),
                  trailing: const Icon(Icons.delete_forever_outlined),
                  onTap: () async {
                    final store = context.read<EncryptedLocalStore>();
                    await store.wipeAll();
                    if (mounted) setState(() {});
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Disable evening nudges'),
                  trailing: const Icon(Icons.notifications_off_outlined),
                  onTap: () async {
                    final notifications = context.read<NotificationService>();
                    await notifications.cancelEveningNudge();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Evening nudge disabled.')),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Reset step baseline'),
                  subtitle: const Text('Useful if pedometer starts counting from an old value'),
                  trailing: const Icon(Icons.directions_walk_outlined),
                  onTap: () {
                    context.read<StepService>().resetBaseline();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Step baseline reset.')),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Build-time config:\n'
                '• Backend URL is set via --dart-define=BACKEND_BASE_URL\n'
                '• Android signing is set via Codemagic environment vars\n\n'
                'If you want Health Connect (Android) instead of pedometer fallback, you\'ll add a plugin + permissions in android/ and a small service update.',
              ),
            ],
          );
        },
      ),
    );
  }

  Future<_SettingsData> _load(BuildContext context) async {
    final store = context.read<EncryptedLocalStore>();
    final profile = await store.readProfile();
    return _SettingsData(profile: profile);
  }

  Future<void> _editProfile(UserProfile current) async {
    final sex = ValueNotifier(current.sex);
    final activity = ValueNotifier(current.activityLevel);
    final ageCtrl = TextEditingController(text: current.age.toString());
    final hCtrl = TextEditingController(text: current.heightCm.toStringAsFixed(0));
    final wCtrl = TextEditingController(text: current.weightKg.toStringAsFixed(1));

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder(
                  valueListenable: sex,
                  builder: (context, v, _) => DropdownButtonFormField<String>(
                    value: v,
                    items: const [
                      DropdownMenuItem(value: 'male', child: Text('Male')),
                      DropdownMenuItem(value: 'female', child: Text('Female')),
                    ],
                    onChanged: (x) => sex.value = x ?? 'male',
                    decoration: const InputDecoration(labelText: 'Sex'),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(controller: ageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age')),
                const SizedBox(height: 8),
                TextField(controller: hCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Height (cm)')),
                const SizedBox(height: 8),
                TextField(controller: wCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Weight (kg)')),
                const SizedBox(height: 8),
                ValueListenableBuilder(
                  valueListenable: activity,
                  builder: (context, v, _) => DropdownButtonFormField<String>(
                    value: v,
                    items: const [
                      DropdownMenuItem(value: 'sedentary', child: Text('Sedentary')),
                      DropdownMenuItem(value: 'light', child: Text('Light')),
                      DropdownMenuItem(value: 'moderate', child: Text('Moderate')),
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                    ],
                    onChanged: (x) => activity.value = x ?? 'sedentary',
                    decoration: const InputDecoration(labelText: 'Activity level'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
          ],
        );
      },
    );

    if (ok != true) return;

    final age = int.tryParse(ageCtrl.text.trim()) ?? current.age;
    final height = double.tryParse(hCtrl.text.trim()) ?? current.heightCm;
    final weight = double.tryParse(wCtrl.text.trim()) ?? current.weightKg;

    final updated = current.copyWith(
      sex: sex.value,
      age: age,
      heightCm: height,
      weightKg: weight,
      activityLevel: activity.value,
    );

    final store = context.read<EncryptedLocalStore>();
    await store.writeProfile(updated);

    if (mounted) setState(() {});
  }
}

class _SettingsData {
  final UserProfile profile;
  _SettingsData({required this.profile});
}
