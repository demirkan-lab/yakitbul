import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/price_data.dart';

class PriceRepository {
  const PriceRepository();

  static const cacheKey = 'cached_prices_json';

  Future<PriceDataSet> load() async {
    if (AppConfig.pricesUrl.trim().isNotEmpty) {
      final remote = await _loadRemote();
      if (remote != null) return remote;
    }

    final cached = await _loadCached();
    PriceDataSet? asset;
    Object? assetError;
    try {
      asset = await _loadAsset();
    } catch (exception) {
      assetError = exception;
      debugPrint('Asset prices error: $exception');
    }

    if (asset == null) {
      if (cached != null) return cached;
      if (assetError != null) throw assetError;
      throw StateError('Fiyat verisi yüklenemedi.');
    }

    if (cached != null && cached.generatedAt.isAfter(asset.generatedAt)) {
      return cached;
    }
    return asset;
  }

  Future<PriceDataSet?> _loadRemote() async {
    try {
      final response = await http
          .get(Uri.parse(AppConfig.pricesUrl.trim()))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode != 200) {
        debugPrint('Remote prices HTTP ${response.statusCode}');
        return null;
      }

      final raw = utf8.decode(response.bodyBytes);
      final parsed = _parse(raw);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cacheKey, raw);
      return parsed;
    } catch (exception) {
      debugPrint('Remote prices error: $exception');
      return null;
    }
  }

  Future<PriceDataSet?> _loadCached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey);
      if (raw == null || raw.isEmpty) return null;
      return _parse(raw);
    } catch (exception) {
      debugPrint('Cached prices error: $exception');
      return null;
    }
  }

  Future<PriceDataSet> _loadAsset() async {
    final raw = await rootBundle.loadString('data/prices.json');
    return _parse(raw);
  }

  PriceDataSet _parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return PriceDataSet.fromJson(json);
  }
}
