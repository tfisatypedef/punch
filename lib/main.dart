import 'package:flutter/material.dart';

import 'design/app_theme.dart';
import 'screens/app_shell.dart';

void main() {
  runApp(const PunchApp());
}

class PunchApp extends StatelessWidget {
  const PunchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Punch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
