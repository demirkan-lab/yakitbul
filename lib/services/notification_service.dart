import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/vehicle.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _inspectionBaseId = 4100;
  static const _insuranceBaseId = 4200;
  static const _priceAlertId = 4300;

  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (!supported || _initialized) return;

    tzdata.initializeTimeZones();
    // Uygulama Türkiye için; yaz saati uygulaması olmadığından sabit bölge yeterli.
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (!supported) return false;
    await initialize();

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return true;
  }

  Future<bool> enableReminders(Vehicle vehicle) async {
    if (!supported) return false;
    try {
      // Eski tarihlerin bildirimleri kalmasın.
      await cancelVehicleReminders();
      final granted = await requestPermission();
      if (!granted) return false;
      await scheduleVehicleReminders(vehicle);
      return true;
    } catch (error) {
      debugPrint('Notification permission/schedule error: $error');
      return false;
    }
  }

  Future<void> scheduleVehicleReminders(Vehicle vehicle) async {
    if (!supported) return;
    try {
      await initialize();
      await cancelVehicleReminders();

      await _schedulePair(
        baseId: _inspectionBaseId,
        date: vehicle.inspectionDate,
        title: 'YakıtBul • Muayene',
        subject: 'Araç muayenesi',
      );
      await _schedulePair(
        baseId: _insuranceBaseId,
        date: vehicle.insuranceDate,
        title: 'YakıtBul • Sigorta',
        subject: 'Trafik sigortası',
      );
    } catch (error) {
      debugPrint('Notification schedule error: $error');
    }
  }

  Future<void> cancelVehicleReminders() async {
    if (!supported) return;
    try {
      await initialize();
      for (var id = _inspectionBaseId; id <= _insuranceBaseId + 2; id++) {
        await _plugin.cancel(id: id);
      }
    } catch (error) {
      debugPrint('Notification cancel error: $error');
    }
  }

  Future<void> showPriceAlert({
    required String title,
    required String body,
    required String bigText,
  }) async {
    if (!supported) return;
    await initialize();
    await _plugin.show(
      id: _priceAlertId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'price_alerts',
          'Fiyat değişimleri',
          channelDescription:
              'Seçili il/ilçedeki akaryakıt zam ve indirim bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_stat_fuel',
          styleInformation: BigTextStyleInformation(bigText),
          autoCancel: true,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> cancelPriceAlert() async {
    if (!supported) return;
    try {
      await initialize();
      await _plugin.cancel(id: _priceAlertId);
    } catch (error) {
      debugPrint('Price alert cancel error: $error');
    }
  }

  Future<void> _schedulePair({
    required int baseId,
    required DateTime? date,
    required String title,
    required String subject,
  }) async {
    if (date == null) return;

    final now = tz.TZDateTime.now(tz.local);
    const offsets = [30, 7, 0];

    for (var i = 0; i < offsets.length; i++) {
      final offset = offsets[i];
      final target = tz.TZDateTime(
        tz.local,
        date.year,
        date.month,
        date.day,
        9,
      ).subtract(Duration(days: offset));

      if (!target.isAfter(now)) continue;

      final body = offset == 0
          ? 'Bugün $subject günü.'
          : '$subject için $offset gün kaldı.';

      try {
        await _plugin.zonedSchedule(
          id: baseId + i,
          title: title,
          body: body,
          scheduledDate: target,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'vehicle_reminders',
              'Araç hatırlatıcıları',
              channelDescription: 'Muayene ve sigorta tarihi hatırlatıcıları',
              importance: Importance.high,
              priority: Priority.high,
              icon: 'ic_stat_fuel',
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (error) {
        debugPrint('Notification schedule error ($baseId + $i): $error');
      }
    }
  }
}
