import 'package:flutter_test/flutter_test.dart';
import 'package:taqwa/data/dhikr_data.dart';
import 'package:taqwa/data/dua_data.dart';
import 'package:taqwa/data/islamic_events.dart';
import 'package:taqwa/data/quran_meta.dart';
import 'package:taqwa/data/sifat_shalat_data.dart';
import 'package:taqwa/utils/hijri_util.dart';
import 'package:taqwa/utils/prayer_calc.dart';
import 'package:taqwa/utils/qibla_calc.dart';

void main() {
  group('Offline Astronomical Prayer Calculator', () {
    test('calculates valid ordered Kemenag RI prayer times for Jakarta', () {
      final date = DateTime(2026, 6, 15);
      final s = PrayerCalculator.calculate(
        latitude: -6.2088,
        longitude: 106.8456,
        timezoneOffsetHours: 7,
        date: date,
        method: PrayerCalcMethod.kemenag,
      );

      expect(s.imsak.isBefore(s.fajr), isTrue);
      expect(s.fajr.isBefore(s.sunrise), isTrue);
      expect(s.sunrise.isBefore(s.dhuha), isTrue);
      expect(s.dhuha.isBefore(s.dhuhr), isTrue);
      expect(s.dhuhr.isBefore(s.asr), isTrue);
      expect(s.asr.isBefore(s.maghrib), isTrue);
      expect(s.maghrib.isBefore(s.isha), isTrue);

      // Kewajaran waktu Jakarta di bulan Juni (WIB).
      expect(s.fajr.hour, inInclusiveRange(4, 5));
      expect(s.dhuhr.hour, inInclusiveRange(11, 12));
      expect(s.maghrib.hour, inInclusiveRange(17, 18));
      expect(s.isha.hour, inInclusiveRange(18, 19));

      // Sepertiga malam terakhir & 3 waktu terlarang.
      expect(s.lastThirdNight.isAfter(s.maghrib), isTrue);
      expect(s.forbiddenWindows.length, 3);
    });

    test('supports Umm al-Qura calculation method for Makkah', () {
      final date = DateTime(2026, 3, 20);
      final s = PrayerCalculator.calculate(
        latitude: 21.4225,
        longitude: 39.8262,
        timezoneOffsetHours: 3,
        date: date,
        method: PrayerCalcMethod.ummAlQura,
      );
      // Umm al-Qura: Isha tepat 90 menit setelah Maghrib.
      expect(s.isha.difference(s.maghrib).inMinutes, 90);
    });
  });

  group('Manhaj Salaf Content & Calendar Verification', () {
    test('calendar excludes non-syar\'i celebrations across an entire year', () {
      final bannedKeywords = [
        'maulid',
        'isra',
        'nisfu',
        'nuzulul',
        'tahun baru',
        'tarwiyah',
      ];
      final start = DateTime(2026, 1, 1);
      for (var i = 0; i < 366; i++) {
        final d = start.add(Duration(days: i));
        final events = IslamicEvents.forDate(d);
        for (final e in events) {
          final lower = e.name.toLowerCase();
          for (final bad in bannedKeywords) {
            expect(lower.contains(bad), isFalse,
                reason: 'Found non-Salafi event "${e.name}" on $d');
          }
        }
      }
    });

    test('dhikr covers 5 authentic categories without weak Ashbahtu Usyhiduka', () {
      expect(dhikrData.length, 5);
      for (final cat in dhikrData) {
        expect(cat.items, isNotEmpty);
        for (final item in cat.items) {
          expect(item.arabic.trim(), isNotEmpty);
          expect(item.source.trim(), isNotEmpty);
          expect(item.title.toLowerCase().contains('persaksian'), isFalse);
        }
      }
    });

    test('dua data uses authentic eating & home duas and complete Qunut Witir', () {
      final beforeEat = duaData.firstWhere((d) => d.title == 'Doa Sebelum Makan');
      expect(beforeEat.arabic, 'بِسْمِ اللَّهِ');

      final qunut = duaData.firstWhere((d) => d.title.contains('Qunut Witir'));
      expect(qunut.arabic.contains('تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ'), isTrue);
    });

    test('Sifat Shalat Nabi includes protection from 4 things before salam', () {
      final lastTashahhud = sifatShalatSteps
          .firstWhere((s) => s.title.contains('Tasyahhud Akhir'));
      expect(lastTashahhud.description.toLowerCase().contains('tawarruk'), isTrue);
      expect(
        lastTashahhud.recitations
            .any((r) => r.arabic.contains('عَذَابِ جَهَنَّمَ')),
        isTrue,
      );
    });
  });

  group('Qibla, Hijri & Quran Meta Utilities', () {
    test('Qibla bearing & distance from Jakarta are accurate', () {
      final bearing = calculateQiblaBearing(-6.2088, 106.8456);
      final km = distanceToKaaba(-6.2088, 106.8456);
      final decl = estimateMagneticDeclination(-6.2088, 106.8456);
      expect(bearing, closeTo(295.15, 0.5));
      expect(km, closeTo(7920, 50));
      expect(decl.abs(), lessThan(25));
    });

    test('Hijri offset shifts date cleanly', () {
      final d = DateTime(2026, 5, 10);
      final base = hijriOf(d, overrideOffset: 0);
      final plusOne = hijriOf(d, overrideOffset: 1);
      expect(base.label, isNot(equals(plusOne.label)));
    });

    test('Quran metadata has 30 Juz and 15 Ayat Sajdah', () {
      expect(quranJuzList.length, 30);
      expect(sajdahAyahs.length, 15);
      expect(isSajdahAyah(32, 15), isTrue);
      expect(isSajdahAyah(1, 1), isFalse);
      expect(qariOptions.length, greaterThanOrEqualTo(5));
    });
  });
}
