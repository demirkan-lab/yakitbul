class Station {
  const Station({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.brand,
    this.address,
    this.districtId,
    this.regionId,
  });

  final String id;
  final String name;
  final String? brand;
  final String? address;
  final String? districtId;
  final String? regionId;
  final double latitude;
  final double longitude;
  final double distanceKm;

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Akaryakıt istasyonu',
      brand: json['brand'] as String?,
      address: json['address'] as String?,
      districtId: json['districtId'] as String?,
      regionId: json['regionId'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      distanceKm: 0,
    );
  }

  Station copyWithDistance(double distance) {
    return Station(
      id: id,
      name: name,
      brand: brand,
      address: address,
      districtId: districtId,
      regionId: regionId,
      latitude: latitude,
      longitude: longitude,
      distanceKm: distance,
    );
  }
}
