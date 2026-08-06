import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/surah.dart';
import 'local_cache.dart';

/// Sumber data Al-Quran dengan dua penyedia agar andal:
///  1. EQuran.id  — teks Arab + Latin + terjemah Kemenag (utama)
///  2. AlQuran Cloud — cadangan bila sumber utama gagal/timeout.
/// Semua hasil di-cache; saat offline, data cache terakhir dipakai dan
/// ditandai lewat [fromCache] = true.
class QuranService {
  static const String _equran = 'https://equran.id/api/v2';
  static const String _cloud = 'https://api.alquran.cloud/v1';
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'TaqwaApp/1.4 (Flutter Android)',
  };

  Future<({List<Surah> items, bool fromCache})> getSurahList() async {
    try {
      final list = await _listFromEQuran();
      await LocalCache.write('surah_list', list.map(_surahToJson).toList());
      return (items: list, fromCache: false);
    } catch (_) {
      try {
        final list = await _listFromCloud();
        await LocalCache.write(
            'surah_list', list.map(_surahToJson).toList());
        return (items: list, fromCache: false);
      } catch (_) {
        final cached = await LocalCache.read('surah_list');
        if (cached is List) {
          return (
            items: cached
                .map((e) => _surahFromJson(e as Map<String, dynamic>))
                .toList(),
            fromCache: true,
          );
        }
        throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
      }
    }
  }

  Future<({List<Ayah> items, bool fromCache})> getAyahs(
      int surahNumber) async {
    try {
      final list = await _ayahsFromEQuran(surahNumber);
      await LocalCache.write(
          'ayahs_$surahNumber', list.map(_ayahToJson).toList());
      return (items: list, fromCache: false);
    } catch (_) {
      try {
        final list = await _ayahsFromCloud(surahNumber);
        await LocalCache.write(
            'ayahs_$surahNumber', list.map(_ayahToJson).toList());
        return (items: list, fromCache: false);
      } catch (_) {
        final cached = await LocalCache.read('ayahs_$surahNumber');
        if (cached is List) {
          return (
            items: cached
                .map((e) => _ayahFromJson(e as Map<String, dynamic>))
                .toList(),
            fromCache: true,
          );
        }
        throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
      }
    }
  }

  /// Tafsir per ayat (Tafsir Wajiz Kemenag RI, yang disusun merujuk
  /// tafsir klasik seperti ath-Thabari, Ibn Katsir, dan al-Baghawi).
  Future<({Map<int, String> items, bool fromCache})> getTafsir(
      int surahNumber) async {
    try {
      final res = await http
          .get(Uri.parse('$_equran/tafsir/$surahNumber'), headers: _headers)
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) {
        throw Exception('Tafsir gagal (${res.statusCode})');
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final list = body['data']['tafsir'] as List<dynamic>;
      final map = {
        for (final e in list)
          (e['ayat'] as num).toInt(): (e['teks'] ?? '').toString(),
      };
      await LocalCache.write('tafsir_$surahNumber',
          map.map((k, v) => MapEntry(k.toString(), v)));
      return (items: map, fromCache: false);
    } catch (_) {
      final cached = await LocalCache.read('tafsir_$surahNumber');
      if (cached is Map<String, dynamic>) {
        return (
          items: cached.map((k, v) => MapEntry(int.parse(k), v.toString())),
          fromCache: true,
        );
      }
      throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
    }
  }

  // ---------------------------------------------------------------- EQuran
  Future<List<Surah>> _listFromEQuran() async {
    final res = await http
        .get(Uri.parse('$_equran/surat'), headers: _headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('EQuran list gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => Surah(
              number: (e['nomor'] as num).toInt(),
              nameLatin: (e['namaLatin'] ?? '').toString(),
              nameArabic: (e['nama'] ?? '').toString(),
              englishName: (e['namaLatin'] ?? '').toString(),
              englishTranslation: (e['arti'] ?? '').toString(),
              revelationType: (e['tempatTurun'] ?? 'Mekah').toString(),
              numberOfAyahs: (e['jumlahAyat'] as num).toInt(),
            ))
        .toList();
  }

  Future<List<Ayah>> _ayahsFromEQuran(int surahNumber) async {
    final res = await http
        .get(Uri.parse('$_equran/surat/$surahNumber'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      throw Exception('EQuran ayat gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as Map<String, dynamic>;
    final ayat = data['ayat'] as List<dynamic>;
    return ayat
        .map((e) => Ayah(
              numberInSurah: (e['nomorAyat'] as num).toInt(),
              arabic: (e['teksArab'] ?? '').toString(),
              latin: (e['teksLatin'] ?? '').toString().trim(),
              translation: (e['teksIndonesia'] ?? '').toString(),
            ))
        .toList();
  }

  // ------------------------------------------------------------- Cloud API
  Future<List<Surah>> _listFromCloud() async {
    final res = await http
        .get(Uri.parse('$_cloud/surah'), headers: _headers)
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Cloud list gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data'] as List<dynamic>;
    return list
        .map((e) => Surah(
              number: (e['number'] as num).toInt(),
              nameLatin: (e['englishName'] ?? '').toString(),
              nameArabic: (e['name'] ?? '').toString(),
              englishName: (e['englishName'] ?? '').toString(),
              englishTranslation:
                  (e['englishNameTranslation'] ?? '').toString(),
              revelationType: (e['revelationType'] ?? 'Meccan').toString(),
              numberOfAyahs: (e['numberOfAyahs'] as num).toInt(),
            ))
        .toList();
  }

  Future<List<Ayah>> _ayahsFromCloud(int surahNumber) async {
    final res = await http
        .get(
          Uri.parse(
              '$_cloud/surah/$surahNumber/editions/quran-uthmani,id.indonesian'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      throw Exception('Cloud ayat gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final data = body['data'] as List<dynamic>;
    final arab = data[0]['ayahs'] as List<dynamic>;
    final indo = data[1]['ayahs'] as List<dynamic>;
    return List.generate(
      arab.length,
      (i) => Ayah(
        numberInSurah: (arab[i]['numberInSurah'] as num).toInt(),
        arabic:
            (arab[i]['text'] ?? '').toString().replaceAll('﻿', '').trim(),
        latin: '',
        translation:
            i < indo.length ? (indo[i]['text'] ?? '').toString() : '',
      ),
    );
  }

  // -------------------------------------------------------------- (de)serial
  Map<String, dynamic> _surahToJson(Surah s) => {
        'number': s.number,
        'nameLatin': s.nameLatin,
        'nameArabic': s.nameArabic,
        'englishName': s.englishName,
        'englishTranslation': s.englishTranslation,
        'revelationType': s.revelationType,
        'numberOfAyahs': s.numberOfAyahs,
      };

  Surah _surahFromJson(Map<String, dynamic> e) => Surah(
        number: (e['number'] as num).toInt(),
        nameLatin: (e['nameLatin'] ?? '').toString(),
        nameArabic: (e['nameArabic'] ?? '').toString(),
        englishName: (e['englishName'] ?? '').toString(),
        englishTranslation: (e['englishTranslation'] ?? '').toString(),
        revelationType: (e['revelationType'] ?? 'Mekah').toString(),
        numberOfAyahs: (e['numberOfAyahs'] as num).toInt(),
      );

  Map<String, dynamic> _ayahToJson(Ayah a) => {
        'numberInSurah': a.numberInSurah,
        'arabic': a.arabic,
        'latin': a.latin,
        'translation': a.translation,
      };

  Ayah _ayahFromJson(Map<String, dynamic> e) => Ayah(
        numberInSurah: (e['numberInSurah'] as num).toInt(),
        arabic: (e['arabic'] ?? '').toString(),
        latin: (e['latin'] ?? '').toString(),
        translation: (e['translation'] ?? '').toString(),
      );
}
