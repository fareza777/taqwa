import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'prayer_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';
import 'dhikr_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // PENTING: instance non-const dibuat ulang di setiap build agar layar
    // ikut ter-build ulang saat bahasa diganti (instance const yang identik
    // dilewati oleh Flutter sehingga teks tidak pernah berubah).
    // State tiap layar tetap terjaga karena tipe widget tidak berubah.
    final screens = [
      PrayerScreen(),
      QiblaScreen(),
      QuranScreen(),
      DhikrScreen(),
      SettingsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.mosque_outlined),
              label: l10n.t('navPrayer')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.explore_outlined),
              label: l10n.t('navQibla')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined),
              label: l10n.t('navQuran')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.auto_awesome_outlined),
              label: l10n.t('navDhikr')),
          BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              label: l10n.t('navSettings')),
        ],
      ),
    );
  }
}
