import 'package:flutter/material.dart';
import 'models/prayer_times.dart';

/// Taqwa design system (sebelumnya SirajTheme — nama kelas dipertahankan
/// untuk kompatibilitas internal).
/// A premium Islamic aesthetic: deep emerald green + warm gold on cream canvas,
/// with a refined dark mode. Typography blends the Spectral serif for Latin
/// text with the Amiri serif for Arabic — both bundled as app assets so they
/// render instantly and work fully offline.
class SirajTheme {
  SirajTheme._();

  // ---- Brand palette -------------------------------------------------------
  static const Color emerald = Color(0xFF0E6E54); // primary deep teal-green
  static const Color emeraldDark = Color(0xFF074D3A);
  static const Color emeraldLight = Color(0xFF1B9B7A);
  static const Color gold = Color(0xFFC9A227); // accent / ornamental
  static const Color goldSoft = Color(0xFFE7D29A);
  static const Color cream = Color(0xFFF7F4EC); // light canvas
  static const Color ink = Color(0xFF1C2B27); // text on light
  static const Color sand = Color(0xFFEFE7D6);

  // Dark mode
  static const Color night = Color(0xFF0B1512);
  static const Color nightSurface = Color(0xFF122019);
  static const Color nightCard = Color(0xFF16302A);
  static const Color moonText = Color(0xFFE8EDE9);

  static const Color kaaba = Color(0xFF1A1A1A);

  // ---- Light theme ---------------------------------------------------------
  static ThemeData light(AppPalette palette) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: Brightness.light,
      primary: palette.primary,
      secondary: gold,
      surface: cream,
      onSurface: ink,
    );
    return _base(scheme, Brightness.light);
  }

  // ---- Dark theme ----------------------------------------------------------
  static ThemeData dark(AppPalette palette, {bool oled = false}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: Brightness.dark,
      primary: palette.primaryDarkMode,
      secondary: gold,
      surface: nightSurface,
      onSurface: moonText,
    );
    return _base(scheme, Brightness.dark, oled: oled);
  }

  // ---- Material You (dynamic color, Android 12+) ---------------------------
  static ThemeData fromDynamic(ColorScheme scheme, Brightness brightness,
      {bool oled = false}) {
    final s = scheme.copyWith(secondary: gold);
    return _base(s, brightness, oled: oled, dynamicSurfaces: true);
  }

  static ThemeData _base(ColorScheme scheme, Brightness brightness,
      {bool oled = false, bool dynamicSurfaces = false}) {
    final isDark = brightness == Brightness.dark;
    final scaffold = isDark
        ? (oled
            ? Colors.black
            : (dynamicSurfaces ? scheme.surface : night))
        : (dynamicSurfaces ? scheme.surface : cream);
    final canvas = isDark
        ? (oled
            ? Colors.black
            : (dynamicSurfaces ? scheme.surface : nightSurface))
        : (dynamicSurfaces ? scheme.surface : cream);
    final cardColor = dynamicSurfaces
        ? scheme.surfaceContainerLowest
        : (isDark ? nightCard : Colors.white);
    final navBg = dynamicSurfaces
        ? scheme.surfaceContainer
        : (isDark ? nightSurface : Colors.white);

    final baseText = TextStyle(
      fontFamily: 'Spectral',
      color: scheme.onSurface,
      fontWeight: FontWeight.w400,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      canvasColor: canvas,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: (isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme)
          .apply(fontFamily: 'Spectral')
          .copyWith(
            bodyLarge: baseText.copyWith(fontSize: 16, height: 1.5),
            bodyMedium: baseText.copyWith(fontSize: 14, height: 1.5),
            titleLarge: const TextStyle(
              fontFamily: 'Spectral',
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ).copyWith(color: scheme.onSurface),
            titleMedium: const TextStyle(
              fontFamily: 'Spectral',
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ).copyWith(color: scheme.onSurface),
            headlineSmall: const TextStyle(
              fontFamily: 'Spectral',
              fontWeight: FontWeight.w700,
              fontSize: 26,
            ).copyWith(color: scheme.onSurface),
            labelLarge: const TextStyle(
              fontFamily: 'Spectral',
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ).copyWith(color: scheme.onSurface),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Spectral',
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          fontSize: 22,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: isDark
              ? BorderSide(color: emeraldLight.withValues(alpha: 0.18))
              : BorderSide(color: gold.withValues(alpha: 0.25)),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: isDark
            ? emeraldLight.withValues(alpha: 0.18)
            : gold.withValues(alpha: 0.35),
        thickness: 1,
        space: 1,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: navBg,
        selectedItemColor: scheme.primary,
        unselectedItemColor: isDark
            ? moonText.withValues(alpha: 0.45)
            : ink.withValues(alpha: 0.45),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontFamily: 'Spectral',
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'Spectral',
          fontSize: 12,
        ),
      ),
      iconTheme: IconThemeData(color: scheme.primary),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Spectral',
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

/// Palet warna tema yang dapat dipilih pengguna di Pengaturan.
class AppPalette {
  const AppPalette(this.name, this.primary, this.primaryDarkMode);

  final String name;
  final Color primary; // dipakai di light mode
  final Color primaryDarkMode; // varian lebih terang untuk dark mode
}

const List<AppPalette> appPalettes = [
  AppPalette('Zamrud', Color(0xFF0E6E54), Color(0xFF1B9B7A)),
  AppPalette('Safir', Color(0xFF0F5E8C), Color(0xFF2E8FC4)),
  AppPalette('Ametis', Color(0xFF5E35B1), Color(0xFF8B6BC9)),
  AppPalette('Marun', Color(0xFF8E3B3B), Color(0xFFB96666)),
];

/// Gradien header mengikuti warna tema yang sedang aktif.
LinearGradient sirajHeaderGradient(BuildContext context) {
  final p = Theme.of(context).colorScheme.primary;
  final hsl = HSLColor.fromColor(p);
  final darker =
      hsl.withLightness((hsl.lightness * 0.6).clamp(0.0, 1.0)).toColor();
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [p, darker],
  );
}

