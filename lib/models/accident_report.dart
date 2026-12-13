class AccidentReport {
  const AccidentReport({
    required this.id,
    required this.createdAt,
    required this.location,
    required this.description,
    this.otherPartyName = '',
    this.otherPartyPlate = '',
    this.otherPartyInsurance = '',
  });

  final String id;
  final DateTime createdAt;
  final String location;
  final String description;
  final String otherPartyName;
  final String otherPartyPlate;
  final String otherPartyInsurance;

  factory AccidentReport.fromJson(Map<String, dynamic> json) {
    return AccidentReport(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      location: json['location'] as String? ?? '',
      description: json['description'] as String? ?? '',
      otherPartyName: json['otherPartyName'] as String? ?? '',
      otherPartyPlate: json['otherPartyPlate'] as String? ?? '',
      otherPartyInsurance: json['otherPartyInsurance'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'location': location,
      'description': description,
      'otherPartyName': otherPartyName,
      'otherPartyPlate': otherPartyPlate,
      'otherPartyInsurance': otherPartyInsurance,
    };
  }
}
