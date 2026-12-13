import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../config/app_config.dart';
import '../data/price_repository.dart';
import '../models/price_data.dart';
import '../utils/format.dart';
import 'notification_service.dart';

enum PriceAlertStatus {
  enabled,
  disabled,
  unsupported,
  remoteMissing,
  permissionDenied,
  failed,
}

class PriceAlertService {
  PriceAlertService._();

  static const uniqueName = 'yakitbul-price-alert-check';
  static const _taskName = 'fiyat-alarmi-kontrol';
  static const _tag = 'yakitbul-price-alerts';
  static const _enabledKey = 'price_alerts_enabled';
  static const _lastSeenKey = 'price_alerts_last_seen';

  static Future<void>? _initialization;

  /// Play Store hedefi Android olduğu için arka plan görevi yalnızca Android'de
  /// çalıştırılır. iOS kurulumu ayrıca BGTaskScheduler gerektirir.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Uri? get remoteUri {
    final raw = AppConfig.pricesUrl.trim();
    if (raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.host.isEmpty) return null;
    if (uri.scheme != 'https' && uri.scheme != 'http') return null;
    return uri;
  }

  static bool get hasRemoteSource => remoteUri != null;

  static Future<void> initialize() async {
    if (!supported) return;
    try {
      await (_initialization ??= Workmanager().initialize(
        priceAlertCallbackDispatcher,
      ));
    } catch (error) {
      _initialization = null;
      debugPrint('Price alert initialize error: $error');
    }
  }

  static Future<PriceAlertStatus> enable({DateTime? seenAt}) async {
    if (!supported) return PriceAlertStatus.unsupported;
    if (!hasRemoteSource) return PriceAlertStatus.remoteMissing;

    try {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return PriceAlertStatus.permissionDenied;

      await initialize();
      final prefs = await SharedPreferences.getInstance();
      if (seenAt != null) {
        await _advanceSeen(prefs, seenAt);
      }
      await _register(update: true);
      await prefs.setBool(_enabledKey, true);
      return PriceAlertStatus.enabled;
    } catch (error) {
      debugPrint('Price alert enable error: $error');
      return PriceAlertStatus.failed;
    }
  }

  static Future<PriceAlertStatus> disable() async {
    if (!supported) return PriceAlertStatus.unsupported;

    try {
      await initialize();
      await Workmanager().cancelByUniqueName(uniqueName);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey, false);
      await NotificationService.instance.cancelPriceAlert();
      return PriceAlertStatus.disabled;
    } catch (error) {
      debugPrint('Price alert disable error: $error');
      return PriceAlertStatus.failed;
    }
  }

  /// Uygulama açıldığında fiyatlar zaten görüldüğü için aynı veri için
  /// sonradan bildirim gönderilmesini engeller ve görevin kayıtlı olduğundan
  /// emin olur.
  static Future<void> afterAppLoad(
    DateTime generatedAt, {
    required bool enabled,
  }) async {
    if (!supported || !enabled) return;

    try {
      await initialize();
      final prefs = await SharedPreferences.getInstance();
      await _advanceSeen(prefs, generatedAt);

      if (!(prefs.getBool(_enabledKey) ?? false)) return;
      final scheduled = await Workmanager().isScheduledByUniqueName(uniqueName);
      if (!scheduled) {
        await _register(update: false);
      }
    } catch (error) {
      debugPrint('Price alert startup sync error: $error');
    }
  }

  /// WorkManager tarafından arka planda çağrılır.
  static Future<bool> runCheck() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_enabledKey) ?? false)) return true;

    final uri = remoteUri;
    if (uri == null) return true;

    try {
      final response = await http
          .get(
            uri,
            headers: const {
              'accept': 'application/json',
              'user-agent': 'YakitBul/1.0.4',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        debugPrint('Price alert HTTP ${response.statusCode}');
        return false;
      }

      final raw = utf8.decode(response.bodyBytes);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return true;
      final data = PriceDataSet.fromJson(decoded);

      final markerRaw = prefs.getString(_lastSeenKey);
      final marker = DateTime.tryParse(markerRaw ?? '');
      if (marker != null && !data.generatedAt.isAfter(marker)) {
        return true;
      }

      // Uygulama bir sonraki açılışında güncel fiyatları görsün.
      try {
        await prefs.setString(PriceRepository.cacheKey, raw);
      } catch (error) {
        debugPrint('Price alert cache error: $error');
      }

      if (marker == null) {
        await _advanceSeen(prefs, data.generatedAt);
        return true;
      }

      final regionId = prefs.getString('selected_region');
      if (regionId == null) {
        await _advanceSeen(prefs, data.generatedAt);
        return true;
      }

      final districtId = prefs.getString('selected_district');
      final changes = data.changesForRegion(regionId, districtId: districtId);

      if (changes.isNotEmpty) {
        final message = _buildMessage(data, changes, regionId, districtId);
        try {
          await NotificationService.instance.showPriceAlert(
            title: message.title,
            body: message.body,
            bigText: message.bigText,
          );
        } catch (error) {
          // İzin sonradan kaldırılmış olabilir; görevi sonsuza kadar
          // yeniden denemek yerine bu veriyi görülmüş say.
          debugPrint('Price alert notification error: $error');
        }
      }

      await _advanceSeen(prefs, data.generatedAt);
      return true;
    } catch (error) {
      debugPrint('Price alert check error: $error');
      return false;
    }
  }

  static Future<void> _register({required bool update}) async {
    await Workmanager().registerPeriodicTask(
      uniqueName,
      _taskName,
      frequency: const Duration(hours: 3),
      initialDelay: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: update
          ? ExistingPeriodicWorkPolicy.update
          : ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.linear,
      backoffPolicyDelay: const Duration(minutes: 30),
      tag: _tag,
    );
  }

  static Future<void> _advanceSeen(
    SharedPreferences prefs,
    DateTime generatedAt,
  ) async {
    final previous = DateTime.tryParse(prefs.getString(_lastSeenKey) ?? '');
    if (previous != null && !generatedAt.isAfter(previous)) return;
    await prefs.setString(_lastSeenKey, generatedAt.toUtc().toIso8601String());
  }

  static _AlertMessage _buildMessage(
    PriceDataSet data,
    List<PriceChange> changes,
    String regionId,
    String? districtId,
  ) {
    final district = data.districtById(districtId);
    final region = data.regionById(regionId);
    final place = district == null
        ? (region?.name ?? 'Seçili bölge')
        : '${district.name}, ${region?.name ?? ''}'.replaceFirst(
            RegExp(r', $'),
            '',
          );

    final lines = <String>[];
    for (final change in changes.take(5)) {
      final brand = data.brandById(change.brandId)?.name ?? change.brandId;
      final fuel = data.fuelById(change.fuelId)?.short ?? change.fuelId;
      final sign = change.isIncrease ? '+' : '-';
      lines.add(
        '$brand $fuel: ${formatPrice(change.oldPrice)} → '
        '${formatPrice(change.newPrice)} TL '
        '($sign${formatPrice(change.change.abs())})',
      );
    }
    if (changes.length > 5) {
      lines.add('+${changes.length - 5} değişim daha');
    }

    final first = lines.first;
    final body = changes.length == 1
        ? first
        : '$first • ${changes.length - 1} değişim daha';
    final bigText = [
      ...lines,
      '',
      'Fiyatlar bilgilendirme amaçlıdır; istasyon pompa fiyatı farklı olabilir.',
    ].join('\n');

    return _AlertMessage(
      title: 'YakıtBul • $place',
      body: body,
      bigText: bigText,
    );
  }
}

class _AlertMessage {
  const _AlertMessage({
    required this.title,
    required this.body,
    required this.bigText,
  });

  final String title;
  final String body;
  final String bigText;
}

@pragma('vm:entry-point')
void priceAlertCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != PriceAlertService._taskName) return true;
    return PriceAlertService.runCheck();
  });
}
