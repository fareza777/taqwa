import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/surah.dart';
import 'app_database.dart';

/// Pilihan sumber tafsir yang merujuk ulama Ahlussunnah / Manhaj Salaf.
enum TafsirSource {
  wajiz(
    id: 'wajiz',
    label: 'Tafsir Wajiz (ID)',
    attribution:
        'Tafsir Wajiz Kemenag RI — merujuk tafsir klasik ath-Thabari, Ibnu Katsir & al-Baghawi.',
  ),
  ibnKathir(
    id: 'ibn_kathir',
    label: 'Ibnu Katsir (EN)',
    attribution:
        'Mukhtashar Tafsir al-Qur\'an al-\'Azhim — Al-Imam Ibnu Katsir rahimahullah.',
  ),
  sadi(
    id: 'sadi',
    label: 'Tafsir as-Sa\'di (AR)',
    attribution:
        'Taisir al-Karim ar-Rahman fi Tafsir Kalam al-Mannan — Syaikh \'Abdurrahman bin Nashir as-Sa\'di rahimahullah.',
  );

  const TafsirSource({
    required this.id,
    required this.label,
    required this.attribution,
  });

  final String id;
  final String label;
  final String attribution;
}

class AyahSearchResult {
  const AyahSearchResult({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.arabic,
    required this.translation,
  });

  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String arabic;
  final String translation;
}

