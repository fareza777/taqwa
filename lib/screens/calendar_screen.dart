import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app_theme.dart';
import '../data/islamic_events.dart';
import '../l10n/app_strings.dart';
import '../utils/hijri_util.dart';
import '../widgets/islamic_pattern.dart';

/// Kalender Hijriyah & Masehi sesuai Manhaj Salaf: hanya menampilkan puasa
/// wajib/sunnah yang sahih, dua hari raya syar'i (Idul Fitri & Idul Adha),
/// hari tasyrik yang dilarang puasa, serta koreksi rukyatul hilal (-2..+2 hari).
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visible;

  static const _masehiMonths = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const _weekdayLabels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  static const _colorHariRaya = Color(0xFF7C4DFF);
  static const _colorDilarang = Color(0xFFE05252);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visible = DateTime(now.year, now.month);
    hijriController.addListener(_onHijriChanged);
  }

  @override
  void dispose() {
    hijriController.removeListener(_onHijriChanged);
    super.dispose();
  }

  void _onHijriChanged() {
    if (mounted) setState(() {});
  }

  void _shiftMonth(int delta) =>
      setState(() => _visible = DateTime(_visible.year, _visible.month + delta));

  void _goToday() {
    final now = DateTime.now();
    setState(() => _visible = DateTime(now.year, now.month));
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  Color _dotColor(IslamicEventType type) => switch (type) {
        IslamicEventType.wajib => Theme.of(context).colorScheme.primary,
        IslamicEventType.sunnah => SirajTheme.gold,
        IslamicEventType.hariRaya => _colorHariRaya,
        IslamicEventType.dilarang => _colorDilarang,
      };

  String _typeLabel(IslamicEventType type) => switch (type) {
        IslamicEventType.wajib => 'Wajib',
        IslamicEventType.sunnah => 'Sunnah',
        IslamicEventType.hariRaya => 'Hari Raya Syar\'i',
        IslamicEventType.dilarang => 'Dilarang Puasa',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _header(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                children: [
                  _monthNav(),
                  const SizedBox(height: 10),
                  _hijriOffsetBar(),
                  const SizedBox(height: 12),
                  _weekdayRow(),
                  const SizedBox(height: 6),
                  _grid(),
                  const SizedBox(height: 14),
                  _legend(),
                  const SizedBox(height: 22),
                  _eventsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hijriOffsetBar() {
    final off = hijriController.offsetDays;
    final label = off == 0
        ? '0 (${l10n.t('hijriStandard')})'
        : '${off > 0 ? '+' : ''}$off ${l10n.t('daysUnit')}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.tune, size: 17, color: SirajTheme.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${l10n.t('hijriAdjustTitle')}: $label',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            onPressed: off > -2
                ? () => hijriController.setOffsetDays(off - 1)
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_circle_outline, size: 20),
            onPressed: off < 2
                ? () => hijriController.setOffsetDays(off + 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final now = DateTime.now();
    final todayLabel =
        '${DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now)} • ${hijriOf(now).label} H';
    return Container(
      decoration: BoxDecoration(
        gradient: sirajHeaderGradient(context),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        child: Stack(
          children: [
            const Positioned.fill(child: IslamicPattern()),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Spacer(),
                        const Icon(Icons.calendar_month,
                            color: SirajTheme.goldSoft),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        l10n.t('calendarShortTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        todayLabel,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: GoldOrnament(width: 40),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _monthNav() {
    return Row(
      children: [
        _navButton(Icons.chevron_left, () => _shiftMonth(-1)),
        Expanded(
          child: Column(
            children: [
              Text(
                '${_masehiMonths[_visible.month - 1]} ${_visible.year}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                _hijriRangeLabel(),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: SirajTheme.gold,
                ),
              ),
            ],
          ),
        ),
        TextButton(onPressed: _goToday, child: Text(l10n.t('todayLabel'))),
        _navButton(Icons.chevron_right, () => _shiftMonth(1)),
      ],
    );
  }

  Widget _navButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.35)),
        ),
        child: Icon(icon,
            color: Theme.of(context).colorScheme.primary, size: 22),
      ),
    );
  }

  String _hijriRangeLabel() {
    final first = hijriOf(DateTime(_visible.year, _visible.month, 1));
    final last = hijriOf(DateTime(_visible.year, _visible.month + 1, 0));
    if (first.month == last.month && first.year == last.year) {
      return '${first.monthName} ${first.year} H';
    }
    if (first.year == last.year) {
      return '${first.monthName} – ${last.monthName} ${last.year} H';
    }
    return '${first.monthName} ${first.year} – ${last.monthName} ${last.year} H';
  }

  Widget _weekdayRow() {
    return Row(
      children: _weekdayLabels
          .map((w) => Expanded(
                child: Center(
                  child: Text(
                    w,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: w == 'Jum'
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _grid() {
    final firstDay = DateTime(_visible.year, _visible.month, 1);
    final startOffset = firstDay.weekday - 1;
    final daysInMonth = DateTime(_visible.year, _visible.month + 1, 0).day;
    final cells = ((startOffset + daysInMonth) / 7).ceil() * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.62,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: cells,
      itemBuilder: (context, i) {
        final dayNum = i - startOffset + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          return const SizedBox.shrink();
        }
        return _cell(DateTime(_visible.year, _visible.month, dayNum));
      },
    );
  }

  Widget _cell(DateTime date) {
    final h = hijriOf(date);
    final events = IslamicEvents.forDate(date);
    final today = _isToday(date);
    final ramadhan = h.month == 9;
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: today
            ? primary
            : ramadhan
                ? primary.withValues(alpha: 0.07)
                : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: today
              ? primary
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: today ? Colors.white : null,
            ),
          ),
          Text(
            '${h.day}',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: today ? SirajTheme.goldSoft : SirajTheme.gold,
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 5,
            child: events.isEmpty
                ? null
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: events
                        .take(3)
                        .map((e) => Container(
                              width: 4.5,
                              height: 4.5,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 1.2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    today ? Colors.white : _dotColor(e.type),
                              ),
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _legend() {
    return Wrap(
      spacing: 14,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _legendItem(Theme.of(context).colorScheme.primary, 'Wajib'),
        _legendItem(SirajTheme.gold, 'Sunnah'),
        _legendItem(_colorHariRaya, 'Hari Raya Syar\'i'),
        _legendItem(_colorDilarang, 'Dilarang Puasa'),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }

  Widget _eventsSection() {
    final daysInMonth = DateTime(_visible.year, _visible.month + 1, 0).day;
    final items = <MapEntry<DateTime, List<IslamicEvent>>>[];
    for (var d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_visible.year, _visible.month, d);
      final events = IslamicEvents.forDate(date)
          .where((e) =>
              !e.name.startsWith('Puasa Sunnah Senin') &&
              !e.name.startsWith('Puasa Sunnah Kamis'))
          .toList();
      if (events.isNotEmpty) items.add(MapEntry(date, events));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _ornamentLine()),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'Amalan & Hari Syar\'i Bulan Ini',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(child: _ornamentLine()),
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(
                'Tidak ada catatan khusus bulan ini selain puasa sunnah Senin & Kamis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                ),
              ),
            ),
          )
        else
          ...items.expand(
              (entry) => entry.value.map((e) => _eventCard(entry.key, e))),
        const SizedBox(height: 8),
        Text(
          'Angka kecil berwarna emas adalah tanggal Hijriyah. Titik emas juga menandai puasa sunnah Senin & Kamis. '
          'Hari raya tahunan syar\'i hanya Idul Fitri & Idul Adha.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.5,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.52),
          ),
        ),
      ],
    );
  }

  Widget _eventCard(DateTime date, IslamicEvent e) {
    final h = hijriOf(date);
    final color = _dotColor(e.type);
    final today = _isToday(date);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: today
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.6)
              : SirajTheme.gold.withValues(alpha: 0.22),
          width: today ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                Text(
                  _masehiMonths[date.month - 1].substring(0, 3),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${h.label} H',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SirajTheme.gold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  e.description,
                  textAlign: TextAlign.justify,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.48,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
                ),
                if (e.source != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    e.source!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: SirajTheme.gold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _typeLabel(e.type),
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ornamentLine() {
    return Container(
      height: 1.2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            SirajTheme.gold.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
