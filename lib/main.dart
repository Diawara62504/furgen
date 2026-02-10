import 'dart:async';
import 'package:flutter/material.dart';
import 'screens/surah_list_screen.dart';
import 'core/theme/app_theme.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      runApp(const FurqanCoranApp());
    },
    (error, stack) {
      debugPrint('Caught Global Error: $error');
      debugPrint(stack.toString());
    },
  );
}

/// Application principale avec Material 3.
class FurqanCoranApp extends StatelessWidget {
  const FurqanCoranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Furqan Coran',
      themeMode: ThemeMode.system,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SurahListScreen(),
    );
  }
}
