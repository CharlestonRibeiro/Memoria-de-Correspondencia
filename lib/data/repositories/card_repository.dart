import 'package:flutter/material.dart';
import '../models/card_model.dart';

class CardRepository {
  static const _pairs = [
    (color: Color(0xFF4F8EF7), icon: Icons.circle),
    (color: Color(0xFFE05C5C), icon: Icons.square),
    (color: Color(0xFF4FC98E), icon: Icons.change_history),
    (color: Color(0xFFF7C34F), icon: Icons.star),
    (color: Color(0xFFB44FF7), icon: Icons.hexagon),
    (color: Color(0xFFF7724F), icon: Icons.favorite),
    (color: Color(0xFF4FD6F7), icon: Icons.diamond),
    (color: Color(0xFF8EF74F), icon: Icons.pentagon),
  ];

  int get pairCount => _pairs.length;

  List<CardModel> buildShuffledDeck() {
    final deck = <CardModel>[];
    for (var i = 0; i < _pairs.length; i++) {
      final p = _pairs[i];
      deck.add(CardModel(id: i * 2, pairId: i, color: p.color, icon: p.icon));
      deck.add(CardModel(id: i * 2 + 1, pairId: i, color: p.color, icon: p.icon));
    }
    deck.shuffle();
    return deck;
  }
}
