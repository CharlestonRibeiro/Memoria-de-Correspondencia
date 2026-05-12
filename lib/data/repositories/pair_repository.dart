import 'package:uuid/uuid.dart';
import '../models/pair_model.dart';
import '../services/local_storage_service.dart';

class PairRepository {
  final LocalStorageService _storage;
  final _uuid = const Uuid();

  List<PairModel> _pairs = [];

  PairRepository(this._storage);

  List<PairModel> get pairs => List.unmodifiable(_pairs);

  Future<void> load() async {
    final data = await _storage.read();
    final raw = data['pairs'] as List? ?? [];
    _pairs = raw
        .map((e) => PairModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PairModel> create({
    required String subjectId,
    required String sideA,
    required String sideB,
    String? imageFilenameA,
    String? imageFilenameB,
  }) async {
    final pair = PairModel(
      id: _uuid.v4(),
      subjectId: subjectId,
      sideA: sideA,
      sideB: sideB,
      imageFilenameA: imageFilenameA,
      imageFilenameB: imageFilenameB,
      createdAt: DateTime.now(),
    );
    _pairs.add(pair);
    await _persist();
    return pair;
  }

  Future<PairModel> update(PairModel updated) async {
    final index = _pairs.indexWhere((p) => p.id == updated.id);
    if (index == -1) throw StateError('Pair not found: ${updated.id}');
    _pairs[index] = updated;
    await _persist();
    return updated;
  }

  Future<void> delete(String id) async {
    _pairs.removeWhere((p) => p.id == id);
    await _persist();
  }

  Future<void> deleteBySubject(String subjectId) async {
    _pairs.removeWhere((p) => p.subjectId == subjectId);
    await _persist();
  }

  Future<void> moveToSubject(String fromSubjectId, String toSubjectId) async {
    _pairs = _pairs.map((p) {
      return p.subjectId == fromSubjectId ? p.copyWith(subjectId: toSubjectId) : p;
    }).toList();
    await _persist();
  }

  List<PairModel> bySubject(String subjectId) =>
      _pairs.where((p) => p.subjectId == subjectId).toList();

  int countBySubject(String subjectId) =>
      _pairs.where((p) => p.subjectId == subjectId).length;

  Future<void> _persist() async {
    final data = await _storage.read();
    data['pairs'] = _pairs.map((p) => p.toJson()).toList();
    await _storage.write(data);
  }
}
