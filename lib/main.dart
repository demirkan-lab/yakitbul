import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/notification_service.dart';
import 'services/price_alert_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  unawaited(PriceAlertService.initialize());

  final appState = AppState();

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: appState,
      child: const YakitBulApp(),
    ),
  );

  unawaited(
    appState.load().then((_) {
      final vehicle = appState.vehicle;
      if (vehicle != null) {
        unawaited(
          NotificationService.instance.scheduleVehicleReminders(vehicle),
        );
      }
    }),
  );
}
