import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/accident_report.dart';

class AccidentService {
  static const _key = 'accident_reports';

  Future<List<AccidentReport>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map(
            (item) => AccidentReport.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(AccidentReport report) async {
    final reports = await load();
    reports.insert(0, report);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(reports.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> delete(AccidentReport report) async {
    final reports = await load();
    reports.removeWhere((item) => item.id == report.id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(reports.map((item) => item.toJson()).toList()),
    );
  }
}
