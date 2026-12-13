import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/price_repository.dart';
import '../models/price_data.dart';
import '../models/vehicle.dart';
import '../services/price_alert_service.dart';
import '../theme/app_theme.dart';

enum PriceSort { cheapest, all }

class BrandPriceRow {
  const BrandPriceRow({
    required this.brand,
    required this.entry,
    required this.otherFuels,
    required this.isCheapest,
    required this.difference,
  });

  final Brand brand;
  final PriceEntry entry;
  final List<PriceEntry> otherFuels;
  final bool isCheapest;
  final double? difference;

  bool get isDistrictPrice => entry.isDistrictLevel;
}

class AppState extends ChangeNotifier {
  AppState({PriceRepository? repository})
    : _repository = repository ?? const PriceRepository();

  final PriceRepository _repository;

  PriceDataSet? data;
  bool isLoading = true;
  String? error;
  bool _lastLoadFailed = false;

  Region? selectedRegion;
  District? selectedDistrict;
  String selectedFuelId = 'benzin95';
  PriceSort sort = PriceSort.cheapest;
  String query = '';
  Set<String> favorites = <String>{};
  Set<String> favoriteStations = <String>{};
  Vehicle? vehicle;
  ThemeMode themeMode = ThemeMode.system;
  String accentId = 'teal';
  bool priceAlertsEnabled = false;

  AccentOption get accent => accentById(accentId);

  SharedPreferences? _prefs;

  Fuel? get selectedFuel => data?.fuelById(selectedFuelId);

  List<Fuel> get fuels => data?.fuels ?? const [];

