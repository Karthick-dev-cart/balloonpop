import 'package:flutter/material.dart';

import 'screens/game_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BalloonPopApp());
}

class BalloonPopApp extends StatelessWidget {
  const BalloonPopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Balloon Pop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const GameScreen(),
    );
  }
}
