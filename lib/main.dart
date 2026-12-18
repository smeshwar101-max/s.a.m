import 'package:flutter/material.dart';
import 'controllers/app_preferences_controller.dart';
import 'screens/sam_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await samPrefs.loadSavedPreferences();
  runApp(const SamCalcEntryApp());
}

class SamCalcEntryApp extends StatelessWidget {
  const SamCalcEntryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final dark = samPrefs.isDarkMode;
        final isEn = samPrefs.isEnglish;
        return MaterialApp(
          title: 'SAM Calc',
          debugShowCheckedModeBanner: false,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => Directionality(
            textDirection: isEn ? TextDirection.ltr : TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2E8B57),
              primary: const Color(0xFF0D3B46),
              secondary: const Color(0xFFF5B014),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFEEF3F5),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2E8B57),
              primary: const Color(0xFF1A6B52),
              secondary: const Color(0xFFF5B014),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0B161B),
            useMaterial3: true,
          ),
          home: const SamLoginScreen(navigateToHomeOnSuccess: true),
        );
      },
    );
  }
}
