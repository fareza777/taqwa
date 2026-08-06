/// Data panduan Sifat Shalat Nabi ﷺ — disarikan dari kitab
/// "Sifat Shalat Nabi" (Syaikh Muhammad Nashiruddin al-Albani) dan
/// panduan para ulama ahlussunnah, sesuai sabda beliau:
/// "Shalluu kama ra'aytumuuni ushalli" (HR. al-Bukhari).
class PrayerStepRecitation {
  const PrayerStepRecitation({
    required this.label,
    required this.arabic,
    this.latin,
    this.meaning,
  });

  final String label;
  final String arabic;
  final String? latin;
  final String? meaning;
}

class PrayerStep {
  const PrayerStep({
    required this.image,
    required this.title,
    required this.description,
    this.recitations = const [],
  });

  /// Nama file di assets/figures/
  final String image;
  final String title;
  final String description;
  final List<PrayerStepRecitation> recitations;
}

const List<PrayerStep> sifatShalatSteps = [
  PrayerStep(
    image: 'takbir.png',
    title: 'Takbiratul Ihram',
    description:
        'Berdiri menghadap kiblat, mengangkat kedua tangan setinggi telinga '
        'atau bahu dengan telapak menghadap kiblat, lalu bertakbir.',
    recitations: [
      PrayerStepRecitation(
        label: 'Takbir',
        arabic: 'اللَّهُ أَكْبَرُ',
        latin: 'Allāhu akbar',
        meaning: 'Allah Mahabesar.',
      ),
    ],
  ),
  PrayerStep(
    image: 'qiyam.png',
    title: 'Bersedekap & Doa Iftitah',
    description:
        'Meletakkan tangan kanan di atas tangan kiri di atas dada, memandang '
        'tempat sujud, kemudian membaca doa iftitah dan ta\'awudz.',
    recitations: [
      PrayerStepRecitation(
        label: 'Doa Iftitah',
        arabic:
            'اللَّهُ أَكْبَرُ كَبِيرًا، وَالْحَمْدُ لِلَّهِ كَثِيرًا، وَسُبْحَانَ اللَّهِ بُكْرَةً وَأَصِيلًا',
        latin:
            'Allāhu akbar kabīrā, wal-ḥamdu lillāhi katsīrā, wa subḥānallāhi bukrataw wa aṣīlā',
        meaning:
            'Allah Mahabesar, segala puji bagi Allah dengan pujian yang banyak, '
            'dan Mahasuci Allah pagi dan petang.',
      ),
      PrayerStepRecitation(
        label: 'Ta\'awudz',
        arabic: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
        latin: 'A\'ūdzu billāhi minasy-syaithānir-rajīm',
        meaning: 'Aku berlindung kepada Allah dari setan yang terkutuk.',
      ),
    ],
  ),
  PrayerStep(
    image: 'qiyam.png',
    title: 'Membaca Al-Fatihah',
    description:
        'Al-Fatihah wajib dibaca di setiap rakaat: "Tidak sah shalat yang '
        'tidak dibacakan di dalamnya Al-Fatihah" (HR. al-Bukhari & Muslim). '
        'Pada dua rakaat pertama dilanjutkan membaca surat atau beberapa ayat.',
    recitations: [
      PrayerStepRecitation(
        label: 'Basmalah',
        arabic: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
        latin: 'Bismillāhir-raḥmānir-raḥīm',
        meaning: 'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.',
      ),
    ],
  ),
  PrayerStep(
    image: 'ruku.png',
    title: 'Ruku\'',
    description:
        'Meratakan punggung, kepala tidak menunduk maupun mendongak, kedua '
        'tangan memegang lutut dengan jari-jari terbuka, dalam keadaan tenang '
        '(thuma\'ninah).',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan Ruku\' (3x)',
        arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
        latin: 'Subḥāna rabbiyal-\'aẓīm',
        meaning: 'Mahasuci Rabbku Yang Mahaagung.',
      ),
    ],
  ),
  PrayerStep(
    image: 'itidal.png',
    title: 'I\'tidal',
    description:
        'Bangkit dari ruku\' sambil mengangkat kedua tangan sebagaimana '
        'takbiratul ihram, hingga berdiri tegak dan tenang (thuma\'ninah).',
    recitations: [
      PrayerStepRecitation(
        label: 'Saat bangkit',
        arabic: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ',
        latin: 'Sami\'allāhu liman ḥamidah',
        meaning: 'Allah mendengar siapa yang memuji-Nya.',
      ),
      PrayerStepRecitation(
        label: 'Setelah berdiri',
        arabic: 'رَبَّنَا لَكَ الْحَمْدُ',
        latin: 'Rabbanā lakal-ḥamd',
        meaning: 'Wahai Rabb kami, segala puji bagi-Mu.',
      ),
    ],
  ),
  PrayerStep(
    image: 'sujud.png',
    title: 'Sujud',
    description:
        'Tujuh anggota badan menempel di tanah: dahi dan hidung, dua telapak '
        'tangan, dua lutut, dan dua ujung kaki. Kedua lengan diangkat tidak '
        'menempel ke tanah, jari-jari kaki menghadap kiblat.',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan Sujud (3x)',
        arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَى',
        latin: 'Subḥāna rabbiyal-a\'lā',
        meaning: 'Mahasuci Rabbku Yang Mahatinggi.',
      ),
    ],
  ),
  PrayerStep(
    image: 'julus.png',
    title: 'Duduk di Antara Dua Sujud',
    description:
        'Duduk iftirasy: kaki kiri diduduki, punggung kaki kanan ditegakkan, '
        'kedua tangan di atas paha, dalam keadaan tenang (thuma\'ninah).',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan',
        arabic: 'رَبِّ اغْفِرْ لِي وَارْحَمْنِي وَاجْبُرْنِي وَارْزُقْنِي وَاهْدِنِي وَعَافِنِي',
        latin:
            'Rabbighfir lī warḥamnī wajburnī warzuqnī wahdinī wa \'āfinī',
        meaning:
            'Ya Rabb, ampunilah aku, rahmatilah aku, perbaiki keadaanku, '
            'beri aku rezeki, petunjuk, dan kesehatan.',
      ),
    ],
  ),
  PrayerStep(
    image: 'tashahhud.png',
    title: 'Tasyahhud Awal',
    description:
        'Duduk iftirasy pada rakaat kedua, menggenggam jari tangan kanan dan '
        'mengacungkan telunjuk sambil memandangnya, lalu membaca tahiyyat.',
    recitations: [
      PrayerStepRecitation(
        label: 'Tahiyyat',
        arabic:
            'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
        latin:
            'At-taḥiyyātu lillāhi waṣ-ṣalawātu waṭ-ṭayyibāt. As-salāmu \'alaika ayyuhan-nabiyyu wa raḥmatullāhi wa barakātuh. As-salāmu \'alainā wa \'alā \'ibādillāhiṣ-ṣāliḥīn. Asyhadu allā ilāha illallāh, wa asyhadu anna Muḥammadan \'abduhū wa rasūluh',
        meaning:
            'Segala penghormatan, shalawat, dan kebaikan bagi Allah. Semoga '
            'keselamatan, rahmat, dan berkah Allah atasmu wahai Nabi. Semoga '
            'keselamatan atas kami dan hamba-hamba Allah yang saleh. Aku '
            'bersaksi tiada ilah selain Allah, dan Muhammad adalah hamba serta '
            'utusan-Nya.',
      ),
    ],
  ),
  PrayerStep(
    image: 'tashahhud.png',
    title: 'Tasyahhud Akhir & Shalawat',
    description:
        'Pada duduk terakhir, membaca tahiyyat dilanjutkan shalawat '
        'Ibrahimiyah, kemudian berdoa meminta perlindungan dari empat perkara '
        'sebelum salam.',
    recitations: [
      PrayerStepRecitation(
        label: 'Shalawat Ibrahimiyah',
        arabic:
            'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ. اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
        latin:
            'Allāhumma ṣalli \'alā Muḥammadiw wa \'alā āli Muḥammad, kamā ṣallaita \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka ḥamīdum majīd. Allāhumma bārik \'alā Muḥammadiw wa \'alā āli Muḥammad, kamā bārakta \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka ḥamīdum majīd',
        meaning:
            'Ya Allah, limpahkan shalawat dan berkah kepada Muhammad dan '
            'keluarganya, sebagaimana Engkau melimpahkannya kepada Ibrahim '
            'dan keluarganya. Sungguh Engkau Maha Terpuji, Maha Mulia.',
      ),
    ],
  ),
  PrayerStep(
    image: 'salam.png',
    title: 'Salam',
    description:
        'Menoleh ke kanan hingga pipi kanan terlihat dari belakang, kemudian '
        'ke kiri, masing-masing mengucapkan salam.',
    recitations: [
      PrayerStepRecitation(
        label: 'Salam',
        arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        latin: 'As-salāmu \'alaikum wa raḥmatullāh',
        meaning: 'Semoga keselamatan dan rahmat Allah atasmu.',
      ),
    ],
  ),
];
