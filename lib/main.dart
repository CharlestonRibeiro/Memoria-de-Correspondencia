import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_controller.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const MemoryApp());
}

class MemoryApp extends StatelessWidget {
  const MemoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: MaterialApp(
        title: 'Jogo da Memória',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: const GameScreen(),
      ),
    );
  }
}
