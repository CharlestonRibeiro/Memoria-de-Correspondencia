import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/game_viewmodel.dart';
import 'widgets/memory_card.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _Header(game: game),
              const SizedBox(height: 24),
              Expanded(child: _Grid(game: game)),
              if (game.isWon) ...[
                const SizedBox(height: 24),
                _WinBanner(game: game),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final GameViewModel game;
  const _Header({required this.game});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Memória',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        Row(
          children: [
            _Stat(label: 'Jogadas', value: '${game.moves}'),
            const SizedBox(width: 24),
            _Stat(label: 'Tempo', value: game.elapsedFormatted),
            const SizedBox(width: 24),
            _Stat(label: 'Pares', value: '${game.matches}/${game.cards.length ~/ 2}'),
            const SizedBox(width: 24),
            IconButton(
              onPressed: game.restart,
              icon: const Icon(Icons.refresh_rounded),
              color: Colors.white60,
              tooltip: 'Reiniciar',
            ),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            )),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }
}

class _Grid extends StatelessWidget {
  final GameViewModel game;
  const _Grid({required this.game});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: game.cards.length,
      itemBuilder: (_, i) => MemoryCard(
        card: game.cards[i],
        onTap: () => game.flip(i),
      ),
    );
  }
}

class _WinBanner extends StatelessWidget {
  final GameViewModel game;
  const _WinBanner({required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF4FC98E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Text(
            'Parabéns! ${game.moves} jogadas · ${game.elapsedFormatted}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 24),
          TextButton(
            onPressed: game.restart,
            child: const Text('Jogar novamente',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
