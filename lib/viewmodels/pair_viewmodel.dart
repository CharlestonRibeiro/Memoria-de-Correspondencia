import 'package:flutter/material.dart';
import '../data/models/pair_model.dart';
import '../data/repositories/pair_repository.dart';
import '../data/repositories/subject_repository.dart';
import '../data/services/local_storage_service.dart';

class PairViewModel extends ChangeNotifier {
  final PairRepository _pairRepo;
  final SubjectRepository _subjectRepo;
  final LocalStorageService _storage;

  String? filterSubjectId;

  PairViewModel(this._pairRepo, this._subjectRepo, this._storage);

  List<PairModel> get pairs => filterSubjectId != null
      ? _pairRepo.bySubject(filterSubjectId!)
      : _pairRepo.pairs;

  List<PairModel> bySubject(String subjectId) => _pairRepo.bySubject(subjectId);

  void setFilter(String? subjectId) {
    filterSubjectId = subjectId;
    notifyListeners();
  }

  String getImagePath(String filename) => _storage.imagePath(filename);

  Future<String?> saveImage(String sourcePath) async {
    try {
      return await _storage.saveImage(sourcePath);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteImage(String filename) => _storage.deleteImage(filename);

  Future<void> create({
    required String subjectId,
    required String sideA,
    required String sideB,
    String? imageFilenameA,
    String? imageFilenameB,
  }) async {
    await _pairRepo.create(
      subjectId: subjectId,
      sideA: sideA,
      sideB: sideB,
      imageFilenameA: imageFilenameA,
      imageFilenameB: imageFilenameB,
    );
    notifyListeners();
  }

  Future<void> update(PairModel updated) async {
    await _pairRepo.update(updated);
    notifyListeners();
  }

  Future<void> delete(PairModel pair) async {
    if (pair.imageFilenameA != null) await _storage.deleteImage(pair.imageFilenameA!);
    if (pair.imageFilenameB != null) await _storage.deleteImage(pair.imageFilenameB!);
    await _pairRepo.delete(pair.id);
    notifyListeners();
  }

  List<({String id, String name})> get subjectOptions => _subjectRepo.subjects
      .map((s) => (id: s.id, name: s.name))
      .toList();
}
