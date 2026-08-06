class Surah {
  const Surah({
    required this.number,
    required this.nameLatin,
    required this.nameArabic,
    required this.englishName,
    required this.englishTranslation,
    required this.revelationType,
    required this.numberOfAyahs,
  });

  final int number;
  final String nameLatin;
  final String nameArabic;
  final String englishName;
  final String englishTranslation; // arti nama surat
  final String revelationType; // "Mekah"/"Madinah" atau "Meccan"/"Medinan"
  final int numberOfAyahs;

  String get revelationLabel {
    final t = revelationType.toLowerCase();
    return (t.contains('mek') || t.contains('meccan'))
        ? 'Makkiyah'
        : 'Madaniyah';
  }
}

class Ayah {
  const Ayah({
    required this.numberInSurah,
    required this.arabic,
    required this.latin,
    required this.translation,
  });

  final int numberInSurah;
  final String arabic;
  final String latin; // transliterasi Latin (bila tersedia)
  final String translation;
}
