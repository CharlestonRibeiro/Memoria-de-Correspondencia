import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/card_model.dart';
import '../data/repositories/card_repository.dart';

class GameViewModel extends ChangeNotifier {
  final CardRepository _repository;

  List<CardModel> cards = [];
  int moves = 0;
  int matches = 0;
  bool isChecking = false;
  int? firstFlippedIndex;
  DateTime? _startTime;
  Duration elapsed = Duration.zero;
  Timer? _timer;

  bool get isWon => matches == _repository.pairCount;

  GameViewModel(this._repository) {
    _init();
  }

  void _init() {
    cards = _repository.buildShuffledDeck();
    moves = 0;
    matches = 0;
    isChecking = false;
    firstFlippedIndex = null;
    elapsed = Duration.zero;
    _startTime = null;
    _timer?.cancel();
    notifyListeners();
  }

  void restart() => _init();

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
