import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/app_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class YakitBulApp extends StatelessWidget {
  const YakitBulApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final accent = state.accent.color;

    return MaterialApp(
      title: 'YakıtBul',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(accent, brightness: Brightness.light),
      darkTheme: buildAppTheme(accent, brightness: Brightness.dark),
      themeMode: state.themeMode,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AppShell(),
    );
  }
}
