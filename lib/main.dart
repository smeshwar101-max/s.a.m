import 'package:flutter/material.dart';
import 'controllers/app_preferences_controller.dart';
import 'screens/home_menu_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await samPrefs.loadSavedPreferences();
  runApp(const SamEnergyNativeApp());
}
