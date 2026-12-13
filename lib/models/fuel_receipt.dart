class FuelReceipt {
  const FuelReceipt({
    required this.id,
    required this.imagePath,
    required this.createdAt,
    this.note = '',
  });

  final String id;
  final String imagePath;
  final DateTime createdAt;
  final String note;

  factory FuelReceipt.fromJson(Map<String, dynamic> json) {
    return FuelReceipt(
      id: json['id'] as String,
      imagePath: json['imagePath'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'note': note,
    };
  }
}
