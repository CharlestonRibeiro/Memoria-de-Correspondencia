import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/subject_model.dart';
import '../../viewmodels/subject_viewmodel.dart';

const _kColors = [
  Color(0xFF4F8EF7),
  Color(0xFFE05C5C),
  Color(0xFF4FC98E),
  Color(0xFFF7C34F),
  Color(0xFFB44FF7),
  Color(0xFFF7724F),
  Color(0xFF4FD6F7),
  Color(0xFF8EF74F),
  Color(0xFFFC5C7D),
  Color(0xFF43CEA2),
];

const _kIcons = [
  Icons.book_rounded,
  Icons.gavel_rounded,
  Icons.account_balance_rounded,
  Icons.science_rounded,
  Icons.calculate_rounded,
  Icons.language_rounded,
  Icons.history_edu_rounded,
  Icons.psychology_rounded,
  Icons.edit_note_rounded,
  Icons.lightbulb_rounded,
];

class SubjectFormScreen extends StatefulWidget {
  final SubjectModel? subject;
  const SubjectFormScreen({super.key, this.subject});

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late Color _selectedColor;
  IconData? _selectedIcon;

  bool get _isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject?.name ?? '');
    _selectedColor = widget.subject != null
        ? widget.subject!.color
        : _kColors.first;
    _selectedIcon = widget.subject?.icon;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SubjectViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Editar matéria' : 'Nova matéria'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _SectionLabel('Nome da matéria'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration('Ex.: Direito Constitucional'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
            ),
            const SizedBox(height: 28),
            _SectionLabel('Cor da matéria'),
            const SizedBox(height: 12),
            _ColorPicker(
              selected: _selectedColor,
              onSelect: (c) => setState(() => _selectedColor = c),
            ),
            const SizedBox(height: 28),
            _SectionLabel('Ícone (opcional)'),
            const SizedBox(height: 12),
            _IconPicker(
              selected: _selectedIcon,
              color: _selectedColor,
              onSelect: (icon) => setState(() => _selectedIcon = icon),
            ),
            const SizedBox(height: 40),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F8EF7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _submit(vm),
              child: Text(
                _isEditing ? 'Salvar alterações' : 'Criar matéria',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit(SubjectViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;

    if (_isEditing) {
      final updated = widget.subject!.copyWith(
        name: _nameController.text.trim(),
        colorValue: _selectedColor.toARGB32(),
        iconCodePoint: _selectedIcon?.codePoint,
        clearIcon: _selectedIcon == null,
      );
      await vm.update(updated);
    } else {
      await vm.create(
        name: _nameController.text.trim(),
        colorValue: _selectedColor.toARGB32(),
        iconCodePoint: _selectedIcon?.codePoint,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white70,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final Color selected;
  final ValueChanged<Color> onSelect;
  const _ColorPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _kColors.map((c) {
        final isSelected = c.toARGB32() == selected.toARGB32();
        return GestureDetector(
          onTap: () => onSelect(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 8)]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        );
      }).toList(),
    );
  }
}

class _IconPicker extends StatelessWidget {
  final IconData? selected;
  final Color color;
  final ValueChanged<IconData?> onSelect;
  const _IconPicker({
    required this.selected,
    required this.color,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        // opção "sem ícone"
        _IconOption(
          icon: null,
          selected: selected == null,
          color: color,
          onTap: () => onSelect(null),
        ),
        ..._kIcons.map((icon) => _IconOption(
              icon: icon,
              selected: selected?.codePoint == icon.codePoint,
              color: color,
              onTap: () => onSelect(icon),
            )),
      ],
    );
  }
}

class _IconOption extends StatelessWidget {
  final IconData? icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _IconOption({
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.2)
              : const Color(0xFF2D2D3A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Center(
          child: icon == null
              ? Text('—',
                  style: TextStyle(
                      color: selected ? color : Colors.white38, fontSize: 18))
              : Icon(icon,
                  color: selected ? color : Colors.white38, size: 24),
        ),
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.white24),
    filled: true,
    fillColor: const Color(0xFF2D2D3A),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF4F8EF7), width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE05C5C), width: 2),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFE05C5C), width: 2),
    ),
  );
}
