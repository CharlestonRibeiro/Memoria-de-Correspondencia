import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/services/local_storage_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Configurações',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 32),
            const _SectionLabel('Portabilidade de dados'),
            const SizedBox(height: 16),
            _ActionTile(
              icon: Icons.upload_file_rounded,
              color: const Color(0xFF4FC98E),
              title: 'Exportar base de dados',
              subtitle: 'Salva matérias e pares em um arquivo .json',
              onTap: () => _export(context),
            ),
            const SizedBox(height: 12),
            _ActionTile(
              icon: Icons.download_rounded,
              color: const Color(0xFF4F8EF7),
              title: 'Importar base de dados',
              subtitle: 'Carrega um arquivo .json exportado anteriormente',
              onTap: () => _import(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context) async {
    final storage = context.read<LocalStorageService>();
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Exportar dados',
      fileName: 'memoria_correspondencia.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path == null) return;

    try {
      await storage.exportTo(path);
      if (context.mounted) {
        _showSnack(context, 'Exportado com sucesso!', success: true);
      }
    } catch (e) {
      if (context.mounted) {
        _showSnack(context, 'Erro ao exportar: $e', success: false);
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Importar dados',
      type: FileType.custom,
      allowedExtensions: ['json'],
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;

    if (!context.mounted) return;
    final choice = await _showImportDialog(context);
    if (choice == null || !context.mounted) return;

    final storage = context.read<LocalStorageService>();
    try {
      await storage.importFrom(path, merge: choice == _ImportChoice.merge);
      if (context.mounted) {
        _showSnack(context, 'Importado com sucesso! Reinicie o app para ver as mudanças.', success: true);
      }
    } catch (e) {
      if (context.mounted) {
        _showSnack(context, 'Erro ao importar: $e', success: false);
      }
    }
  }

  Future<_ImportChoice?> _showImportDialog(BuildContext context) {
    return showDialog<_ImportChoice>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D3A),
        title: const Text('Como importar?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Deseja substituir todos os dados atuais ou mesclar com os novos?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context, _ImportChoice.replace),
            child: const Text('Substituir',
                style: TextStyle(color: Color(0xFFE05C5C))),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, _ImportChoice.merge),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF4F8EF7)),
            child: const Text('Mesclar'),
          ),
        ],
      ),
    );
  }

  void _showSnack(BuildContext context, String msg, {required bool success}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          success ? const Color(0xFF4FC98E) : const Color(0xFFE05C5C),
    ));
  }
}

enum _ImportChoice { replace, merge }

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        color: Colors.white38,
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2D2D3A),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }
}
