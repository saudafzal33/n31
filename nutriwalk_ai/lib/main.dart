import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_shell.dart';
import 'storage/encrypted_local_store.dart';
import 'services/notification_service.dart';
import 'services/step_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = EncryptedLocalStore();
  await store.init();

  final notifications = NotificationService();
  await notifications.init();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: store),
        Provider.value(value: notifications),
        ChangeNotifierProvider(create: (_) => StepService()..init()),
      ],
      child: const NutriWalkApp(),
    ),
  );
}

class NutriWalkApp extends StatelessWidget {
  const NutriWalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriWalk AI',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      home: const HomeShell(),
    );
  }
}
