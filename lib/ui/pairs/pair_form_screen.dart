import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/pair_model.dart';
import '../../viewmodels/pair_viewmodel.dart';

class PairFormScreen extends StatefulWidget {
  final PairModel? pair;
  final String? preselectedSubjectId;

  const PairFormScreen({super.key, this.pair, this.preselectedSubjectId});

  @override
  State<PairFormScreen> createState() => _PairFormScreenState();
}

class _PairFormScreenState extends State<PairFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _sideAController;
  late final TextEditingController _sideBController;
  late String? _selectedSubjectId;

  String? _imageFilenameA;
  String? _imageFilenameB;
  String? _pendingImagePathA; // caminho local antes de salvar
  String? _pendingImagePathB;

  bool get _isEditing => widget.pair != null;

  @override
  void initState() {
    super.initState();
    _sideAController = TextEditingController(text: widget.pair?.sideA ?? '');
    _sideBController = TextEditingController(text: widget.pair?.sideB ?? '');
    _selectedSubjectId =
        widget.pair?.subjectId ?? widget.preselectedSubjectId;
    _imageFilenameA = widget.pair?.imageFilenameA;
    _imageFilenameB = widget.pair?.imageFilenameB;
  }

  @override
  void dispose() {
    _sideAController.dispose();
    _sideBController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PairViewModel>();
    final subjects = vm.subjectOptions;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121F),
        foregroundColor: Colors.white,
        title: Text(_isEditing ? 'Editar par' : 'Novo par'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _SectionLabel('Matéria *'),
            const SizedBox(height: 8),
            _SubjectDropdown(
              subjects: subjects,
              value: _selectedSubjectId,
              onChanged: (v) => setState(() => _selectedSubjectId = v),
            ),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _SideField(
                    label: 'Lado A *',
                    hint: 'Pergunta, termo, artigo…',
                    controller: _sideAController,
                    imageFilename: _imageFilenameA,
                    pendingImagePath: _pendingImagePathA,
                    resolveImagePath: vm.getImagePath,
                    onPickImage: () => _pickImage(vm, side: 'A'),
                    onRemoveImage: () => setState(() {
                      _imageFilenameA = null;
                      _pendingImagePathA = null;
                    }),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SideField(
                    label: 'Lado B *',
                    hint: 'Resposta, definição, conteúdo…',
                    controller: _sideBController,
                    imageFilename: _imageFilenameB,
                    pendingImagePath: _pendingImagePathB,
                    resolveImagePath: vm.getImagePath,
                    onPickImage: () => _pickImage(vm, side: 'B'),
                    onRemoveImage: () => setState(() {
                      _imageFilenameB = null;
                      _pendingImagePathB = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _FormatHelp(),
            const SizedBox(height: 32),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F8EF7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _submit(vm),
              child: Text(
                _isEditing ? 'Salvar alterações' : 'Criar par',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(PairViewModel vm, {required String side}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;

    setState(() {
      if (side == 'A') {
        _pendingImagePathA = path;
        _imageFilenameA = null; // será salvo ao submeter
      } else {
        _pendingImagePathB = path;
        _imageFilenameB = null;
      }
    });
  }

  Future<void> _submit(PairViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubjectId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma matéria.')),
      );
      return;
    }

    // Salva imagens pendentes
    String? filenameA = _imageFilenameA;
    String? filenameB = _imageFilenameB;
    if (_pendingImagePathA != null) {
      filenameA = await vm.saveImage(_pendingImagePathA!);
    }
    if (_pendingImagePathB != null) {
      filenameB = await vm.saveImage(_pendingImagePathB!);
    }

    if (_isEditing) {
      await vm.update(widget.pair!.copyWith(
        subjectId: _selectedSubjectId,
        sideA: _sideAController.text.trim(),
        sideB: _sideBController.text.trim(),
        imageFilenameA: filenameA,
        imageFilenameB: filenameB,
        clearImageA: filenameA == null,
        clearImageB: filenameB == null,
      ));
    } else {
      await vm.create(
        subjectId: _selectedSubjectId!,
        sideA: _sideAController.text.trim(),
        sideB: _sideBController.text.trim(),
        imageFilenameA: filenameA,
        imageFilenameB: filenameB,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }
}

class _SubjectDropdown extends StatelessWidget {
  final List<({String id, String name})> subjects;
  final String? value;
  final ValueChanged<String?> onChanged;

  const _SubjectDropdown({
    required this.subjects,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: const Color(0xFF2D2D3A),
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration('Selecione uma matéria'),
      validator: (v) => v == null ? 'Obrigatório' : null,
      onChanged: onChanged,
      items: subjects
          .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
          .toList(),
    );
  }
}

class _SideField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? imageFilename;
  final String? pendingImagePath;
  final String Function(String) resolveImagePath;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;

  const _SideField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.imageFilename,
    required this.pendingImagePath,
    required this.resolveImagePath,
    required this.onPickImage,
    required this.onRemoveImage,
  });

  String? get _displayImagePath {
    if (pendingImagePath != null) return pendingImagePath;
    if (imageFilename != null) return resolveImagePath(imageFilename!);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(label),
        const SizedBox(height: 4),
        _FormatToolbar(controller: controller),
        const SizedBox(height: 4),
        TextFormField(
          controller: controller,
          maxLines: 6,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: _inputDecoration(hint),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Obrigatório' : null,
        ),
        const SizedBox(height: 8),
        if (_displayImagePath != null &&
            File(_displayImagePath!).existsSync()) ...[
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(_displayImagePath!),
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onRemoveImage,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        TextButton.icon(
          onPressed: onPickImage,
          icon: const Icon(Icons.image_outlined, size: 18),
          label: Text(_displayImagePath != null ? 'Trocar imagem' : 'Adicionar imagem'),
          style: TextButton.styleFrom(foregroundColor: Colors.white54),
        ),
      ],
    );
  }
}

class _FormatToolbar extends StatelessWidget {
  final TextEditingController controller;
  const _FormatToolbar({required this.controller});

  void _insert(String before, String after) {
    final sel = controller.selection;
    final text = controller.text;
    final selected = sel.isValid && !sel.isCollapsed
        ? text.substring(sel.start, sel.end)
        : '';
    final newText = text.replaceRange(
      sel.isValid ? sel.start : text.length,
      sel.isValid ? sel.end : text.length,
      '$before$selected$after',
    );
    controller.value = controller.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(
        offset: (sel.isValid ? sel.start : text.length) +
            before.length +
            selected.length,
      ),
    );
  }

  void _insertLine(String prefix) {
    final text = controller.text;
    final newText = text.isEmpty ? prefix : '$text\n$prefix';
    controller.value = controller.value.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ToolbarBtn(
          label: 'B',
          bold: true,
          tooltip: 'Negrito (**texto**)',
          onTap: () => _insert('**', '**'),
        ),
        _ToolbarBtn(
          label: '•',
          tooltip: 'Item de lista (- item)',
          onTap: () => _insertLine('- '),
        ),
        _ToolbarBtn(
          label: '↵',
          tooltip: 'Quebra de linha',
          onTap: () => _insertLine(''),
        ),
      ],
    );
  }
}

class _ToolbarBtn extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onTap;
  final bool bold;

  const _ToolbarBtn({
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white60,
              fontSize: 13,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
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

class _FormatHelp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D3A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Formatação: **negrito**  •  - item de lista  •  use ↵ para nova linha',
        style: TextStyle(color: Colors.white38, fontSize: 11),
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
