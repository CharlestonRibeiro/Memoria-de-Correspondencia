import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class LocalStorageService {
  static const _dirName = 'memoria_correspondencia';
  static const _fileName = 'data.json';
  static const _version = 1;

  late final Directory _appDir;
  late final File _dataFile;
  late final Directory _imagesDir;
  final _uuid = const Uuid();

  Future<void> init() async {
    final docDir = await getApplicationDocumentsDirectory();
    _appDir = Directory('${docDir.path}/$_dirName');
    if (!_appDir.existsSync()) _appDir.createSync(recursive: true);
    _dataFile = File('${_appDir.path}/$_fileName');
    _imagesDir = Directory('${_appDir.path}/images');
    if (!_imagesDir.existsSync()) _imagesDir.createSync();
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

  // --- Imagens ---

  String imagePath(String filename) => '${_imagesDir.path}/$filename';

  Future<String> saveImage(String sourcePath) async {
    final ext = sourcePath.contains('.') ? '.${sourcePath.split('.').last.toLowerCase()}' : '';
    final filename = '${_uuid.v4()}$ext';
    await File(sourcePath).copy(imagePath(filename));
    return filename;
  }

  Future<void> deleteImage(String filename) async {
    final file = File(imagePath(filename));
    if (file.existsSync()) file.deleteSync();
  }

  // --- Export / Import ---

  Future<void> exportTo(String destinationPath) async {
    final data = await read();
    File(destinationPath).writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(data),
    );
  }

  Future<void> importFrom(String sourcePath, {bool merge = false}) async {
    final raw = File(sourcePath).readAsStringSync();
    final incoming = jsonDecode(raw) as Map<String, dynamic>;

    if (!merge) {
      await write(incoming);
      return;
    }

    final current = await read();
    await write({
      'version': _version,
      'subjects': _mergeById(current['subjects'] as List, incoming['subjects'] as List),
      'pairs': _mergeById(current['pairs'] as List, incoming['pairs'] as List),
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
