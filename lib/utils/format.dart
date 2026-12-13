import 'package:intl/intl.dart';

String formatPrice(double? value) {
  if (value == null) return '—';
  return value.toStringAsFixed(2).replaceAll('.', ',');
}

String formatTime(DateTime value) {
  return DateFormat('HH:mm').format(value.toLocal());
}

String formatDateTime(DateTime value) {
  return DateFormat('dd.MM.yyyy HH:mm').format(value.toLocal());
}

String formatDifference(double value) {
  if (value.abs() < 0.001) return 'En düşük';
  final sign = value > 0 ? '+' : '-';
  return '$sign${formatPrice(value.abs())} TL';
}

String formatDate(DateTime value) => DateFormat('dd.MM.yyyy').format(value);

String formatDateOrDash(DateTime? value) =>
    value == null ? 'Belirtilmedi' : formatDate(value);

int daysUntil(DateTime value) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(value.year, value.month, value.day);
  return target.difference(today).inDays;
}

