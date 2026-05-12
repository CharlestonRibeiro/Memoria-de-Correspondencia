import 'package:flutter/material.dart';
import '../data/models/subject_model.dart';
import '../data/repositories/pair_repository.dart';
import '../data/repositories/subject_repository.dart';

enum SubjectSort { name, date }

class SubjectViewModel extends ChangeNotifier {
  final SubjectRepository _subjectRepo;
  final PairRepository _pairRepo;

  SubjectSort _sort = SubjectSort.name;
  SubjectSort get sort => _sort;

  SubjectViewModel(this._subjectRepo, this._pairRepo);

  List<SubjectModel> get subjects =>
      _subjectRepo.sorted(byName: _sort == SubjectSort.name);

  int pairCount(String subjectId) => _pairRepo.countBySubject(subjectId);

  void setSort(SubjectSort sort) {
    _sort = sort;
    notifyListeners();
  }

  Future<void> create({
    required String name,
    required int colorValue,
    int? iconCodePoint,
  }) async {
    await _subjectRepo.create(
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
    );
    notifyListeners();
  }

  Future<void> update(SubjectModel updated) async {
    await _subjectRepo.update(updated);
    notifyListeners();
  }

  Future<void> delete(String id, {String? movePairsToSubjectId}) async {
    if (movePairsToSubjectId != null) {
      await _pairRepo.moveToSubject(id, movePairsToSubjectId);
    } else {
      await _pairRepo.deleteBySubject(id);
    }
    await _subjectRepo.delete(id);
    notifyListeners();
  }
}
