import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';
import 'home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  final bool savedDarkMode = preferences.getBool('dark_mode') ?? false;

  final bool savedLoginStatus = preferences.getBool('logged_in') ?? false;

  final String savedStudentName = preferences.getString('student_name') ?? '';

  runApp(
    ChangeNotifierProvider(
      create: (context) => AppSettings(
        isDarkMode: savedDarkMode,
        loggedIn: savedLoginStatus,
        studentName: savedStudentName,
        preferences: preferences,
      ),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Study Planner',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: const StudyPlannerScreen(),
        );
      },
    );
  }
}
