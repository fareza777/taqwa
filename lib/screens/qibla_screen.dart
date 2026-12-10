import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/location_service.dart';
import '../services/prayer_settings_controller.dart';
import '../utils/qibla_calc.dart';
import '../widgets/app_header.dart';
import '../widgets/qibla_compass.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  final LocationService _locationService = LocationService();
  double? _lat;
  double? _lng;
  bool _fromGps = false;
  double? _qiblaBearing;
  double? _distanceKm;
  double _heading = 0;
  bool _hasHeading = false;
  bool _loading = true;
  bool _lowAccuracy = false;

  // Data akselerometer untuk bubble level (kemiringan ponsel).
  double _tiltX = 0;
  double _tiltY = 0;

  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<MagnetometerEvent>? _magSub;
  StreamSubscription<AccelerometerEvent>? _accelSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _magSub?.cancel();
    _accelSub?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    await _detectLocation();
    _listenCompass();
    _listenLevel();
  }

  Future<void> _detectLocation() async {
    setState(() => _loading = true);
    final pos = await _locationService.getCurrentLocation();
    if (!mounted) return;
    if (pos != null) {
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _fromGps = true;
        _qiblaBearing = calculateQiblaBearing(pos.latitude, pos.longitude);
        _distanceKm = distanceToKaaba(pos.latitude, pos.longitude);
        _loading = false;
      });
    } else {
      // Fallback mulus ke koordinat kota pilihan pengguna agar kompas tetap
      // bisa digunakan meski di dalam ruangan atau tanpa izin GPS.
      final loc = prayerSettings.location;
      setState(() {
        _lat = loc.latitude;
        _lng = loc.longitude;
        _fromGps = false;
        _qiblaBearing = calculateQiblaBearing(loc.latitude, loc.longitude);
        _distanceKm = distanceToKaaba(loc.latitude, loc.longitude);
        _loading = false;
      });
    }
  }

  void _listenCompass() {
    final events = FlutterCompass.events;
    if (events != null) {
      _compassSub = events.listen((event) {
        final h = event.heading;
        if (h == null || !mounted) return;
        final acc = event.accuracy;
        // Pada Android/iOS, akurasi buruk biasanya negatif atau > 20 derajat.
        final lowAcc = acc != null && (acc < 0 || acc > 20);
        if (lowAcc != _lowAccuracy) {
          _lowAccuracy = lowAcc;
        }
        _smooth(h);
      });
    } else {
      _magSub = magnetometerEventStream().listen((event) {
        if (!mounted) return;
        final decl = (_lat != null && _lng != null)
            ? estimateMagneticDeclination(_lat!, _lng!)
            : 0.0;
        final raw =
            (math.atan2(event.y, event.x) * 180 / math.pi + decl + 360) % 360;
        _smooth(raw);
      });
    }
  }

  void _listenLevel() {
    _accelSub = accelerometerEventStream().listen((event) {
      if (!mounted) return;
      // Normalisasi kemiringan (-1..1) terhadap gravitasi ~9.8 m/s².
      final nx = (event.x / 9.8).clamp(-1.0, 1.0);
      final ny = (event.y / 9.8).clamp(-1.0, 1.0);
      if ((nx - _tiltX).abs() > 0.03 || (ny - _tiltY).abs() > 0.03) {
        setState(() {
          _tiltX = _tiltX + (nx - _tiltX) * 0.35;
          _tiltY = _tiltY + (ny - _tiltY) * 0.35;
        });
      }
    });
  }

  void _smooth(double raw) {
    setState(() {
      if (!_hasHeading) {
        _heading = raw;
        _hasHeading = true;
      } else {
        final diff = ((raw - _heading + 540) % 360) - 180;
        _heading = (_heading + diff * 0.2 + 360) % 360;
      }
      _hapticOnAlign();
    });
  }

  bool _wasAligned = false;

  void _hapticOnAlign() {
    final bearing = _qiblaBearing;
    if (bearing == null) return;
    final rel = ((bearing - _heading) % 360 + 360) % 360;
    final aligned = rel < 5 || rel > 355;
    if (aligned && !_wasAligned) {
      HapticFeedback.mediumImpact();
    }
    _wasAligned = aligned;
  }

  bool get _isFlat => math.sqrt(_tiltX * _tiltX + _tiltY * _tiltY) < 0.22;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppHeader(
          title: l10n.t('titleQibla'),
          subtitle: l10n.t('qiblaSubtitle'),
          icon: Icons.explore,
        ),
        const SizedBox(height: 14),
        if (_loading)
          Padding(
            padding: const EdgeInsets.all(60),
            child: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
                strokeWidth: 3,
              ),
            ),
          )
        else
          _compassView(),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _compassView() {
    final primary = Theme.of(context).colorScheme.primary;
    return Column(
      children: [
        if (_lowAccuracy)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Colors.orange, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.t('qiblaInterference'),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Indikator sumber lokasi + tombol segarkan GPS
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _fromGps ? Icons.gps_fixed : Icons.location_city,
                size: 15,
                color: _fromGps ? primary : SirajTheme.gold,
              ),
              const SizedBox(width: 6),
              Text(
                _fromGps
                    ? l10n.t('qiblaGpsActive')
                    : '${l10n.t('qiblaCityFallback')}: ${prayerSettings.location.name}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _detectLocation,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.refresh, size: 17, color: primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: QiblaCompass(
            heading: _heading,
            qiblaBearing: _qiblaBearing!,
          ),
        ),
        const SizedBox(height: 14),
        // Bubble level indikator kemiringan ponsel
        _bubbleLevel(context),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(
                child: _infoCard(
                  Icons.explore,
                  l10n.t('qiblaBearing'),
                  '${_qiblaBearing!.toStringAsFixed(1)}°',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoCard(
                  Icons.social_distance,
                  l10n.t('qiblaDistance'),
                  '${_distanceKm!.toStringAsFixed(0)} km',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoCard(
                  Icons.my_location,
                  l10n.t('qiblaCoords'),
                  '${_lat!.toStringAsFixed(2)}, ${_lng!.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SirajTheme.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.35)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: SirajTheme.gold, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.t('qiblaTip'),
                    textAlign: TextAlign.justify,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.55,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.78),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bubbleLevel(BuildContext context) {
    final flat = _isFlat;
    final primary = Theme.of(context).colorScheme.primary;
    final dotColor = flat ? primary : Colors.orange;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: flat
              ? primary.withValues(alpha: 0.35)
              : Colors.orange.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dotColor.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dotColor.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(-_tiltX * 12, _tiltY * 12),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dotColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              flat ? l10n.t('qiblaLevelFlat') : l10n.t('qiblaLevelTilt'),
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: flat ? primary : Colors.orange.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SirajTheme.gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
