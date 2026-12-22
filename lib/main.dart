import 'package:flutter/material.dart';

import 'app.dart';
import 'router.dart';
import 'service/app_services.dart';
import 'service/setting_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // needed before reading the device
  await storage.load();

  // Someone who already gave their name does not see Welcome again
  final name = await SettingsService().loadFullName();
  if (name != null) router.go('/home');

  runApp(const LomhoApp());
}
