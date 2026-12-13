import 'package:flutter/material.dart';

const Color kNavy = Color(0xFF0B2A4A);
const Color kTeal = Color(0xFF0E7490);
const Color kTealDark = Color(0xFF0B5E73);
const Color kBackground = Color(0xFFF3F6F8);
const Color kAmber = Color(0xFFF59E0B);
const Color kGreen = Color(0xFF15803D);
const Color kGreenLight = Color(0xFFDCFCE7);
const Color kInk = Color(0xFF102A43);
const Color kMuted = Color(0xFF627D98);

class AccentOption {
  const AccentOption({
    required this.id,
    required this.name,
    required this.color,
    required this.darkColor,
  });

  final String id;
  final String name;
  final Color color;
  final Color darkColor;
}

const accentOptions = [
  AccentOption(
    id: 'teal',
    name: 'Turkuaz',
    color: Color(0xFF0E7490),
    darkColor: Color(0xFF0B5E73),
  ),
  AccentOption(
    id: 'blue',
    name: 'Mavi',
    color: Color(0xFF2563EB),
    darkColor: Color(0xFF1E40AF),
  ),
  AccentOption(
    id: 'green',
    name: 'Yeşil',
    color: Color(0xFF15803D),
    darkColor: Color(0xFF166534),
  ),
  AccentOption(
    id: 'orange',
    name: 'Turuncu',
    color: Color(0xFFEA580C),
    darkColor: Color(0xFF9A3412),
  ),
  AccentOption(
    id: 'purple',
    name: 'Mor',
    color: Color(0xFF7C3AED),
    darkColor: Color(0xFF5B21B6),
  ),
];

AccentOption accentById(String? id) {
  for (final accent in accentOptions) {
    if (accent.id == id) return accent;
  }
  return accentOptions.first;
}

ThemeData buildAppTheme(
  Color accent, {
  Brightness brightness = Brightness.light,
}) {
  final dark = brightness == Brightness.dark;
  final background = dark ? const Color(0xFF0B1220) : kBackground;
  final surface = dark ? const Color(0xFF111C2E) : Colors.white;
  final onSurface = dark ? const Color(0xFFE6EDF5) : kInk;
  final muted = dark ? const Color(0xFF9FB3C8) : kMuted;
  final border = dark ? const Color(0xFF22314A) : const Color(0xFFE2EAF0);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: accent,
    secondary: kAmber,
    surface: surface,
    onSurface: onSurface,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: background,
    fontFamily: 'Roboto',
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        color: onSurface,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: TextStyle(
        color: onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: TextStyle(color: onSurface, fontSize: 14, height: 1.35),
      bodySmall: TextStyle(color: muted, fontSize: 12, height: 1.35),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: surface,
      indicatorColor: accent.withValues(alpha: dark ? 0.24 : 0.12),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? accent : muted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 23,
          color: selected ? accent : muted,
        );
      }),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      hintStyle: TextStyle(color: muted.withValues(alpha: 0.8), fontSize: 14),
      prefixIconColor: muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: accent, width: 1.4),
      ),
    ),
  );
}
