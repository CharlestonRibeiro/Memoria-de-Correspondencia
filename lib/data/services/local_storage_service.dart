import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LocalStorageService {
  static const _dirName = 'memoria_correspondencia';
  static const _fileName = 'data.json';
  static const _version = 1;

  late final File _dataFile;

  Future<void> init() async {
    final docDir = await getApplicationDocumentsDirectory();
    final appDir = Directory('${docDir.path}/$_dirName');
    if (!appDir.existsSync()) appDir.createSync(recursive: true);
    _dataFile = File('${appDir.path}/$_fileName');
  }

  Future<Map<String, dynamic>> read() async {
    if (!_dataFile.existsSync()) {
      return {'version': _version, 'subjects': [], 'pairs': []};
    }
    return jsonDecode(_dataFile.readAsStringSync()) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> data) async {
    _dataFile.writeAsStringSync(jsonEncode(data));
  }

  // Exporta para um arquivo escolhido pelo usuário (caminho fornecido externamente).
  Future<void> exportTo(String destinationPath) async {
    final data = await read();
    File(destinationPath).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(data),
    );
  }

  // Importa de um arquivo externo; merge=false substitui, merge=true mescla por ID.
  Future<void> importFrom(String sourcePath, {bool merge = false}) async {
    final raw = File(sourcePath).readAsStringSync();
    final incoming = jsonDecode(raw) as Map<String, dynamic>;

    if (!merge) {
      await write(incoming);
      return;
    }

    final current = await read();

    final mergedSubjects = _mergeById(
      current['subjects'] as List,
      incoming['subjects'] as List,
    );
    final mergedPairs = _mergeById(
      current['pairs'] as List,
      incoming['pairs'] as List,
    );

    await write({
      'version': _version,
      'subjects': mergedSubjects,
      'pairs': mergedPairs,
    });
  }

  List<Map<String, dynamic>> _mergeById(List current, List incoming) {
    final map = <String, Map<String, dynamic>>{
      for (final e in current) (e as Map<String, dynamic>)['id'] as String: e,
    };
    for (final e in incoming) {
      final entry = e as Map<String, dynamic>;
      map[entry['id'] as String] = entry;
    }
    return map.values.toList();
  }

  String get dataFilePath => _dataFile.path;
}
