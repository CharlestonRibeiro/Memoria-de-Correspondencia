import 'package:uuid/uuid.dart';
import '../models/subject_model.dart';
import '../services/local_storage_service.dart';

class SubjectRepository {
  final LocalStorageService _storage;
  final _uuid = const Uuid();

  List<SubjectModel> _subjects = [];

  SubjectRepository(this._storage);

  List<SubjectModel> get subjects => List.unmodifiable(_subjects);

  Future<void> load() async {
    final data = await _storage.read();
    final raw = data['subjects'] as List? ?? [];
    _subjects = raw
        .map((e) => SubjectModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<SubjectModel> create({
    required String name,
    required int colorValue,
    int? iconCodePoint,
  }) async {
    final subject = SubjectModel(
      id: _uuid.v4(),
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      createdAt: DateTime.now(),
    );
    _subjects.add(subject);
    await _persist();
    return subject;
  }

  Future<SubjectModel> update(SubjectModel updated) async {
    final index = _subjects.indexWhere((s) => s.id == updated.id);
    if (index == -1) throw StateError('Subject not found: ${updated.id}');
    _subjects[index] = updated;
    await _persist();
    return updated;
  }

  Future<void> delete(String id) async {
    _subjects.removeWhere((s) => s.id == id);
    await _persist();
  }

  SubjectModel? findById(String id) {
    try {
      return _subjects.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  List<SubjectModel> sorted({bool byName = true}) {
    final copy = [..._subjects];
    if (byName) {
      copy.sort((a, b) => a.name.compareTo(b.name));
    } else {
      copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return copy;
  }

  Future<void> _persist() async {
    final data = await _storage.read();
    data['subjects'] = _subjects.map((s) => s.toJson()).toList();
    await _storage.write(data);
  }
}
