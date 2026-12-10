import 'dart:math' as math;

/// Koordinat Ka'bah, Masjidil Haram, Makkah.
const double kaabaLatitude = 21.4225;
const double kaabaLongitude = 39.8262;

/// Hitung arah Kiblat (bearing) dari posisi pengguna menuju Ka'bah.
/// Hasil dalam derajat (0-360) dari utara sejati (True North).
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
      math.cos(phi1) *
          math.cos(phi2) *
          math.sin(dLambda / 2) *
          math.sin(dLambda / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return r * c;
}

/// Aproksimasi deklinasi magnetik (derajat, positif = timur, negatif = barat)
/// menggunakan model dipol geomagnetik (kutub magnetik utara ~80.8°N, 72.7°W).
/// Dipakai saat fallback ke magnetometer mentah agar arah kompas mengarah
/// ke Utara Sejati (True North), bukan Utara Magnetik.
double estimateMagneticDeclination(double lat, double lng) {
  const poleLat = 80.8;
  const poleLng = -72.7;
  final phi1 = _toRad(lat);
  final phi2 = _toRad(poleLat);
  final dLon = _toRad(poleLng - lng);
  final y = math.sin(dLon) * math.cos(phi2);
  final x = math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(dLon);
  return _toDeg(math.atan2(y, x));
}

double _toRad(double deg) => deg * math.pi / 180;
double _toDeg(double rad) => rad * 180 / math.pi;
