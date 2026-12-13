import 'package:flutter/material.dart';

class Brand {
  const Brand({
    required this.id,
    required this.name,
    required this.short,
    required this.colorHex,
    required this.source,
  });

  final String id;
  final String name;
  final String short;
  final String colorHex;
  final String source;

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as String,
      name: json['name'] as String,
      short: json['short'] as String,
      colorHex: json['color'] as String,
      source: json['source'] as String,
    );
  }

  Color get color {
    final hex = colorHex.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  String get domain {
    final uri = Uri.tryParse(source);
    return uri?.host.replaceFirst('www.', '') ?? source;
  }
}

class Fuel {
  const Fuel({
    required this.id,
    required this.name,
    required this.short,
    required this.unit,
  });

  final String id;
  final String name;
  final String short;
  final String unit;

  factory Fuel.fromJson(Map<String, dynamic> json) {
    return Fuel(
      id: json['id'] as String,
      name: json['name'] as String,
      short: json['short'] as String,
      unit: json['unit'] as String,
    );
  }
}

class Region {
  const Region({
    required this.id,
    required this.plate,
    required this.name,
    required this.cityName,
    this.subName,
    this.latitude,
    this.longitude,
  });

  final String id;
  final int plate;
  final String name;
  final String cityName;
  final String? subName;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  factory Region.fromJson(Map<String, dynamic> json) {
    return Region(
      id: json['id'] as String,
      plate: json['plate'] as int,
      name: json['name'] as String,
      cityName: json['cityName'] as String,
      subName: json['subName'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  String get searchKey => '$name ${subName ?? ''} $plate'.toLowerCase();
}

class District {
  const District({
    required this.id,
    required this.regionId,
    required this.plate,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String regionId;
  final int plate;
  final String name;
  final double latitude;
  final double longitude;

  factory District.fromJson(Map<String, dynamic> json) {
    return District(
      id: json['id'] as String,
      regionId: json['regionId'] as String,
      plate: json['plate'] as int,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}

class PriceEntry {
  const PriceEntry({
    required this.brandId,
    required this.fuelId,
    required this.regionId,
    required this.price,
    required this.updatedAt,
    this.districtId,
  });

  final String brandId;
  final String fuelId;
  final String regionId;
  final double price;
  final DateTime updatedAt;
  final String? districtId;

  bool get isDistrictLevel => districtId != null;

  factory PriceEntry.fromJson(Map<String, dynamic> json) {
    return PriceEntry(
      brandId: json['brandId'] as String,
      fuelId: json['fuelId'] as String,
      regionId: json['regionId'] as String,
      price: (json['price'] as num).toDouble(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      districtId: json['districtId'] as String?,
    );
  }
}

class PriceChange {
  const PriceChange({
    required this.brandId,
    required this.fuelId,
    required this.regionId,
    required this.oldPrice,
    required this.newPrice,
    required this.change,
    required this.changePercent,
    required this.changedAt,
    this.districtId,
  });

  final String brandId;
  final String fuelId;
  final String regionId;
  final String? districtId;
  final double oldPrice;
  final double newPrice;
  final double change;
  final double changePercent;
  final DateTime changedAt;

  bool get isIncrease => change > 0;

  factory PriceChange.fromJson(Map<String, dynamic> json) {
    return PriceChange(
      brandId: json['brandId'] as String,
      fuelId: json['fuelId'] as String,
      regionId: json['regionId'] as String,
      districtId: json['districtId'] as String?,
      oldPrice: (json['oldPrice'] as num).toDouble(),
      newPrice: (json['newPrice'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      changePercent: (json['changePercent'] as num?)?.toDouble() ?? 0,
      changedAt: DateTime.parse(json['changedAt'] as String),
    );
  }
}

class SourceStatus {
  const SourceStatus({
    required this.brandId,
    required this.ok,
    required this.count,
    this.error,
    this.stale = false,
    this.sourceDate,
  });

  final String brandId;
  final bool ok;
  final int count;
  final String? error;
  final bool stale;
  final String? sourceDate;

  factory SourceStatus.fromJson(Map<String, dynamic> json) {
    return SourceStatus(
      brandId: json['brandId'] as String,
      ok: json['ok'] as bool,
      count: json['count'] as int? ?? 0,
      error: json['error'] as String?,
      stale: json['stale'] as bool? ?? false,
      sourceDate: json['sourceDate'] as String?,
    );
  }
}

class PriceDataSet {
  const PriceDataSet({
    required this.generatedAt,
    required this.brands,
    required this.fuels,
    required this.regions,
    required this.districts,
    required this.prices,
    required this.sources,
    required this.disclaimer,
    this.attribution = const [],
    this.changes = const [],
  });

  final DateTime generatedAt;
  final List<Brand> brands;
  final List<Fuel> fuels;
  final List<Region> regions;
  final List<District> districts;
  final List<PriceEntry> prices;
  final List<SourceStatus> sources;
  final String disclaimer;
  final List<String> attribution;
  final List<PriceChange> changes;

  factory PriceDataSet.fromJson(Map<String, dynamic> json) {
    return PriceDataSet(
      generatedAt: DateTime.parse(json['generatedAt'] as String),
      brands: (json['brands'] as List)
          .map((item) => Brand.fromJson(item as Map<String, dynamic>))
          .toList(),
      fuels: (json['fuels'] as List)
          .map((item) => Fuel.fromJson(item as Map<String, dynamic>))
          .toList(),
      regions: (json['regions'] as List)
          .map((item) => Region.fromJson(item as Map<String, dynamic>))
          .toList(),
      districts: (json['districts'] as List? ?? const [])
          .map((item) => District.fromJson(item as Map<String, dynamic>))
          .toList(),
      prices: (json['prices'] as List)
          .map((item) => PriceEntry.fromJson(item as Map<String, dynamic>))
          .toList(),
      sources: (json['sources'] as List)
          .map((item) => SourceStatus.fromJson(item as Map<String, dynamic>))
          .toList(),
      attribution: (json['attribution'] as List? ?? const [])
          .map((item) => item as String)
          .toList(),
      changes: (json['changes'] as List? ?? const [])
          .map((item) => PriceChange.fromJson(item as Map<String, dynamic>))
          .toList(),
      disclaimer: json['disclaimer'] as String? ?? 'Fiyatlar bilgilendirme amaçlıdır; istasyon pompa fiyatı farklı olabilir.',
    );
  }

  Brand? brandById(String id) {
    for (final brand in brands) {
      if (brand.id == id) return brand;
    }
    return null;
  }

  Fuel? fuelById(String id) {
    for (final fuel in fuels) {
      if (fuel.id == id) return fuel;
    }
    return null;
  }

  Region? regionById(String? id) {
    if (id == null) return null;
    for (final region in regions) {
      if (region.id == id) return region;
    }
    return null;
  }

  District? districtById(String? id) {
    if (id == null) return null;
    for (final district in districts) {
      if (district.id == id) return district;
    }
    return null;
  }

  List<District> districtsForRegion(String regionId) {
    final result = districts
        .where((district) => district.regionId == regionId)
        .toList();
    result.sort((a, b) => a.name.compareTo(b.name));
    return result;
  }

  /// İlçe bazlı fiyat yayımlayan markalar (ör. Shell).
  ///
  /// Bu markalarda ilçe seçiliyken il fiyatına düşülmez; ilgili yakıt için
  /// ilçe kaydı yoksa marka o yakıtta gösterilmez.
  Set<String> get districtLevelBrands => {
    for (final entry in prices)
      if (entry.districtId != null) entry.brandId,
  };

  PriceEntry? priceFor({
    required String brandId,
    required String fuelId,
    required String regionId,
    String? districtId,
  }) {
    final hasDistrictPricing =
        districtId != null && districtLevelBrands.contains(brandId);
    PriceEntry? provinceEntry;

    for (final entry in prices) {
      if (entry.brandId != brandId ||
          entry.fuelId != fuelId ||
          entry.regionId != regionId) {
        continue;
      }
      if (districtId != null && entry.districtId == districtId) {
        return entry;
      }
      if (entry.districtId == null && !hasDistrictPricing) {
        provinceEntry = entry;
      }
    }
    return provinceEntry;
  }

  List<PriceEntry> pricesForRegionFuel(
    String regionId,
    String fuelId, {
    String? districtId,
  }) {
    final best = <String, PriceEntry>{};
    final districtBrands = districtId == null
        ? const <String>{}
        : districtLevelBrands;

    for (final entry in prices) {
      if (entry.regionId != regionId || entry.fuelId != fuelId) continue;

      if (districtId == null) {
        if (entry.districtId == null) {
          best[entry.brandId] = entry;
        }
        continue;
      }

      if (entry.districtId == districtId) {
        best[entry.brandId] = entry;
      } else if (entry.districtId == null &&
          !districtBrands.contains(entry.brandId) &&
          !best.containsKey(entry.brandId)) {
        best[entry.brandId] = entry;
      }
    }

    final result = best.values.toList();
    result.sort((a, b) => a.price.compareTo(b.price));
    return result;
  }

  List<PriceEntry> brandPricesForRegion(
    String brandId,
    String regionId, {
    String? districtId,
  }) {
    final result = <PriceEntry>[];
    for (final fuel in fuels) {
      final entry = priceFor(
        brandId: brandId,
        fuelId: fuel.id,
        regionId: regionId,
        districtId: districtId,
      );
      if (entry != null) result.add(entry);
    }
    return result;
  }

  double? minPrice(String regionId, String fuelId, {String? districtId}) {
    final entries = pricesForRegionFuel(
      regionId,
      fuelId,
      districtId: districtId,
    );
    if (entries.isEmpty) return null;
    return entries.first.price;
  }

  double? averagePrice(String regionId, String fuelId, {String? districtId}) {
    final entries = pricesForRegionFuel(
      regionId,
      fuelId,
      districtId: districtId,
    );
    if (entries.isEmpty) return null;
    final total = entries.fold<double>(0, (sum, entry) => sum + entry.price);
    return total / entries.length;
  }

  int brandsWithFuel(String regionId, String fuelId, {String? districtId}) {
    return pricesForRegionFuel(regionId, fuelId, districtId: districtId).length;
  }

  List<PriceChange> changesForRegion(String regionId, {String? districtId}) {
    final districtBrands = districtLevelBrands;
    final result = changes.where((change) {
      if (change.regionId != regionId) return false;
      if (districtId == null) return change.districtId == null;
      if (change.districtId == districtId) return true;
      return change.districtId == null &&
          !districtBrands.contains(change.brandId);
    }).toList();

    result.sort((a, b) => b.change.abs().compareTo(a.change.abs()));
    return result;
  }

  List<PriceChange> changesFor(
    String regionId,
    String fuelId, {
    String? districtId,
  }) {
    return changesForRegion(
      regionId,
      districtId: districtId,
    ).where((change) => change.fuelId == fuelId).toList();
  }

  SourceStatus? sourceFor(String brandId) {
    for (final source in sources) {
      if (source.brandId == brandId) return source;
    }
    return null;
  }

  List<SourceStatus> get failedSources =>
      sources.where((source) => !source.ok).toList();
}
