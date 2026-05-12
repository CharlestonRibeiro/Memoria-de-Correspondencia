import 'package:flutter/material.dart';

class SubjectModel {
  final String id;
  final String name;
  final int colorValue;
  final int? iconCodePoint;
  final DateTime createdAt;

  SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    this.iconCodePoint,
    required this.createdAt,
  });

  Color get color => Color(colorValue);

  IconData? get icon =>
      iconCodePoint != null ? IconData(iconCodePoint!, fontFamily: 'MaterialIcons') : null;

  SubjectModel copyWith({
    String? name,
    int? colorValue,
    int? iconCodePoint,
    bool clearIcon = false,
  }) {
    return SubjectModel(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: clearIcon ? null : (iconCodePoint ?? this.iconCodePoint),
      createdAt: createdAt,
    );
  }

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      iconCodePoint: json['iconCodePoint'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': colorValue,
        'iconCodePoint': iconCodePoint,
        'createdAt': createdAt.toIso8601String(),
      };
}
