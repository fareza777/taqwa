import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/bookmark_service.dart';
import '../services/notification_service.dart';
import '../theme_controller.dart';
import '../widgets/app_header.dart';
import '../widgets/rate_app_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppHeader(
          title: l10n.t('titleSettings'),
          subtitle: l10n.t('settingsSubtitle'),
          icon: Icons.settings_outlined,
        ),
        const SizedBox(height: 20),
        _sectionLabel(context, l10n.t('secAppearance')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _modeCard(context, ThemeMode.light, Icons.light_mode_outlined,
                  l10n.t('modeLight')),
              const SizedBox(width: 10),
              _modeCard(context, ThemeMode.dark, Icons.dark_mode_outlined,
                  l10n.t('modeDark')),
              const SizedBox(width: 10),
              _modeCard(context, ThemeMode.system,
                  Icons.settings_suggest_outlined, l10n.t('modeSystem')),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _oledTile(context),
        ),
        const SizedBox(height: 26),
        _sectionLabel(context, l10n.t('secPalette')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              _dynamicDot(context),
              const SizedBox(width: 14),
              for (var i = 0; i < appPalettes.length; i++) ...[
                Opacity(
                  opacity: themeController.dynamicColor ? 0.35 : 1,
                  child: IgnorePointer(
                    ignoring: themeController.dynamicColor,
                    child: _paletteDot(context, i),
                  ),
                ),
                if (i < appPalettes.length - 1) const SizedBox(width: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 26),
        _sectionLabel(context, l10n.t('secLanguage')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _langCard(context, 'id', 'Bahasa Indonesia', 'ID'),
              const SizedBox(width: 10),
              _langCard(context, 'en', 'English', 'EN'),
            ],
          ),
        ),
        const SizedBox(height: 26),
        _sectionLabel(context, l10n.t('secAdhan')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: notificationService,
            builder: (context, _) => _adhanCard(context),
          ),
        ),
        const SizedBox(height: 26),
        _sectionLabel(context, l10n.t('secBookmark')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: bookmarkService,
            builder: (context, _) => _bookmarkTile(context),
          ),
        ),
        const SizedBox(height: 26),
        _sectionLabel(context, l10n.t('secAbout')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _aboutCard(context),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _modeCard(
      BuildContext context, ThemeMode mode, IconData icon, String label) {
    final active = themeController.mode == mode;
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => themeController.setMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: active
                ? primary.withValues(alpha: 0.10)
                : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.15),
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon,
                  color: active
                      ? primary
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5),
                  size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _paletteDot(BuildContext context, int index) {
    final palette = appPalettes[index];
    final active = themeController.paletteIndex == index;
    return GestureDetector(
      onTap: () => themeController.setPalette(index),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: palette.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: active ? SirajTheme.gold : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.4),
                  blurRadius: active ? 10 : 4,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: active
                ? const Icon(Icons.check, color: Colors.white, size: 22)
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            palette.name,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              color: active
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langCard(
      BuildContext context, String code, String name, String badge) {
    final active = l10n.code == code;
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => l10n.setCode(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: active
                ? primary.withValues(alpha: 0.10)
                : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active
                  ? primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.15),
              width: active ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? primary
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.1),
                ),
                child: Center(
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: active ? Colors.white : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight:
                        active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? primary : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (active)
                Icon(Icons.check_circle, color: primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  /// Titik "Dinamis": warna mengikuti sistem (Material You, Android 12+).
  Widget _dynamicDot(BuildContext context) {
    final active = themeController.dynamicColor;
    return GestureDetector(
      onTap: () => themeController.setDynamicColor(!active),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const SweepGradient(
                colors: [
                  Color(0xFF0E7C61),
                  Color(0xFF3E6FB0),
                  Color(0xFF7A4FA3),
                  Color(0xFFB0475E),
                  Color(0xFF0E7C61),
                ],
              ),
              border: Border.all(
                color: active ? SirajTheme.gold : Colors.transparent,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.4),
                  blurRadius: active ? 10 : 4,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: active
                ? const Icon(Icons.check, color: Colors.white, size: 22)
                : const Icon(Icons.auto_awesome,
                    color: Colors.white, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.t('dynamicColor'),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              color: active
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _oledTile(BuildContext context) {
    final active = themeController.oledBlack;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.contrast,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.t('oledBlack'),
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  l10n.t('oledDesc'),
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: active,
            activeThumbColor: SirajTheme.gold,
            onChanged: (v) => themeController.setOledBlack(v),
          ),
        ],
      ),
    );
  }

  Widget _adhanCard(BuildContext context) {
    final on = notificationService.enabled;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: on
              ? SirajTheme.gold.withValues(alpha: 0.55)
              : Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.12),
          width: on ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: SirajTheme.gold.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.campaign_outlined,
                      color: SirajTheme.gold, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('adhanEnable'),
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l10n.t('adhanEnableDesc'),
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: on,
                  activeThumbColor: SirajTheme.gold,
                  onChanged: (v) => notificationService.setEnabled(v),
                ),
              ],
            ),
          ),
          if (on) ...[
            Divider(
              height: 1,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.1),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.t('adhanSound'),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                children: [
                  _soundCard(context, 'full', Icons.record_voice_over,
                      l10n.t('adhanFull'), l10n.t('adhanFullDesc')),
                  const SizedBox(width: 10),
                  _soundCard(context, 'takbir', Icons.campaign,
                      l10n.t('adhanTakbir'), l10n.t('adhanTakbirDesc')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: FutureBuilder<bool>(
                future: notificationService.canScheduleExact(),
                builder: (context, snap) {
                  final exact = snap.data ?? true;
                  return GestureDetector(
                    onTap: exact
                        ? null
                        : () => notificationService.openExactAlarmSettings(),
                    child: Row(
                      children: [
                        Icon(
                          exact
                              ? Icons.check_circle_outline
                              : Icons.warning_amber_rounded,
                          size: 16,
                          color: exact ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.t(exact
                                ? 'exactAlarmOn'
                                : 'exactAlarmOff'),
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        if (!exact)
                          Text(
                            l10n.t('exactAlarmEnable'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: SirajTheme.gold,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await notificationService.showTestAdhan();
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text(l10n.t('adhanNoPermission'))),
                      );
                    }
                  },
                  icon: const Icon(Icons.play_circle_outline, size: 18),
                  label: Text(l10n.t('adhanTest')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SirajTheme.gold,
                    side: BorderSide(
                        color: SirajTheme.gold.withValues(alpha: 0.6)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(
                '${l10n.t('adhanNote')}\n${l10n.t('adhanBattery')}',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.45),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _soundCard(BuildContext context, String value, IconData icon,
      String title, String desc) {
    final active = notificationService.sound == value;
    final primary = Theme.of(context).colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: () => notificationService.setSound(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: active
                ? primary.withValues(alpha: 0.10)
                : Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? primary
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.15),
              width: active ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon,
                  size: 20,
                  color: active
                      ? primary
                      : Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5)),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? primary : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bookmarkTile(BuildContext context) {
    final has = bookmarkService.hasBookmark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: SirajTheme.gold.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.bookmark, color: SirajTheme.gold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  has
                      ? '${bookmarkService.surahName} — ${l10n.t('verse')} ${bookmarkService.ayahNumber}'
                      : l10n.t('bookmarkEmpty'),
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                Text(
                  has
                      ? l10n.t('bookmarkSaved')
                      : l10n.t('bookmarkEmptyDesc'),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: has ? () => bookmarkService.clear() : null,
            child: Text(l10n.t('delete')),
          ),
        ],
      ),
    );
  }

  Widget _aboutCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/icon/siraj_icon.png',
                    width: 44,
                    height: 44,
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Taqwa',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    Text('v1.4.0',
                        style: TextStyle(
                            fontSize: 14,
                            color: SirajTheme.gold,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
            child: Text(
              l10n.t('aboutDesc'),
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.65),
              ),
            ),
          ),
          Divider(
              height: 1,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.1)),
          InkWell(
            onTap: () => showRateAppDialog(context),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: SirajTheme.gold.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.star_rounded,
                        color: SirajTheme.gold, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('rateTitle'),
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.t('rateSubtitle'),
                          style: TextStyle(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right,
                      color: SirajTheme.gold),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
