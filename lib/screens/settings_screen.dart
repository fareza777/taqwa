import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/bookmark_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_settings_controller.dart';
import '../theme_controller.dart';
import '../utils/hijri_util.dart';
import '../utils/prayer_calc.dart';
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
        _sectionLabel(context, l10n.t('secPrayerCalc')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: Listenable.merge([prayerSettings, hijriController]),
            builder: (context, _) => _prayerCalcCard(context),
          ),
        ),
        const SizedBox(height: 24),
        _sectionLabel(context, l10n.t('secAdhan')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: notificationService,
            builder: (context, _) => _adhanCard(context),
          ),
        ),
        const SizedBox(height: 24),
        _sectionLabel(context, l10n.t('secTilawah')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: prayerSettings,
            builder: (context, _) => _tilawahCard(context),
          ),
        ),
        const SizedBox(height: 24),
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
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _oledTile(context),
        ),
        const SizedBox(height: 24),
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
        const SizedBox(height: 24),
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
        const SizedBox(height: 24),
        _sectionLabel(context, l10n.t('secBookmark')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: bookmarkService,
            builder: (context, _) => _bookmarkTile(context),
          ),
        ),
        const SizedBox(height: 24),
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
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  // ------------------------------------------------ Metode Shalat & Hijriyah
  Widget _prayerCalcCard(BuildContext context) {
    final off = hijriController.offsetDays;
    final offText = off == 0
        ? '0 (${l10n.t('hijriStandard')})'
        : '${off > 0 ? '+' : ''}$off ${l10n.t('daysUnit')}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('calcMethodTitle'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final m in PrayerCalcMethod.values)
                ChoiceChip(
                  label: Text(m.shortName,
                      style: const TextStyle(fontSize: 12.5)),
                  selected: prayerSettings.method == m,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) {
                    prayerSettings.setMethod(m);
                    notificationService.reschedule();
                  },
                ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.t('hijriOffsetTitle')}: $offText',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      l10n.t('hijriOffsetDesc'),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: off > -2
                    ? () => hijriController.setOffsetDays(off - 1)
                    : null,
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: off < 2
                    ? () => hijriController.setOffsetDays(off + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------ Target Tilawah & Font
  Widget _tilawahCard(BuildContext context) {
    const targets = [10, 20, 50, 100];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.t('dailyTargetTitle'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
          Text(
            l10n.t('dailyTargetDesc'),
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final t in targets)
                ChoiceChip(
                  label: Text('$t ${l10n.t('verse')}',
                      style: const TextStyle(fontSize: 12.5)),
                  selected: prayerSettings.dailyAyahTarget == t,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => prayerSettings.setDailyAyahTarget(t),
                ),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              Text(l10n.t('arabicFontSize'),
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                '${prayerSettings.arabicFontSize.round()} pt',
                style: const TextStyle(
                    color: SirajTheme.gold, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          Slider(
            value: prayerSettings.arabicFontSize,
            min: 20,
            max: 38,
            divisions: 9,
            onChanged: prayerSettings.setArabicFontSize,
          ),
        ],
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
          padding: const EdgeInsets.symmetric(vertical: 15),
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
                  size: 25),
              const SizedBox(height: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
                width: 32,
                height: 32,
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
                      fontSize: 13,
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
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: active ? primary : null,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (active) Icon(Icons.check_circle, color: primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }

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
                : const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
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
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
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
            child: const Icon(Icons.contrast, color: Colors.white, size: 18),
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
                    fontSize: 12.5,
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
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
          width: on ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                          fontSize: 12.5,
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
              child: Text(
                l10n.t('adhanSound'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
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
            // Pengingat sebelum adzan
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('prePrayerTitle'),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final m in [0, 5, 10, 15])
                        ChoiceChip(
                          label: Text(
                            m == 0 ? 'Off' : '-$m mnt',
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: notificationService.prePrayerMinutes == m,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) =>
                              notificationService.setPrePrayerMinutes(m),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Mode granular per shalat
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.t('perPrayerAlerts'),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  for (final p in NotificationService.prayerKeys)
                    _perPrayerRow(context, p),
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
                            l10n.t(exact ? 'exactAlarmOn' : 'exactAlarmOff'),
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                        ),
                        if (!exact)
                          Text(
                            l10n.t('exactAlarmEnable'),
                            style: const TextStyle(
                              fontSize: 13.5,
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
                        SnackBar(content: Text(l10n.t('adhanNoPermission'))),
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                '${l10n.t('adhanNote')}\n${l10n.t('adhanBattery')}',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.48),
                ),
              ),
            ),
          ],
          // Pengingat Amalan Sunnah (selalu dapat diatur independen)
          Divider(
            height: 1,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              l10n.t('sunnahRemindersTitle'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          SwitchListTile(
            dense: true,
            title: Text(l10n.t('dhikrRemindersTitle'),
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.t('dhikrRemindersDesc'),
                style: const TextStyle(fontSize: 12)),
            value: notificationService.dhikrReminders,
            activeThumbColor: SirajTheme.gold,
            onChanged: notificationService.setDhikrReminders,
          ),
          SwitchListTile(
            dense: true,
            title: Text(l10n.t('fridayReminderTitle'),
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.t('fridayReminderDesc'),
                style: const TextStyle(fontSize: 12)),
            value: notificationService.fridayReminder,
            activeThumbColor: SirajTheme.gold,
            onChanged: notificationService.setFridayReminder,
          ),
          SwitchListTile(
            dense: true,
            title: Text(l10n.t('fastingReminderTitle'),
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w700)),
            subtitle: Text(l10n.t('fastingReminderDesc'),
                style: const TextStyle(fontSize: 12)),
            value: notificationService.fastingReminder,
            activeThumbColor: SirajTheme.gold,
            onChanged: notificationService.setFastingReminder,
          ),
        ],
      ),
    );
  }

  Widget _perPrayerRow(BuildContext context, String prayer) {
    final mode = notificationService.prayerModes[prayer] ?? PrayerAlertMode.full;
    final (String label, IconData icon) = switch (mode) {
      PrayerAlertMode.full => ('Adzan', Icons.volume_up_outlined),
      PrayerAlertMode.takbir => ('Takbir', Icons.campaign_outlined),
      PrayerAlertMode.silent => ('Senyap', Icons.notifications_none),
      PrayerAlertMode.off => ('Mati', Icons.notifications_off_outlined),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(prayer,
                style: const TextStyle(
                    fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              final modes = PrayerAlertMode.values;
              final next = modes[(modes.indexOf(mode) + 1) % modes.length];
              notificationService.setPrayerMode(prayer, next);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: mode == PrayerAlertMode.off
                    ? Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.06)
                    : Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon,
                      size: 15,
                      color: mode == PrayerAlertMode.off
                          ? Colors.grey
                          : Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: mode == PrayerAlertMode.off
                          ? Colors.grey
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
              const SizedBox(height: 6),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  color: active ? primary : null,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.35,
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
    final count = bookmarkService.items.length;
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
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(
                  has
                      ? '$count ${l10n.t('tabBookmarks')} • ${l10n.t('bookmarkSaved')}'
                      : l10n.t('bookmarkEmptyDesc'),
                  style: TextStyle(
                    fontSize: 12.5,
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
                    Text('v2.0.0 • F7 Developer',
                        style: TextStyle(
                            fontSize: 13.5,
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
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.6,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.68),
              ),
            ),
          ),
          Divider(
            height: 1,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          InkWell(
            onTap: () => SharePlus.instance.share(
              ShareParams(
                text:
                    'Taqwa — Waktu Shalat Offline, Al-Qur\'an, Kiblat, Dzikir & Kalender Hijriyah sesuai Sunnah. https://github.com/fareza777/taqwa',
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: SirajTheme.gold.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.share_outlined,
                        color: SirajTheme.gold, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.t('shareAppTitle'),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700)),
                        Text(
                          l10n.t('shareAppDesc'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: SirajTheme.gold),
                ],
              ),
            ),
          ),
          Divider(
            height: 1,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
          InkWell(
            onTap: () => showRateAppDialog(context),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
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
                              fontSize: 14, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.t('rateSubtitle'),
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: SirajTheme.gold),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
