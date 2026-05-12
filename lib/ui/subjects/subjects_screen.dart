import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/subject_model.dart';
import '../../viewmodels/subject_viewmodel.dart';
import 'subject_detail_screen.dart';
import 'subject_form_screen.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SubjectViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(vm: vm),
            const SizedBox(height: 24),
            Expanded(
              child: vm.subjects.isEmpty
                  ? const _EmptyState()
                  : _SubjectList(vm: vm),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, vm, null),
        backgroundColor: const Color(0xFF4F8EF7),
        icon: const Icon(Icons.add),
        label: const Text('Nova matéria'),
      ),
    );
  }

  void _openForm(BuildContext context, SubjectViewModel vm, SubjectModel? subject) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: vm,
          child: SubjectFormScreen(subject: subject),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final SubjectViewModel vm;
  const _Header({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Matérias',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const Spacer(),
        _SortButton(vm: vm),
      ],
    );
  }
}

class _SortButton extends StatelessWidget {
  final SubjectViewModel vm;
  const _SortButton({required this.vm});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<SubjectSort>(
      icon: const Icon(Icons.sort_rounded, color: Colors.white60),
      color: const Color(0xFF2D2D3A),
      onSelected: vm.setSort,
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: SubjectSort.name,
          child: Text('Ordem alfabética', style: TextStyle(color: Colors.white)),
        ),
        PopupMenuItem(
          value: SubjectSort.date,
          child: Text('Data de criação', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.library_books_outlined, size: 64, color: Colors.white24),
          SizedBox(height: 16),
          Text(
            'Nenhuma matéria criada ainda.',
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Clique em "Nova matéria" para começar.',
            style: TextStyle(color: Colors.white24, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SubjectList extends StatelessWidget {
  final SubjectViewModel vm;
  const _SubjectList({required this.vm});

  @override
  Widget build(BuildContext context) {
    final subjects = vm.subjects;
    return ListView.separated(
      itemCount: subjects.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _SubjectTile(
        subject: subjects[i],
        pairCount: vm.pairCount(subjects[i].id),
        vm: vm,
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final SubjectModel subject;
  final int pairCount;
  final SubjectViewModel vm;

  const _SubjectTile({
    required this.subject,
    required this.pairCount,
    required this.vm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: subject.color, width: 4),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SubjectDetailScreen(subject: subject),
        )),
        leading: CircleAvatar(
          backgroundColor: subject.color.withValues(alpha: 0.2),
          child: subject.icon != null
              ? Icon(subject.icon, color: subject.color, size: 20)
              : Text(
                  subject.name[0].toUpperCase(),
                  style: TextStyle(
                    color: subject.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
        title: Text(
          subject.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '$pairCount ${pairCount == 1 ? 'par' : 'pares'}',
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.white38),
              tooltip: 'Editar',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider.value(
                    value: vm,
                    child: SubjectFormScreen(subject: subject),
                  ),
                ),
              ),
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
    final others = vm.subjects.where((s) => s.id != subject.id).toList();

    final action = await showDialog<_DeleteAction>(
      context: context,
      builder: (_) => _DeleteDialog(subject: subject, others: others),
    );

    if (action == null || !context.mounted) return;

    if (action.move) {
      await vm.delete(subject.id, movePairsToSubjectId: action.targetId);
    } else {
      await vm.delete(subject.id);
    }
  }
}

enum _DeleteChoice { delete, move }

class _DeleteAction {
  final bool move;
  final String? targetId;
  const _DeleteAction.delete() : move = false, targetId = null;
  const _DeleteAction.moveTo(this.targetId) : move = true;
}

class _DeleteDialog extends StatefulWidget {
  final SubjectModel subject;
  final List<SubjectModel> others;

  const _DeleteDialog({required this.subject, required this.others});

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  _DeleteChoice _choice = _DeleteChoice.delete;
  String? _targetId;

  @override
  void initState() {
    super.initState();
    if (widget.others.isNotEmpty) _targetId = widget.others.first.id;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2D2D3A),
      title: Text(
        'Excluir "${widget.subject.name}"?',
        style: const TextStyle(color: Colors.white),
      ),
      content: RadioGroup<_DeleteChoice>(
        groupValue: _choice,
        onChanged: (v) { if (v != null) setState(() => _choice = v); },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O que fazer com os pares desta matéria?',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),
            RadioListTile<_DeleteChoice>(
              value: _DeleteChoice.delete,
              title: const Text('Excluir os pares também',
                  style: TextStyle(color: Colors.white)),
            ),
            if (widget.others.isNotEmpty) ...[
              RadioListTile<_DeleteChoice>(
                value: _DeleteChoice.move,
                title: const Text('Mover para outra matéria',
                    style: TextStyle(color: Colors.white)),
              ),
              if (_choice == _DeleteChoice.move)
                Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: DropdownButton<String>(
                    value: _targetId,
                    dropdownColor: const Color(0xFF1A1A2E),
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) => setState(() => _targetId = v),
                    items: widget.others
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ))
                        .toList(),
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: Colors.white38)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            _choice == _DeleteChoice.move
                ? _DeleteAction.moveTo(_targetId)
                : const _DeleteAction.delete(),
          ),
          child: const Text('Excluir', style: TextStyle(color: Color(0xFFE05C5C))),
        ),
      ],
    );
  }
}
