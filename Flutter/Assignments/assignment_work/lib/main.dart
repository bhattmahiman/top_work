// import 'package:assignment_work/Local%20Stroge/session_4/task_2.dart';
// import 'package:assignment_work/Local%20Stroge/session_4/task_3.dart';
// import 'package:assignment_work/Local%20Stroge/session_4/task_4.dart';
// import 'package:assignment_work/Local%20Stroge/session_5/home_screen.dart';
// import 'package:assignment_work/Local%20Stroge/session_5/task_2.dart';
// import 'package:assignment_work/Local%20Stroge/session_5/task_3.dart';
import 'package:assignment_work/Local%20Stroge/capstone_session_1/task_2.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(useMaterial3: true),
      home: const Task2(),
    );
  }
}
