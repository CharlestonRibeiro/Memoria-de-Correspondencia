import 'dart:async';
import 'package:flutter/material.dart';
import 'models/card_model.dart';

const _pairs = [
  (color: Color(0xFF4F8EF7), icon: Icons.circle),
  (color: Color(0xFFE05C5C), icon: Icons.square),
  (color: Color(0xFF4FC98E), icon: Icons.change_history),
  (color: Color(0xFFF7C34F), icon: Icons.star),
  (color: Color(0xFFB44FF7), icon: Icons.hexagon),
  (color: Color(0xFFF7724F), icon: Icons.favorite),
  (color: Color(0xFF4FD6F7), icon: Icons.diamond),
  (color: Color(0xFF8EF74F), icon: Icons.pentagon),
];

class GameController extends ChangeNotifier {
  List<CardModel> cards = [];
  int moves = 0;
  int matches = 0;
  bool isChecking = false;
  int? firstFlippedIndex;
  DateTime? _startTime;
  Duration elapsed = Duration.zero;
  Timer? _timer;

  bool get isWon => matches == _pairs.length;

  GameController() {
    _init();
  }

  void _init() {
    final deck = <CardModel>[];
    for (var i = 0; i < _pairs.length; i++) {
      final p = _pairs[i];
      deck.add(CardModel(id: i * 2, pairId: i, color: p.color, icon: p.icon));
      deck.add(CardModel(id: i * 2 + 1, pairId: i, color: p.color, icon: p.icon));
    }
    deck.shuffle();
    cards = deck;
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
