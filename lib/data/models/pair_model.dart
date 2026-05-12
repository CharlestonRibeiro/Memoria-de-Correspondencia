class PairModel {
  final String id;
  final String subjectId;
  final String sideA;
  final String sideB;
  final String? imageFilenameA;
  final String? imageFilenameB;
  final DateTime createdAt;

  PairModel({
    required this.id,
    required this.subjectId,
    required this.sideA,
    required this.sideB,
    this.imageFilenameA,
    this.imageFilenameB,
    required this.createdAt,
  });

  PairModel copyWith({
    String? subjectId,
    String? sideA,
    String? sideB,
    String? imageFilenameA,
    String? imageFilenameB,
    bool clearImageA = false,
    bool clearImageB = false,
  }) {
    return PairModel(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      sideA: sideA ?? this.sideA,
      sideB: sideB ?? this.sideB,
      imageFilenameA: clearImageA ? null : (imageFilenameA ?? this.imageFilenameA),
      imageFilenameB: clearImageB ? null : (imageFilenameB ?? this.imageFilenameB),
      createdAt: createdAt,
    );
  }

  factory PairModel.fromJson(Map<String, dynamic> json) {
    return PairModel(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      sideA: json['sideA'] as String,
      sideB: json['sideB'] as String,
      imageFilenameA: json['imageFilenameA'] as String?,
      imageFilenameB: json['imageFilenameB'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'sideA': sideA,
        'sideB': sideB,
        'imageFilenameA': imageFilenameA,
        'imageFilenameB': imageFilenameB,
        'createdAt': createdAt.toIso8601String(),
      };
}
