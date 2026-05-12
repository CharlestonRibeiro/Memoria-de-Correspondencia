import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/pair_model.dart';
import '../../data/models/subject_model.dart';
import '../../viewmodels/game_viewmodel.dart';
import '../../viewmodels/pair_viewmodel.dart';
import '../../viewmodels/subject_viewmodel.dart';
import '../pairs/pair_form_screen.dart';
import 'subject_form_screen.dart';

class SubjectDetailScreen extends StatelessWidget {
  final SubjectModel subject;
  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    final pairVm = context.watch<PairViewModel>();
    final pairs = pairVm.bySubject(subject.id);
    // Refresh subject in case it was edited
    final current = context.watch<SubjectViewModel>().subjects
        .firstWhere((s) => s.id == subject.id, orElse: () => subject);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: current.color.withValues(alpha: 0.25),
              child: current.icon != null
                  ? Icon(current.icon, color: current.color, size: 14)
                  : Text(current.name[0].toUpperCase(),
                      style: TextStyle(
                          color: current.color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 10),
            Text(current.name),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Editar matéria',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: context.read<SubjectViewModel>(),
                child: SubjectFormScreen(subject: current),
              ),
            )),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: pairs.length < 2
                ? null
                : () {
                    context
                        .read<GameViewModel>()
                        .startWithSubject(current.id);
                    Navigator.of(context).pop();
                  },
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(pairs.length < 2
                ? 'Mín. 2 pares'
                : 'Jogar (${pairs.length} pares)'),
            style: FilledButton.styleFrom(
              backgroundColor: current.color,
              disabledBackgroundColor: Colors.white12,
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: pairs.isEmpty
          ? const _EmptyPairs()
          : _PairList(pairs: pairs, subject: current, pairVm: pairVm),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PairFormScreen(preselectedSubjectId: current.id),
        )),
        backgroundColor: current.color,
        icon: const Icon(Icons.add),
        label: const Text('Novo par'),
      ),
    );
  }
}

class _EmptyPairs extends StatelessWidget {
  const _EmptyPairs();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.style_outlined, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text('Nenhum par criado ainda.',
              style: TextStyle(color: Colors.white38, fontSize: 16)),
          SizedBox(height: 8),
          Text('Clique em "Novo par" para adicionar.',
              style: TextStyle(color: Colors.white24, fontSize: 13)),
        ],
      ),
    );
  }
}

class _PairList extends StatelessWidget {
  final List<PairModel> pairs;
  final SubjectModel subject;
  final PairViewModel pairVm;

  const _PairList({
    required this.pairs,
    required this.subject,
    required this.pairVm,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: pairs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _PairTile(
        pair: pairs[i],
        subject: subject,
        pairVm: pairVm,
      ),
    );
  }
}

class _PairTile extends StatelessWidget {
  final PairModel pair;
  final SubjectModel subject;
  final PairViewModel pairVm;

  const _PairTile({
    required this.pair,
    required this.subject,
    required this.pairVm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: subject.color, width: 3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _SidePreview(label: 'A', pair: pair, sideA: true, pairVm: pairVm)),
            Container(width: 1, height: 40, color: Colors.white12,
                margin: const EdgeInsets.symmetric(horizontal: 12)),
            Expanded(child: _SidePreview(label: 'B', pair: pair, sideA: false, pairVm: pairVm)),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white38),
              tooltip: 'Editar',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => PairFormScreen(pair: pair),
              )),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white38),
              tooltip: 'Excluir',
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D3A),
        title: const Text('Excluir par?', style: TextStyle(color: Colors.white)),
        content: const Text('Esta ação não pode ser desfeita.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar',
                  style: TextStyle(color: Colors.white38))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir',
                  style: TextStyle(color: Color(0xFFE05C5C)))),
        ],
      ),
    );
    if (confirm == true) await pairVm.delete(pair);
  }
}

class _SidePreview extends StatelessWidget {
  final String label;
  final PairModel pair;
  final bool sideA;
  final PairViewModel pairVm;

  const _SidePreview({
    required this.label,
    required this.pair,
    required this.sideA,
    required this.pairVm,
  });

  @override
  Widget build(BuildContext context) {
    final content = sideA ? pair.sideA : pair.sideB;
    final filename = sideA ? pair.imageFilenameA : pair.imageFilenameB;
    final imagePath = filename != null ? pairVm.getImagePath(filename) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lado $label',
            style: const TextStyle(color: Colors.white38, fontSize: 10)),
        const SizedBox(height: 4),
        if (imagePath != null && File(imagePath).existsSync())
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.file(File(imagePath),
                height: 40, width: 60, fit: BoxFit.cover),
          ),
        Text(
          content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ],
    );
  }
}
