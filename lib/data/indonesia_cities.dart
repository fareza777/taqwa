/// Kota-kota utama Indonesia beserta koordinat untuk perhitungan waktu shalat.
/// [myQuranId] adalah ID kota pada API myQuran yang menyajikan jadwal resmi
/// Kementerian Agama RI (sama dengan jadwal di bimasislam.kemenag.go.id).
class IndonesiaCity {
  const IndonesiaCity({
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.timezoneOffset, // UTC offset (WIB=7, WITA=8, WIT=9)
    required this.myQuranId,
  });

  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final int timezoneOffset;
  final String myQuranId;

  String get label => '$name, $province';
}

/// Default dipilih Jakarta (WIB).
const IndonesiaCity defaultCity = jakarta;

const IndonesiaCity jakarta = IndonesiaCity(
  name: 'Jakarta',
  province: 'DKI Jakarta',
  latitude: -6.2088,
  longitude: 106.8456,
  timezoneOffset: 7,
  myQuranId: '1301',
);

const List<IndonesiaCity> indonesiaCities = [
  // WIB (UTC+7)
  IndonesiaCity(name: 'Jakarta', province: 'DKI Jakarta', latitude: -6.2088, longitude: 106.8456, timezoneOffset: 7, myQuranId: '1301'),
  IndonesiaCity(name: 'Bandung', province: 'Jawa Barat', latitude: -6.9175, longitude: 107.6191, timezoneOffset: 7, myQuranId: '1219'),
  IndonesiaCity(name: 'Semarang', province: 'Jawa Tengah', latitude: -6.9667, longitude: 110.4167, timezoneOffset: 7, myQuranId: '1433'),
  IndonesiaCity(name: 'Yogyakarta', province: 'DI Yogyakarta', latitude: -7.7956, longitude: 110.3695, timezoneOffset: 7, myQuranId: '1505'),
  IndonesiaCity(name: 'Surabaya', province: 'Jawa Timur', latitude: -7.2575, longitude: 112.7521, timezoneOffset: 7, myQuranId: '1638'),
  IndonesiaCity(name: 'Medan', province: 'Sumatera Utara', latitude: 3.5952, longitude: 98.6722, timezoneOffset: 7, myQuranId: '0228'),
  IndonesiaCity(name: 'Padang', province: 'Sumatera Barat', latitude: -0.9471, longitude: 100.4172, timezoneOffset: 7, myQuranId: '0314'),
  IndonesiaCity(name: 'Palembang', province: 'Sumatera Selatan', latitude: -2.9761, longitude: 104.7754, timezoneOffset: 7, myQuranId: '0816'),
  IndonesiaCity(name: 'Pekanbaru', province: 'Riau', latitude: 0.5071, longitude: 101.4478, timezoneOffset: 7, myQuranId: '0412'),
  IndonesiaCity(name: 'Jambi', province: 'Jambi', latitude: -1.6101, longitude: 103.6131, timezoneOffset: 7, myQuranId: '0610'),
  IndonesiaCity(name: 'Bengkulu', province: 'Bengkulu', latitude: -3.8004, longitude: 102.2655, timezoneOffset: 7, myQuranId: '0710'),
  IndonesiaCity(name: 'Bandar Lampung', province: 'Lampung', latitude: -5.4500, longitude: 105.2667, timezoneOffset: 7, myQuranId: '1014'),
  IndonesiaCity(name: 'Pontianak', province: 'Kalimantan Barat', latitude: -0.0263, longitude: 109.3425, timezoneOffset: 7, myQuranId: '2013'),
  IndonesiaCity(name: 'Banjarmasin', province: 'Kalimantan Selatan', latitude: -3.3186, longitude: 114.5945, timezoneOffset: 8, myQuranId: '2113'),
  IndonesiaCity(name: 'Samarinda', province: 'Kalimantan Timur', latitude: -0.5022, longitude: 117.1536, timezoneOffset: 8, myQuranId: '2310'),
  IndonesiaCity(name: 'Tanjungpinang', province: 'Kepulauan Riau', latitude: 0.9167, longitude: 104.4500, timezoneOffset: 7, myQuranId: '0507'),
  // WITA (UTC+8)
  IndonesiaCity(name: 'Denpasar', province: 'Bali', latitude: -8.6705, longitude: 115.2126, timezoneOffset: 8, myQuranId: '1709'),
  IndonesiaCity(name: 'Mataram', province: 'Nusa Tenggara Barat', latitude: -8.5833, longitude: 116.1167, timezoneOffset: 8, myQuranId: '1810'),
  IndonesiaCity(name: 'Kupang', province: 'Nusa Tenggara Timur', latitude: -10.1772, longitude: 123.6070, timezoneOffset: 8, myQuranId: '1922'),
  IndonesiaCity(name: 'Makassar', province: 'Sulawesi Selatan', latitude: -5.1477, longitude: 119.4327, timezoneOffset: 8, myQuranId: '2622'),
  IndonesiaCity(name: 'Manado', province: 'Sulawesi Utara', latitude: 1.4931, longitude: 124.8416, timezoneOffset: 8, myQuranId: '2914'),
  IndonesiaCity(name: 'Palu', province: 'Sulawesi Tengah', latitude: -0.8914, longitude: 119.8707, timezoneOffset: 8, myQuranId: '2813'),
  IndonesiaCity(name: 'Kendari', province: 'Sulawesi Tenggara', latitude: -3.9985, longitude: 122.5130, timezoneOffset: 8, myQuranId: '2717'),
  IndonesiaCity(name: 'Gorontalo', province: 'Gorontalo', latitude: 0.5435, longitude: 123.0568, timezoneOffset: 8, myQuranId: '2506'),
  IndonesiaCity(name: 'Mamuju', province: 'Sulawesi Barat', latitude: -2.6783, longitude: 118.8885, timezoneOffset: 8, myQuranId: '3003'),
  // WIT (UTC+9)
  IndonesiaCity(name: 'Ambon', province: 'Maluku', latitude: -3.6954, longitude: 128.1814, timezoneOffset: 9, myQuranId: '3110'),
  IndonesiaCity(name: 'Manokwari', province: 'Papua Barat', latitude: -0.8615, longitude: 134.0632, timezoneOffset: 9, myQuranId: '3403'),
  IndonesiaCity(name: 'Jayapura', province: 'Papua', latitude: -2.5916, longitude: 140.6690, timezoneOffset: 9, myQuranId: '3329'),
  IndonesiaCity(name: 'Sorong', province: 'Papua Barat Daya', latitude: -0.8762, longitude: 131.2550, timezoneOffset: 9, myQuranId: '3413'),
  IndonesiaCity(name: 'Ternate', province: 'Maluku Utara', latitude: 0.7833, longitude: 127.3667, timezoneOffset: 9, myQuranId: '3209'),
];
