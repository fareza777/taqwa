import 'dart:math' as math;

/// Koordinat Ka'bah, Masjidil Haram, Makkah.
const double kaabaLatitude = 21.4225;
const double kaabaLongitude = 39.8262;

/// Hitung arah Kiblat (bearing) dari posisi pengguna menuju Ka'bah.
/// Hasil dalam derajat (0-360) dari utara sejati.
double calculateQiblaBearing(double lat, double lng) {
  final phi1 = _toRad(lat);
  final phi2 = _toRad(kaabaLatitude);
  final deltaLambda = _toRad(kaabaLongitude - lng);

  final y = math.sin(deltaLambda);
  final x = math.cos(phi1) * math.tan(phi2) -
      math.sin(phi1) * math.cos(deltaLambda);
  final theta = math.atan2(y, x);
  final bearing = (_toDeg(theta) + 360) % 360;
  return bearing;
}

/// Jarak lurus (great-circle) dalam km dari posisi pengguna ke Ka'bah.
double distanceToKaaba(double lat, double lng) {
  const r = 6371.0; // km
  final phi1 = _toRad(lat);
  final phi2 = _toRad(kaabaLatitude);
  final dPhi = _toRad(kaabaLatitude - lat);
  final dLambda = _toRad(kaabaLongitude - lng);
  final a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(phi1) * math.cos(phi2) * math.sin(dLambda / 2) * math.sin(dLambda / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return r * c;
}

double _toRad(double deg) => deg * math.pi / 180;
double _toDeg(double rad) => rad * 180 / math.pi;