  List<Region> get regions {
    final list = [...?data?.regions];
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<District> get districts {
    final current = data;
    final region = selectedRegion;
    if (current == null || region == null) return const [];
    return current.districtsForRegion(region.id);
  }

  String get locationName =>
      selectedDistrict?.name ?? selectedRegion?.name ?? 'Konum seç';

  List<BrandPriceRow> get visibleRows {
    final current = data;
    final region = selectedRegion;
    if (current == null || region == null) return const [];

    final entries = current.pricesForRegionFuel(
      region.id,
      selectedFuelId,
      districtId: selectedDistrict?.id,
    );
    if (entries.isEmpty) return const [];

    final cheapest = entries.first.price;
    final normalizedQuery = query.trim().toLowerCase();

    final rows = entries
        .map((entry) {
          final brand = current.brandById(entry.brandId);
          if (brand == null) return null;

          final other = current
              .brandPricesForRegion(
                brand.id,
                region.id,
                districtId: selectedDistrict?.id,
              )
              .where((item) => item.fuelId != selectedFuelId)
              .toList();

          final difference = entry.price - cheapest;
          return BrandPriceRow(
            brand: brand,
            entry: entry,
            otherFuels: other,
            isCheapest: difference.abs() < 0.001,
            difference: difference,
          );
        })
        .whereType<BrandPriceRow>()
        .where((row) {
          if (normalizedQuery.isEmpty) return true;
          return row.brand.name.toLowerCase().contains(normalizedQuery);
        })
        .toList();

    if (sort == PriceSort.cheapest) {
      rows.sort((a, b) => a.entry.price.compareTo(b.entry.price));
    } else {
      rows.sort((a, b) => a.brand.name.compareTo(b.brand.name));
    }

    return rows;
  }

  List<BrandPriceRow> get favoriteRows {
    final current = data;
    final region = selectedRegion;
    if (current == null || region == null || favorites.isEmpty) {
      return const [];
    }

    return favorites
        .map((brandId) {
          final brand = current.brandById(brandId);
          final entry = current.priceFor(
            brandId: brandId,
            fuelId: selectedFuelId,
            regionId: region.id,
            districtId: selectedDistrict?.id,
          );
          if (brand == null || entry == null) return null;
          return BrandPriceRow(
            brand: brand,
            entry: entry,
            otherFuels: current
                .brandPricesForRegion(
                  brandId,
                  region.id,
                  districtId: selectedDistrict?.id,
                )
                .where((item) => item.fuelId != selectedFuelId)
                .toList(),
            isCheapest: false,
            difference: null,
          );
        })
        .whereType<BrandPriceRow>()
        .toList();
  }

  double? get averageSelectedFuel {
    final current = data;
    final region = selectedRegion;
    if (current == null || region == null) return null;
    return current.averagePrice(
      region.id,
      selectedFuelId,
      districtId: selectedDistrict?.id,
    );
  }

  double? get minSelectedFuel {
    final current = data;
    final region = selectedRegion;
    if (current == null || region == null) return null;
    return current.minPrice(
      region.id,
      selectedFuelId,
      districtId: selectedDistrict?.id,
    );
  }

  bool isFavorite(String brandId) => favorites.contains(brandId);

  Future<void> load() async {
    isLoading = data == null;
    error = null;
    _lastLoadFailed = false;
    notifyListeners();

    try {
      _prefs = await SharedPreferences.getInstance();
      // Arka plan görevi fiyat önbelleğini güncellemiş olabilir.
      await _prefs?.reload();
      final loaded = await _repository.load();
      data = loaded;

      favorites = (_prefs?.getStringList('favorite_brands') ?? <String>[])
          .toSet();
      favorites.removeWhere((id) => loaded.brandById(id) == null);
      favoriteStations =
          (_prefs?.getStringList('favorite_stations') ?? <String>[]).toSet();

      final savedRegionId = _prefs?.getString('selected_region');
      selectedRegion =
          loaded.regionById(savedRegionId) ??
          loaded.regionById('tr-34-avrupa') ??
          (loaded.regions.isNotEmpty ? loaded.regions.first : null);

      final savedDistrictId = _prefs?.getString('selected_district');
      final savedDistrict = loaded.districtById(savedDistrictId);
      if (savedDistrict != null) {
        final districtRegion = loaded.regionById(savedDistrict.regionId);
        if (districtRegion != null) {
          selectedRegion = districtRegion;
          selectedDistrict = savedDistrict;
        }
      }

      final resolvedRegion = selectedRegion;
      if (resolvedRegion != null && savedRegionId != resolvedRegion.id) {
        // Arka plan fiyat kontrolü için varsayılan bölgeyi de kaydet.
        await _prefs?.setString('selected_region', resolvedRegion.id);
      }

      final savedFuel = _prefs?.getString('selected_fuel');
      selectedFuelId =
          loaded.fuelById(savedFuel ?? '')?.id ?? loaded.fuels.first.id;

      final rawVehicle = _prefs?.getString('vehicle');
      if (rawVehicle != null && rawVehicle.isNotEmpty) {
        try {
          vehicle = Vehicle.fromJson(
            jsonDecode(rawVehicle) as Map<String, dynamic>,
          );
        } catch (exception) {
          debugPrint('Vehicle read error: $exception');
        }
      }

      final savedTheme = _prefs?.getString('theme_mode');
      themeMode = switch (savedTheme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      accentId = accentById(_prefs?.getString('accent_id')).id;
      priceAlertsEnabled = _prefs?.getBool('price_alerts_enabled') ?? false;
      if (priceAlertsEnabled) {
        unawaited(
          PriceAlertService.afterAppLoad(loaded.generatedAt, enabled: true),
        );
      }
    } catch (exception) {
      _lastLoadFailed = true;
      if (data == null) {
        error = 'Fiyat verisi yüklenemedi. Lütfen tekrar deneyin.';
      }
      debugPrint('Price data error: $exception');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectRegion(Region region, {District? district}) {
    final resolvedDistrict = district != null && district.regionId == region.id
        ? district
        : null;
    if (selectedRegion?.id == region.id &&
        selectedDistrict?.id == resolvedDistrict?.id) {
      return;
    }

    selectedRegion = region;
    selectedDistrict = resolvedDistrict;
    notifyListeners();
    unawaited(_prefs?.setString('selected_region', region.id));
    if (resolvedDistrict == null) {
      unawaited(_prefs?.remove('selected_district'));
    } else {
      unawaited(_prefs?.setString('selected_district', resolvedDistrict.id));
    }
  }

  void selectDistrict(District? district) {
    if (district == null) {
      if (selectedDistrict == null) return;
      selectedDistrict = null;
      notifyListeners();
      unawaited(_prefs?.remove('selected_district'));
      return;
    }

    final current = data;
    final region = current?.regionById(district.regionId);
    if (region == null || selectedDistrict?.id == district.id) return;

    selectedRegion = region;
    selectedDistrict = district;
    notifyListeners();
    unawaited(_prefs?.setString('selected_region', region.id));
    unawaited(_prefs?.setString('selected_district', district.id));
  }

  void selectFuel(String fuelId) {
    if (selectedFuelId == fuelId) return;
    selectedFuelId = fuelId;
    notifyListeners();
    unawaited(_prefs?.setString('selected_fuel', fuelId));
  }

  void setSort(PriceSort value) {
    if (sort == value) return;
    sort = value;
    notifyListeners();
  }

  void setThemeMode(ThemeMode value) {
    if (themeMode == value) return;
    themeMode = value;
    notifyListeners();
    unawaited(_prefs?.setString('theme_mode', value.name));
  }

  void setAccent(String value) {
    final accent = accentById(value);
    if (accentId == accent.id) return;
    accentId = accent.id;
    notifyListeners();
    unawaited(_prefs?.setString('accent_id', accent.id));
  }

  Future<PriceAlertStatus> enablePriceAlerts() async {
    final status = await PriceAlertService.enable(seenAt: data?.generatedAt);
    if (status == PriceAlertStatus.enabled && !priceAlertsEnabled) {
      priceAlertsEnabled = true;
      notifyListeners();
    }
    return status;
  }

  Future<PriceAlertStatus> disablePriceAlerts() async {
    final status = await PriceAlertService.disable();
    if (status == PriceAlertStatus.disabled && priceAlertsEnabled) {
      priceAlertsEnabled = false;
      notifyListeners();
    }
    return status;
  }

  void setQuery(String value) {
    if (query == value) return;
    query = value;
    notifyListeners();
  }

  void toggleFavorite(String brandId) {
    if (favorites.contains(brandId)) {
      favorites.remove(brandId);
    } else {
      favorites.add(brandId);
    }
    notifyListeners();
    unawaited(_prefs?.setStringList('favorite_brands', favorites.toList()));
  }

  bool isStationFavorite(String stationId) =>
      favoriteStations.contains(stationId);

  void toggleFavoriteStation(String stationId) {
    if (favoriteStations.contains(stationId)) {
      favoriteStations.remove(stationId);
    } else {
      favoriteStations.add(stationId);
    }
    notifyListeners();
    unawaited(
      _prefs?.setStringList('favorite_stations', favoriteStations.toList()),
    );
  }

  Future<void> saveVehicle(Vehicle value) async {
    vehicle = value;
    notifyListeners();
    await _prefs?.setString('vehicle', jsonEncode(value.toJson()));
  }

  Future<void> deleteVehicle() async {
    vehicle = null;
    notifyListeners();
    await _prefs?.remove('vehicle');
  }

  Future<bool> refresh() async {
    await load();
    return !_lastLoadFailed;
  }
}
