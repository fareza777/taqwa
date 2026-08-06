import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app_theme.dart';
import 'l10n/app_strings.dart';
import 'screens/splash_screen.dart';
import 'services/bookmark_service.dart';
import 'services/notification_service.dart';
import 'theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Wajib: muat data lokal Indonesia agar DateFormat('id_ID') tidak crash.
  await initializeDateFormatting('id_ID', null);
  // Muat preferensi tema, bahasa & pembatas buku yang tersimpan.
  await themeController.load();
  await l10n.load();
  await bookmarkService.load();
  await notificationService.init();
  runApp(const TaqwaApp());
}

class TaqwaApp extends StatelessWidget {
  const TaqwaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([themeController, l10n]),
      builder: (context, _) {
        return DynamicColorBuilder(
          builder: (lightDynamic, darkDynamic) {
            final useDynamic = themeController.dynamicColor &&
                lightDynamic != null &&
                darkDynamic != null;
            final ThemeData lightTheme;
            final ThemeData darkTheme;
            if (useDynamic) {
              lightTheme =
                  SirajTheme.fromDynamic(lightDynamic, Brightness.light);
              darkTheme = SirajTheme.fromDynamic(
                  darkDynamic, Brightness.dark,
                  oled: themeController.oledBlack);
            } else {
              final palette = appPalettes[themeController.paletteIndex];
              lightTheme = SirajTheme.light(palette);
              darkTheme =
                  SirajTheme.dark(palette, oled: themeController.oledBlack);
            }
            return MaterialApp(
              title: 'Taqwa — Waktu Shalat, Al-Qur\'an & Kiblat',
              debugShowCheckedModeBanner: false,
              theme: lightTheme,
              darkTheme: darkTheme,
              themeMode: themeController.mode,
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}
