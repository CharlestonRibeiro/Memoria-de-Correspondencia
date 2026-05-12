import 'package:flutter/material.dart';

class CardModel {
  final int id;
  final int pairId;
  final String content;
  final String? imageFilename;
  final Color subjectColor;
  bool isFlipped;
  bool isMatched;

  CardModel({
    required this.id,
    required this.pairId,
    required this.content,
    this.imageFilename,
    required this.subjectColor,
    this.isFlipped = false,
    this.isMatched = false,
  });
}
