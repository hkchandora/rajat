import 'package:flutter/material.dart';

import '../models/booking.dart';

/// The app's own colours (room states, badges), available in light and dark.
@immutable
class HotelColors extends ThemeExtension<HotelColors> {
  const HotelColors({
    required this.accent,
    required this.accentSoft,
    required this.brass,
    required this.brassSoft,
    required this.danger,
    required this.dangerSoft,
    required this.free,
    required this.freeSoft,
    required this.line,
    required this.muted,
    required this.page,
  });

  final Color accent; // Guest staying, main buttons
  final Color accentSoft;
  final Color brass; // Pre-booked
  final Color brassSoft;
  final Color danger; // Cancelled, delete
  final Color dangerSoft;
  final Color free; // Free rooms, checked out
  final Color freeSoft;
  final Color line; // Borders
  final Color muted; // Secondary text
  final Color page; // Page background

  static const light = HotelColors(
    accent: Color(0xFF1D5E51),
    accentSoft: Color(0xFFE2EFEB),
    brass: Color(0xFF9C6A16),
    brassSoft: Color(0xFFF6ECD9),
    danger: Color(0xFFAE3528),
    dangerSoft: Color(0xFFF8E4E1),
    free: Color(0xFF6A7A82),
    freeSoft: Color(0xFFEDF1F0),
    line: Color(0xFFD9E1DF),
    muted: Color(0xFF5B6B73),
    page: Color(0xFFF2F5F4),
  );

  static const dark = HotelColors(
    accent: Color(0xFF56B9A2),
    accentSoft: Color(0xFF1D3933),
    brass: Color(0xFFE2B262),
    brassSoft: Color(0xFF3A2F1C),
    danger: Color(0xFFEC7B6F),
    dangerSoft: Color(0xFF3B2220),
    free: Color(0xFF93A3AA),
    freeSoft: Color(0xFF1F2C32),
    line: Color(0xFF28363D),
    muted: Color(0xFF93A3AA),
    page: Color(0xFF0F171B),
  );

  static HotelColors of(BuildContext context) =>
      Theme.of(context).extension<HotelColors>() ?? light;

  /// (background, text) for a status badge.
  (Color, Color) forStatus(BookingStatus s) => switch (s) {
        BookingStatus.staying => (accentSoft, accent),
        BookingStatus.prebooked => (brassSoft, brass),
        BookingStatus.completed => (freeSoft, free),
        BookingStatus.cancelled => (dangerSoft, danger),
      };

  @override
  HotelColors copyWith({
    Color? accent,
    Color? accentSoft,
    Color? brass,
    Color? brassSoft,
    Color? danger,
    Color? dangerSoft,
    Color? free,
    Color? freeSoft,
    Color? line,
    Color? muted,
    Color? page,
  }) {
    return HotelColors(
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      brass: brass ?? this.brass,
      brassSoft: brassSoft ?? this.brassSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      free: free ?? this.free,
      freeSoft: freeSoft ?? this.freeSoft,
      line: line ?? this.line,
      muted: muted ?? this.muted,
      page: page ?? this.page,
    );
  }

  @override
  HotelColors lerp(ThemeExtension<HotelColors>? other, double t) {
    if (other is! HotelColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return HotelColors(
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      brass: l(brass, other.brass),
      brassSoft: l(brassSoft, other.brassSoft),
      danger: l(danger, other.danger),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      free: l(free, other.free),
      freeSoft: l(freeSoft, other.freeSoft),
      line: l(line, other.line),
      muted: l(muted, other.muted),
      page: l(page, other.page),
    );
  }
}

class AppTheme {
  static ThemeData light() => _build(
        Brightness.light,
        HotelColors.light,
        surface: Colors.white,
        ink: const Color(0xFF16242B),
        onAccent: Colors.white,
      );

  static ThemeData dark() => _build(
        Brightness.dark,
        HotelColors.dark,
        surface: const Color(0xFF172228),
        ink: const Color(0xFFE5ECEE),
        onAccent: const Color(0xFF0F171B),
      );

  static ThemeData _build(
    Brightness brightness,
    HotelColors c, {
    required Color surface,
    required Color ink,
    required Color onAccent,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: brightness,
    ).copyWith(
      primary: c.accent,
      onPrimary: onAccent,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.accent,
      surface: surface,
      onSurface: ink,
      error: c.danger,
      outline: c.line,
      outlineVariant: c.line,
    );
    final radius10 = BorderRadius.circular(10);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: radius10,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.page,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: c.line)),
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.page,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: border(c.line),
        enabledBorder: border(c.line),
        focusedBorder: border(c.accent, 2),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger, 2),
        helperStyle: TextStyle(color: c.muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          shape: RoundedRectangleBorder(borderRadius: radius10),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 46),
          foregroundColor: ink,
          side: BorderSide(color: c.line),
          shape: RoundedRectangleBorder(borderRadius: radius10),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.accentSoft,
          selectedForegroundColor: c.accent,
          side: BorderSide(color: c.line),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: c.line),
        selectedColor: c.accentSoft,
        backgroundColor: surface,
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w600),
        shape: const StadiumBorder(),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.accentSoft,
        height: 68,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: c.accentSoft,
        selectedIconTheme: IconThemeData(color: c.accent),
        selectedLabelTextStyle:
            TextStyle(color: c.accent, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle:
            TextStyle(color: c.muted, fontWeight: FontWeight.w600),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.accent,
        foregroundColor: onAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