/// Gradien suasana langit mengikuti jam setempat — dipakai di layar Shalat
/// agar aplikasi terasa "hidup": fajar keunguan, siang biru-emerald,
/// senja keemasan, malam pekat. Teks di atasnya selalu putih.
LinearGradient sirajSkyGradient(DateTime now) {
  final t = now.hour + now.minute / 60.0;
  final List<Color> colors;
  if (t >= 4.5 && t < 6) {
    // Fajar: nila ke teal dengan semburat keemasan.
    colors = const [Color(0xFF1B2350), Color(0xFF0E4F5C), Color(0xFF0E7C61)];
  } else if (t >= 6 && t < 10) {
    // Pagi: emerald segar.
    colors = const [Color(0xFF0B5E54), Color(0xFF12876B)];
  } else if (t >= 10 && t < 15.5) {
    // Siang: biru langit melebur ke emerald.
    colors = const [Color(0xFF0B5E7E), Color(0xFF0E7C61)];
  } else if (t >= 15.5 && t < 18) {
    // Sore: amber hangat ke emerald.
    colors = const [Color(0xFF7A4A1E), Color(0xFF0E6E58)];
  } else if (t >= 18 && t < 19.25) {
    // Maghrib: ungu senja.
    colors = const [Color(0xFF3E2A5E), Color(0xFF7A3A4A)];
  } else {
    // Malam: pekat menenangkan.
    colors = const [Color(0xFF081226), Color(0xFF0B3D33)];
  }
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  );
}

/// Gradien suasana langit adaptif berdasarkan jadwal shalat aktual kota pengguna.
LinearGradient sirajSkyGradientForSchedule(
    DateTime now, PrayerSchedule schedule) {
  final List<Color> colors;
  if (!now.isBefore(schedule.fajr) && now.isBefore(schedule.sunrise)) {
    colors = const [Color(0xFF1B2350), Color(0xFF0E4F5C), Color(0xFF0E7C61)];
  } else if (!now.isBefore(schedule.sunrise) &&
      now.isBefore(schedule.dhuhr.subtract(const Duration(hours: 2)))) {
    colors = const [Color(0xFF0B5E54), Color(0xFF12876B)];
  } else if (!now.isBefore(schedule.dhuhr.subtract(const Duration(hours: 2))) &&
      now.isBefore(schedule.asr)) {
    colors = const [Color(0xFF0B5E7E), Color(0xFF0E7C61)];
  } else if (!now.isBefore(schedule.asr) && now.isBefore(schedule.maghrib)) {
    colors = const [Color(0xFF7A4A1E), Color(0xFF0E6E58)];
  } else if (!now.isBefore(schedule.maghrib) && now.isBefore(schedule.isha)) {
    colors = const [Color(0xFF3E2A5E), Color(0xFF7A3A4A)];
  } else {
    colors = const [Color(0xFF081226), Color(0xFF0B3D33)];
  }
  return LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
  );
}

/// Ornamental gold divider with a centered diamond.
class GoldOrnament extends StatelessWidget {
  const GoldOrnament({super.key, this.width = 120});
  final double width;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _bar(width),
        const _Diamond(),
        _bar(width),
      ],
    );
  }

  Widget _bar(double w) => Container(
        width: w,
        height: 1.2,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              SirajTheme.gold.withValues(alpha: 0.9),
              Colors.transparent,
            ],
          ),
        ),
      );
}

class _Diamond extends StatelessWidget {
  const _Diamond();
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398, // 45deg
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: SirajTheme.gold,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Helper warna & gaya yang adaptif terhadap light/dark mode
// ---------------------------------------------------------------------------

/// Aksen utama mengikuti warna tema aktif (otomatis terang di dark mode).
Color sirajAccent(BuildContext context) =>
    Theme.of(context).colorScheme.primary;

/// Warna aksen untuk nama Arab (varian gelap warna tema di light mode,
/// emas lembut di dark mode).
Color sirajArabicAccent(BuildContext context) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return SirajTheme.goldSoft;
  }
  final hsl = HSLColor.fromColor(Theme.of(context).colorScheme.primary);
  return hsl.withLightness((hsl.lightness * 0.7).clamp(0.0, 1.0)).toColor();
}

/// Gaya teks Arab dengan font Amiri yang ter-bundle sebagai aset,
/// sehingga selalu tampil konsisten meski perangkat offline.
TextStyle sirajArabicStyle(
  BuildContext context, {
  double size = 26,
  double height = 2.0,
  FontWeight weight = FontWeight.w600,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return TextStyle(
    fontFamily: 'Amiri',
    fontSize: size,
    height: height,
    fontWeight: weight,
    color: isDark ? SirajTheme.moonText : SirajTheme.ink,
  );
}