/// Sumber data Al-Qur'an dengan penyimpanan SQLite lokal (menggantikan
/// SharedPreferences agar startup selalu cepat & mendukung pencarian ayat).
class QuranService {
  static const String _equran = 'https://equran.id/api/v2';
  static const String _cloud = 'https://api.alquran.cloud/v1';
  static const String _quranCom = 'https://api.quran.com/api/v4';
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'TaqwaApp/2.0 (Flutter Android)',
  };

  Future<({List<Surah> items, bool fromCache})> getSurahList() async {
    // 1. Cek SQLite lokal terlebih dahulu (instan 0 ms bila sudah tersimpan).
    final local = await AppDatabase.instance.getSurahs();
    if (local.length == 114) {
      return (
        items: local.map(_surahFromRow).toList(),
        fromCache: false,
      );
    }

    try {
      final list = await _listFromEQuran();
      await AppDatabase.instance
          .saveSurahs(list.map(_surahToRow).toList(growable: false));
      return (items: list, fromCache: false);
    } catch (_) {
      try {
        final list = await _listFromCloud();
        await AppDatabase.instance
            .saveSurahs(list.map(_surahToRow).toList(growable: false));
        return (items: list, fromCache: false);
      } catch (_) {
        if (local.isNotEmpty) {
          return (items: local.map(_surahFromRow).toList(), fromCache: true);
        }
        throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
      }
    }
  }

  Future<({List<Ayah> items, bool fromCache})> getAyahs(
      int surahNumber) async {
    // Cek SQLite lokal dahulu agar surah yang pernah dibuka tampil 0 ms offline.
    final local = await AppDatabase.instance.getAyahs(surahNumber);
    if (local.isNotEmpty) {
      return (items: local.map(_ayahFromRow).toList(), fromCache: false);
    }

    try {
      final list = await _ayahsFromEQuran(surahNumber);
      await AppDatabase.instance.saveAyahs(
        surahNumber,
        list.map((a) => _ayahToRow(surahNumber, a)).toList(growable: false),
      );
      return (items: list, fromCache: false);
    } catch (_) {
      try {
        final list = await _ayahsFromCloud(surahNumber);
        await AppDatabase.instance.saveAyahs(
          surahNumber,
          list.map((a) => _ayahToRow(surahNumber, a)).toList(growable: false),
        );
        return (items: list, fromCache: false);
      } catch (_) {
        throw Exception('Tidak ada koneksi & belum ada data tersimpan.');
      }
    }
  }

  /// Pencarian kata kunci pada seluruh ayat yang tersimpan di SQLite lokal.
  Future<List<AyahSearchResult>> searchAyahs(String query) async {
    final rows = await AppDatabase.instance.searchAyahs(query);
    return rows
        .map((r) => AyahSearchResult(
              surahNumber: r['surah_number'] as int,
              ayahNumber: r['ayah_number'] as int,
              surahName: (r['name_latin'] as String?) ??
                  'Surah ${r['surah_number']}',
              arabic: (r['arabic'] as String?) ?? '',
              translation: (r['translation'] as String?) ?? '',
            ))
        .toList(growable: false);
  }

  /// Mengambil tafsir sesuai sumber pilihan (Wajiz ID, Ibnu Katsir EN, As-Sa'di AR).
  Future<({Map<int, String> items, bool fromCache})> getTafsir(
    int surahNumber, {
    TafsirSource source = TafsirSource.wajiz,
  }) async {
    final cached = await AppDatabase.instance.getTafsirs(surahNumber, source.id);
    if (cached.isNotEmpty) {
      return (items: cached, fromCache: true);
    }

    final Map<int, String> fetched;
    switch (source) {
      case TafsirSource.wajiz:
        fetched = await _tafsirWajiz(surahNumber);
        break;
      case TafsirSource.ibnKathir:
        fetched = await _tafsirFromQuranCom(surahNumber, 169);
        break;
      case TafsirSource.sadi:
        fetched = await _tafsirFromQuranCom(surahNumber, 91);
        break;
    }

    if (fetched.isNotEmpty) {
      await AppDatabase.instance.saveTafsirs(surahNumber, source.id, fetched);
    }
    return (items: fetched, fromCache: false);
  }

  // ----------------------------------------------------------------- Tafsir APIs
  Future<Map<int, String>> _tafsirWajiz(int surahNumber) async {
    final res = await http
        .get(Uri.parse('$_equran/tafsir/$surahNumber'), headers: _headers)
        .timeout(const Duration(seconds: 25));
    if (res.statusCode != 200) {
      throw Exception('Tafsir gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = body['data']['tafsir'] as List<dynamic>;
    return {
      for (final e in list)
        (e['ayat'] as num).toInt(): (e['teks'] ?? '').toString().trim(),
    };
  }

  Future<Map<int, String>> _tafsirFromQuranCom(
      int surahNumber, int tafsirId) async {
    final res = await http
        .get(
          Uri.parse(
              '$_quranCom/tafsirs/$tafsirId/by_chapter/$surahNumber?per_page=300'),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 25));
    if (res.statusCode != 200) {
      throw Exception('Tafsir Quran.com gagal (${res.statusCode})');
    }
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (body['tafsirs'] as List<dynamic>?) ?? const [];
    final out = <int, String>{};
    for (final e in list) {
      final key = (e['verse_key'] ?? '').toString();
      final parts = key.split(':');
      if (parts.length == 2) {
        final ayah = int.tryParse(parts[1]);
        if (ayah != null) {
          out[ayah] = _stripHtml((e['text'] ?? '').toString());
        }
      }
    }
    return out;
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  // ------------------------------------------------------------------ EQuran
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

  // --------------------------------------------------------------- Cloud API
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
            (arab[i]['text'] ?? '').toString().replaceAll('\uFEFF', '').trim(),
        latin: '',
        translation:
            i < indo.length ? (indo[i]['text'] ?? '').toString() : '',
      ),
    );
  }

  // ----------------------------------------------------------------- Mapping
  Map<String, Object?> _surahToRow(Surah s) => {
        'number': s.number,
        'name_latin': s.nameLatin,
        'name_arabic': s.nameArabic,
        'english_name': s.englishName,
        'translation': s.englishTranslation,
        'revelation_type': s.revelationType,
        'ayah_count': s.numberOfAyahs,
      };

  Surah _surahFromRow(Map<String, Object?> r) => Surah(
        number: r['number'] as int,
        nameLatin: (r['name_latin'] as String?) ?? '',
        nameArabic: (r['name_arabic'] as String?) ?? '',
        englishName: (r['english_name'] as String?) ?? '',
        englishTranslation: (r['translation'] as String?) ?? '',
        revelationType: (r['revelation_type'] as String?) ?? 'Mekah',
        numberOfAyahs: (r['ayah_count'] as int?) ?? 0,
      );

  Map<String, Object?> _ayahToRow(int surahNumber, Ayah a) => {
        'surah_number': surahNumber,
        'ayah_number': a.numberInSurah,
        'arabic': a.arabic,
        'latin': a.latin,
        'translation': a.translation,
      };

  Ayah _ayahFromRow(Map<String, Object?> r) => Ayah(
        numberInSurah: r['ayah_number'] as int,
        arabic: (r['arabic'] as String?) ?? '',
        latin: (r['latin'] as String?) ?? '',
        translation: (r['translation'] as String?) ?? '',
      );
}
