import 'package:material_ui/material_ui.dart';

const Color kInk = Color(0xFF101219);
const Color kPanel = Color(0xFF191C26);
const Color kPanelHigh = Color(0xFF232734);
const Color kCrimson = Color(0xFFC0435A);
const Color kGold = Color(0xFFD7B26D);
const Color kMint = Color(0xFF6FC7A5);
const Color kSteel = Color(0xFF8EA3C0);

final ThemeData polisimTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kCrimson,
    brightness: Brightness.dark,
    surface: kPanel,
  ),
  scaffoldBackgroundColor: kInk,
  appBarTheme: const AppBarTheme(
    backgroundColor: kInk,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: Colors.white,
    ),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2),
    titleMedium: TextStyle(fontWeight: FontWeight.w600),
    bodyMedium: TextStyle(height: 1.35),
    bodySmall: TextStyle(height: 1.3, color: Colors.white70),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: kCrimson,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFF3A4052)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: kPanel,
    indicatorColor: kCrimson.withValues(alpha: 0.25),
    labelTextStyle: WidgetStateProperty.all(
      const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
  ),
  dividerColor: const Color(0xFF2B3040),
  snackBarTheme: const SnackBarThemeData(backgroundColor: kPanelHigh),
);

class Fmt {
  static String money(int value) {
    if (value.abs() >= 1000000) {
      return '\$${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value.abs() >= 10000) {
      return '\$${(value / 1000).toStringAsFixed(0)}k';
    }
    return '\$$value';
  }

  static String pct(double value, [int decimals = 1]) =>
      '${value.toStringAsFixed(decimals)}%';

  static String date(int week, int year) => 'Week $week, $year';

  static Color moodColor(int value) {
    if (value >= 66) return kMint;
    if (value >= 34) return kGold;
    return kCrimson;
  }
}
