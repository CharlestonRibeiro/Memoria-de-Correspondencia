import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/card_model.dart';
import '../data/repositories/pair_repository.dart';
import '../data/repositories/subject_repository.dart';

class GameViewModel extends ChangeNotifier {
  final PairRepository _pairRepo;
  final SubjectRepository _subjectRepo;

  List<CardModel> cards = [];
  int moves = 0;
  int matches = 0;
  bool isChecking = false;
  int? firstFlippedIndex;
  DateTime? _startTime;
  Duration elapsed = Duration.zero;
  Timer? _timer;
  String? selectedSubjectId;

  bool get isWon => cards.isNotEmpty && matches == cards.length ~/ 2;
  bool get hasNoPairs => cards.isEmpty;

  GameViewModel(this._pairRepo, this._subjectRepo) {
    _init();
  }

  void startWithSubject(String? subjectId) {
    selectedSubjectId = subjectId;
    _init();
  }

  void restart() => _init();

  void _init() {
    _timer?.cancel();

    final pairs = selectedSubjectId != null
        ? _pairRepo.bySubject(selectedSubjectId!)
        : _pairRepo.pairs;

    final colorMap = {
      for (final s in _subjectRepo.subjects) s.id: s.color,
    };

    final deck = <CardModel>[];
    for (var i = 0; i < pairs.length; i++) {
      final p = pairs[i];
      final color = colorMap[p.subjectId] ?? const Color(0xFF4F8EF7);
      deck.add(CardModel(
        id: i * 2,
        pairId: i,
        content: p.sideA,
        imageFilename: p.imageFilenameA,
        subjectColor: color,
      ));
      deck.add(CardModel(
        id: i * 2 + 1,
        pairId: i,
        content: p.sideB,
        imageFilename: p.imageFilenameB,
        subjectColor: color,
      ));
    }
    deck.shuffle();

    cards = deck;
    moves = 0;
    matches = 0;
    isChecking = false;
    firstFlippedIndex = null;
    elapsed = Duration.zero;
    _startTime = null;
    notifyListeners();
  }

  void flip(int index) {
    if (isChecking) return;
    final card = cards[index];
    if (card.isFlipped || card.isMatched) return;

    if (_startTime == null) {
      _startTime = DateTime.now();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        elapsed = DateTime.now().difference(_startTime!);
        notifyListeners();
      });
    }

    card.isFlipped = true;
    notifyListeners();

    if (firstFlippedIndex == null) {
      firstFlippedIndex = index;
    } else {
      moves++;
      isChecking = true;
      final first = cards[firstFlippedIndex!];
      if (first.pairId == card.pairId) {
        first.isMatched = true;
        card.isMatched = true;
        matches++;
        firstFlippedIndex = null;
        isChecking = false;
        if (isWon) _timer?.cancel();
        notifyListeners();
      } else {
        Future.delayed(const Duration(milliseconds: 900), () {
          first.isFlipped = false;
          card.isFlipped = false;
          firstFlippedIndex = null;
          isChecking = false;
          notifyListeners();
        });
      }
    }
  }

  String get elapsedFormatted {
    final m = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
