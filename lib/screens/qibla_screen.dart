import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:geolocator/geolocator.dart';
import '../app_theme.dart';
import '../l10n/app_strings.dart';
import '../services/location_service.dart';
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
  Position? _position;
  double? _qiblaBearing;
  double? _distanceKm;
  double _heading = 0;
  bool _hasHeading = false;
  bool _loading = true;
  String? _status;
  StreamSubscription<CompassEvent>? _compassSub;
  StreamSubscription<MagnetometerEvent>? _magSub;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _magSub?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    await _detectLocation();
    _listenCompass();
  }

  Future<void> _detectLocation() async {
    setState(() {
      _loading = true;
      _status = 'Mengambil lokasi GPS...';
    });
    final pos = await _locationService.getCurrentLocation();
    if (pos == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _status = 'Izin lokasi diperlukan untuk arah Kiblat yang akurat.';
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _position = pos;
        _qiblaBearing = calculateQiblaBearing(pos.latitude, pos.longitude);
        _distanceKm = distanceToKaaba(pos.latitude, pos.longitude);
        _loading = false;
        _status = null;
      });
    }
  }

  void _listenCompass() {
    final events = FlutterCompass.events;
    if (events != null) {
      // Sumber utama: sensor kompas perangkat (gabungan rotation vector +
      // magnetometer) — jauh lebih akurat daripada magnetometer mentah.
      _compassSub = events.listen((event) {
        final h = event.heading;
        if (h == null || !mounted) return;
        _smooth(h);
      });
    } else {
      // Cadangan: magnetometer mentah bila sensor kompas tidak tersedia.
      _magSub = magnetometerEventStream().listen((event) {
        if (!mounted) return;
        final raw =
            (math.atan2(event.y, event.x) * 180 / math.pi + 360) % 360;
        _smooth(raw);
      });
    }
  }

  /// Low-pass filter agar gerakan dial halus (menangani lonjakan 0/360).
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

  /// Getaran lembut tepat saat ponsel sejajar dengan arah kiblat.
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
        const SizedBox(height: 16),
        if (_loading)
          Padding(
            padding: const EdgeInsets.all(60),
            child: Center(
              child: CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary, strokeWidth: 3),
            ),
          )
        else if (_qiblaBearing == null)
          _permissionPrompt()
        else
          _compassView(),
        const SizedBox(height: 30),
      ],
    );
  }

  Widget _permissionPrompt() {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          const Icon(Icons.location_disabled, size: 52, color: SirajTheme.gold),
          const SizedBox(height: 16),
          Text(
            _status ?? 'Izin lokasi diperlukan.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _detectLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Aktifkan Lokasi'),
          ),
        ],
      ),
    );
  }

  Widget _compassView() {
    return Column(
      children: [
        Center(
          child: QiblaCompass(
            heading: _heading,
            qiblaBearing: _qiblaBearing!,
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              Expanded(
                child: _infoCard(
                  Icons.explore,
                  'Bearing',
                  '${_qiblaBearing!.toStringAsFixed(1)}°',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoCard(
                  Icons.social_distance,
                  'Jarak Ka\'bah',
                  '${_distanceKm!.toStringAsFixed(0)} km',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoCard(
                  Icons.my_location,
                  'Lokasi',
                  '${_position!.latitude.toStringAsFixed(2)}, ${_position!.longitude.toStringAsFixed(2)}',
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
                    'Letakkan ponsel di permukaan datar. Jika jarum tidak stabil, '
                    'kalibrasi kompas dengan menggerakkan ponsel membentuk angka 8.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.75),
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
              fontSize: 12.5,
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
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
