// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、ゲーム画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/game_screen.dart';

void main() {
  runApp(const DiceGambleApp());
}

class DiceGambleApp extends StatelessWidget {
  const DiceGambleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'サイコロギャンブル',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
      ),
      home: const GameScreen(),
    );
  }
}
