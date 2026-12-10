import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/notification_service.dart';
import 'dhikr_screen.dart';
import 'prayer_screen.dart';
import 'qibla_screen.dart';
import 'quran_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Pastikan jadwal rolling 14 hari selalu penuh saat beranda dibuka.
    notificationService.reschedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      notificationService.reschedule();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      PrayerScreen(),
      QiblaScreen(),
      QuranScreen(),
      DhikrScreen(),
      SettingsScreen(),
    ];
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        height: 68,
        indicatorColor: primary.withValues(alpha: 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque, color: primary),
            label: l10n.t('navPrayer'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: primary),
            label: l10n.t('navQibla'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: primary),
            label: l10n.t('navQuran'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome, color: primary),
            label: l10n.t('navDhikr'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: primary),
            label: l10n.t('navSettings'),
          ),
        ],
      ),
    );
  }
}
