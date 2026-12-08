import 'package:flutter/material.dart';
import 'pages/main_shell.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MoneyTrackerApp());
}

class MoneyTrackerApp extends StatelessWidget {
  const MoneyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Money Tracker',
      theme: buildAppTheme(),
      home: const MainShell(),
    );
  }
}
