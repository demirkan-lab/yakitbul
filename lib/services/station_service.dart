import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../models/station.dart';

class StationService {
  List<Station>? _all;

  Future<Position?> currentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<Station>> stationsForArea({
    required double originLat,
    required double originLon,
    String? districtId,
    String? regionId,
    double radiusKm = 0,
  }) async {
    final all = _all ??= await _loadAll();

    final filtered = all.where((station) {
      if (districtId != null) return station.districtId == districtId;
      if (regionId != null) return station.regionId == regionId;
      return true;
    });

    final result = <Station>[];
    for (final station in filtered) {
      final distance = _distanceKm(
        originLat,
        originLon,
        station.latitude,
        station.longitude,
      );
      if (radiusKm > 0 && distance > radiusKm) continue;
      result.add(station.copyWithDistance(distance));
    }

    result.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return result;
  }

  Future<List<Station>> _loadAll() async {
    final raw = await rootBundle.loadString('data/stations.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['stations'] as List)
        .map((item) => Station.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void close() {}

  static double _distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  static double _rad(double degrees) => degrees * math.pi / 180;
}
