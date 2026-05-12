import 'package:flutter/material.dart';

class CardModel {
  final int id;
  final int pairId;
  final Color color;
  final IconData icon;
  bool isFlipped;
  bool isMatched;

  CardModel({
    required this.id,
    required this.pairId,
    required this.color,
    required this.icon,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
