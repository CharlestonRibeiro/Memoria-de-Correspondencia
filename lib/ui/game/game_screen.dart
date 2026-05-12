import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/subject_model.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/pair_viewmodel.dart';
import '../../viewmodels/subject_viewmodel.dart';
import 'widgets/memory_card.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameViewModel>();
    final subjects = context.watch<SubjectViewModel>().subjects;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _Header(game: game, subjects: subjects),
            const SizedBox(height: 16),
            Expanded(child: _Body(game: game)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final GameViewModel game;
  final List<SubjectModel> subjects;
  const _Header({required this.game, required this.subjects});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Jogo',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(width: 24),
        _SubjectDropdown(game: game, subjects: subjects),
        const Spacer(),
        _Stat(label: 'Jogadas', value: '${game.moves}'),
        const SizedBox(width: 24),
        _Stat(label: 'Tempo', value: game.elapsedFormatted),
        const SizedBox(width: 24),
        _Stat(
          label: 'Pares',
          value: game.hasNoPairs ? '—' : '${game.matches}/${game.cards.length ~/ 2}',
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: game.restart,
          icon: const Icon(Icons.refresh_rounded),
          color: Colors.white60,
          tooltip: 'Reiniciar',
        ),
      ],
    );
  }
}

class _SubjectDropdown extends StatelessWidget {
  final GameViewModel game;
  final List<SubjectModel> subjects;
  const _SubjectDropdown({required this.game, required this.subjects});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: game.selectedSubjectId,
          dropdownColor: const Color(0xFF2D2D3A),
          style: const TextStyle(color: Colors.white, fontSize: 14),
          hint: const Text('Todas as matérias',
              style: TextStyle(color: Colors.white60, fontSize: 14)),
          onChanged: (id) => game.startWithSubject(id),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Todas as matérias',
                  style: TextStyle(color: Colors.white)),
            ),
            ...subjects.map((s) => DropdownMenuItem(
                  value: s.id,
                  child: Row(
                    children: [
                      CircleAvatar(
                          radius: 6, backgroundColor: s.color),
                      const SizedBox(width: 8),
                      Text(s.name, style: const TextStyle(color: Colors.white)),
                    ],
                  ),
                )),
          ],
        ),
      ),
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
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  final GameViewModel game;
  const _Body({required this.game});

  @override
  Widget build(BuildContext context) {
    if (game.hasNoPairs) return const _EmptyState();

    return Column(
      children: [
        Expanded(child: _Grid(game: game)),
        if (game.isWon) ...[
          const SizedBox(height: 16),
          _WinBanner(game: game),
        ],
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.style_rounded, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          const Text(
            'Nenhum par encontrado.',
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Crie pares em uma matéria para começar a jogar.',
            style: TextStyle(color: Colors.white24, fontSize: 13),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              // Navega para a aba de matérias via callback no AppShell
              context.read<_NavigationCallback?>()?.call(1);
            },
            icon: const Icon(Icons.library_books_rounded),
            label: const Text('Ir para Matérias'),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F8EF7)),
          ),
        ],
      ),
    );
  }
}

// Callback injetado pelo AppShell para permitir troca de aba
typedef _NavigationCallback = void Function(int index);

class _Grid extends StatelessWidget {
  final GameViewModel game;
  const _Grid({required this.game});

  @override
  Widget build(BuildContext context) {
    final pairVm = context.read<PairViewModel>();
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
        resolveImagePath: pairVm.getImagePath,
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
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
      decoration: BoxDecoration(
        color: const Color(0xFF4FC98E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 12),
          Text(
            'Parabéns! ${game.moves} jogadas · ${game.elapsedFormatted}',
            style: const TextStyle(
                color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 20),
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
