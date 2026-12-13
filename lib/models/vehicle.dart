class Vehicle {
  const Vehicle({
    required this.plate,
    required this.brand,
    required this.model,
    this.inspectionDate,
    this.insuranceDate,
  });

  final String plate;
  final String brand;
  final String model;
  final DateTime? inspectionDate;
  final DateTime? insuranceDate;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      plate: json['plate'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      inspectionDate: _parseDate(json['inspectionDate']),
      insuranceDate: _parseDate(json['insuranceDate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plate': plate,
      'brand': brand,
      'model': model,
      'inspectionDate': inspectionDate?.toIso8601String(),
      'insuranceDate': insuranceDate?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }
}
