class PairModel {
  final String id;
  final String subjectId;
  final String sideA;
  final String sideB;
  final DateTime createdAt;

  PairModel({
    required this.id,
    required this.subjectId,
    required this.sideA,
    required this.sideB,
    required this.createdAt,
  });

  PairModel copyWith({String? subjectId, String? sideA, String? sideB}) {
    return PairModel(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      sideA: sideA ?? this.sideA,
      sideB: sideB ?? this.sideB,
      createdAt: createdAt,
    );
  }

  factory PairModel.fromJson(Map<String, dynamic> json) {
    return PairModel(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      sideA: json['sideA'] as String,
      sideB: json['sideB'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'sideA': sideA,
        'sideB': sideB,
        'createdAt': createdAt.toIso8601String(),
      };
}
