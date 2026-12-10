import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../app_theme.dart';
import '../data/indonesia_cities.dart';
import '../l10n/app_strings.dart';
import '../services/location_service.dart';
import '../services/prayer_settings_controller.dart';
import '../widgets/islamic_pattern.dart';
import 'home_screen.dart';
import 'splash_screen.dart';

/// Onboarding perdana: sambutan, pilihan bahasa, pilihan kota, dan ringkasan
/// fitur. Tersimpan sekali jalan lewat SharedPreferences.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const cityKey = 'siraj_selected_city';

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _searchController = TextEditingController();
  int _page = 0;
  IndonesiaCity _city = defaultCity;
  String _search = '';
  bool _locating = false;

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _next() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(SplashScreen.onboardingKey, true);
    await prayerSettings.setCity(_city);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  Future<void> _useGps() async {
    setState(() => _locating = true);
    final pos = await LocationService().getCurrentLocation();
    if (!mounted) return;
    if (pos == null) {
      setState(() => _locating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t('obLocationFailed'))),
      );
      return;
    }
    // Kota terdekat berdasarkan jarak kuadrat (cukup untuk skala kota).
    IndonesiaCity nearest = indonesiaCities.first;
    var best = double.infinity;
    for (final c in indonesiaCities) {
      final d = math.pow(c.latitude - pos.latitude, 2) +
          math.pow(c.longitude - pos.longitude, 2);
      if (d < best) {
        best = d.toDouble();
        nearest = c;
      }
    }
    setState(() {
      _locating = false;
      _city = nearest;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: l10n,
      builder: (context, _) {
        final isLast = _page == 3;
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.35),
                radius: 1.3,
                colors: [Color(0xFF176E52), Color(0xFF051E16)],
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: IslamicPattern()),
                SafeArea(
                  child: Column(
                    children: [
                      _topBar(isLast),
                      Expanded(
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (i) => setState(() => _page = i),
                          children: [
                            _brandPage(),
                            _languagePage(),
                            _cityPage(),
                            _featuresPage(),
                          ],
                        ),
                      ),
                      _bottomBar(isLast),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------------------- kerangka
  Widget _topBar(bool isLast) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
      child: Row(
        children: [
          Text(
            'TAQWA',
            style: TextStyle(
              fontFamily: 'Spectral',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              letterSpacing: 5,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const Spacer(),
          if (!isLast)
            TextButton(
              onPressed: _finish,
              child: Text(
                l10n.t('obSkip'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottomBar(bool isLast) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 22),
      child: Row(
        children: [
          Row(children: [for (var i = 0; i < 4; i++) _dot(i)]),
          const Spacer(),
          GestureDetector(
            onTap: isLast ? _finish : _next,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: EdgeInsets.symmetric(
                  horizontal: isLast ? 30 : 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [SirajTheme.goldSoft, SirajTheme.gold],
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: SirajTheme.gold.withValues(alpha: 0.45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.t(isLast ? 'obStart' : 'obNext'),
                    style: const TextStyle(
                      color: Color(0xFF3A2E10),
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isLast ? Icons.check : Icons.arrow_forward,
                    color: const Color(0xFF3A2E10),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(int i) {
    final active = i == _page;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(right: 6),
      width: active ? 22 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active
            ? SirajTheme.gold
            : Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _pageTitle(String title, String desc) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Spectral',
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          desc,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.55,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ halaman 1
  Widget _brandPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SirajTheme.gold.withValues(alpha: 0.22),
                  Colors.transparent,
                ],
              ),
            ),
            child: Center(
              child: Image.asset('assets/icon/siraj_icon_fg.png',
                  width: 186, height: 186),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'تَقْوَى',
            style: const TextStyle(
                fontFamily: 'Amiri',
                fontSize: 32,
                height: 1.6,
                color: SirajTheme.goldSoft),
          ),
          _pageTitle(l10n.t('obWelcomeTitle'), l10n.t('obWelcomeDesc')),
          const SizedBox(height: 20),
          const GoldOrnament(width: 46),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ halaman 2
  Widget _languagePage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _pageTitle(l10n.t('obLangTitle'), l10n.t('obLangDesc')),
          const SizedBox(height: 34),
          _langCard('id', 'Bahasa Indonesia', 'ID'),
          const SizedBox(height: 14),
          _langCard('en', 'English', 'EN'),
        ],
      ),
    );
  }

  Widget _langCard(String code, String name, String badge) {
    final active = l10n.code == code;
    return GestureDetector(
      onTap: () => l10n.setCode(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: active
              ? SirajTheme.gold.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? SirajTheme.gold
                : Colors.white.withValues(alpha: 0.18),
            width: active ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? SirajTheme.gold
                    : Colors.white.withValues(alpha: 0.1),
              ),
              child: Center(
                child: Text(
                  badge,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: active ? const Color(0xFF3A2E10) : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: active ? SirajTheme.goldSoft : Colors.white,
                ),
              ),
            ),
            if (active)
              const Icon(Icons.check_circle, color: SirajTheme.gold),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ halaman 3
  Widget _cityPage() {
    final filtered = indonesiaCities
        .where((c) =>
            c.name.toLowerCase().contains(_search) ||
            c.province.toLowerCase().contains(_search))
        .toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 6),
          _pageTitle(l10n.t('obCityTitle'), l10n.t('obCityDesc')),
          const SizedBox(height: 20),
          // GPS + pencarian
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) =>
                      setState(() => _search = v.trim().toLowerCase()),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: l10n.t('obSearchCity'),
                    hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45)),
                    prefixIcon: Icon(Icons.search,
                        color: Colors.white.withValues(alpha: 0.6)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _locating ? null : _useGps,
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: SirajTheme.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: SirajTheme.gold.withValues(alpha: 0.6)),
                  ),
                  child: _locating
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: SirajTheme.gold),
                        )
                      : const Icon(Icons.my_location,
                          color: SirajTheme.gold, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final c = filtered[i];
                final active = c.name == _city.name;
                return GestureDetector(
                  onTap: () => setState(() => _city = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 13),
                    decoration: BoxDecoration(
                      color: active
                          ? SirajTheme.gold.withValues(alpha: 0.14)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active
                            ? SirajTheme.gold
                            : Colors.white.withValues(alpha: 0.12),
                        width: active ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          active
                              ? Icons.check_circle
                              : Icons.location_on_outlined,
                          color: active
                              ? SirajTheme.gold
                              : Colors.white.withValues(alpha: 0.5),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? SirajTheme.goldSoft
                                      : Colors.white,
                                ),
                              ),
                              Text(
                                c.province,
                                style: TextStyle(
                                  fontSize: 13,
                                  color:
                                      Colors.white.withValues(alpha: 0.55),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ halaman 4
  Widget _featuresPage() {
    final items = [
      (Icons.mosque_outlined, l10n.t('obFeat1t'), l10n.t('obFeat1d')),
      (Icons.menu_book_outlined, l10n.t('obFeat2t'), l10n.t('obFeat2d')),
      (Icons.explore_outlined, l10n.t('obFeat3t'), l10n.t('obFeat3d')),
      (Icons.auto_awesome_outlined, l10n.t('obFeat4t'), l10n.t('obFeat4d')),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            l10n.t('obFeatTitle'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Spectral',
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 28),
          for (final item in items) ...[
            _featureRow(item.$1, item.$2, item.$3),
            if (item != items.last) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _featureRow(IconData icon, String title, String desc) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SirajTheme.gold.withValues(alpha: 0.16),
            ),
            child: Icon(icon, color: SirajTheme.gold, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
