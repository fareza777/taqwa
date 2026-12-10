/// Data panduan Sifat Shalat Nabi ﷺ — disarikan dari kitab
/// "Sifat Shalat Nabi ﷺ" karya Syaikh Muhammad Nashiruddin al-Albani
/// dan panduan ulama Ahlussunnah wal Jama'ah, sesuai sabda beliau:
/// "Shalluu kama ra'aytumuuni ushalli" (HR. al-Bukhari no. 631).
class PrayerStepRecitation {
  const PrayerStepRecitation({
    required this.label,
    required this.arabic,
    this.latin,
    this.meaning,
    this.source,
  });

  final String label;
  final String arabic;
  final String? latin;
  final String? meaning;
  final String? source;
}

class PrayerStep {
  const PrayerStep({
    required this.image,
    required this.title,
    required this.ruling,
    required this.description,
    this.dalil,
    this.recitations = const [],
  });

  /// Nama file di assets/figures/ (siluet tanpa detail wajah).
  final String image;
  final String title;

  /// Status fiqih: Rukun / Wajib / Sunnah.
  final String ruling;
  final String description;
  final String? dalil;
  final List<PrayerStepRecitation> recitations;
}

const List<PrayerStep> sifatShalatSteps = [
  PrayerStep(
    image: 'takbir.png',
    title: 'Takbiratul Ihram',
    ruling: 'Rukun',
    description:
        'Berdiri tegak menghadap kiblat dengan berniat di dalam hati (tanpa melafazhkannya). '
        'Mengangkat kedua tangan sejajar bahu atau telinga dengan jari-jari lurus menghadap kiblat, '
        'lalu bertakbir sebagai pembuka shalat.',
    dalil: 'HR. Bukhari no. 735 & 737, Muslim no. 390',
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
    ruling: 'Sunnah',
    description:
        'Meletakkan telapak tangan kanan di atas punggung telapak tangan kiri, pergelangan, atau lengan bawah kiri di atas dada. '
        'Pandangan diarahkan ke tempat sujud. Kemudian membaca salah satu doa iftitah yang sahih dan ta\'awudz dengan lirih.',
    dalil: 'HR. Bukhari no. 740 & 744, Muslim no. 598, Abu Dawud no. 759',
    recitations: [
      PrayerStepRecitation(
        label: 'Doa Iftitah (Pilihan 1 — Paling Masyhur)',
        arabic:
            'اللَّهُمَّ بَاعِدْ بَيْنِي وَبَيْنَ خَطَايَايَ كَمَا بَاعَدْتَ بَيْنَ الْمَشْرِقِ وَالْمَغْرِبِ، اللَّهُمَّ نَقِّنِي مِنْ خَطَايَايَ كَمَا يُنَقَّى الثَّوْبُ الْأَبْيَضُ مِنَ الدَّنَسِ، اللَّهُمَّ اغْسِلْنِي مِنْ خَطَايَايَ بِالثَّلْجِ وَالْمَاءِ وَالْبَرَدِ',
        latin:
            'Allāhumma bā\'id bainī wa baina khaṭāyāya kamā bā\'adta bainal-masyriqi wal-maghrib. Allāhumma naqqinī min khaṭāyāya kamā yunaqqaṭs-tsaubul-abyaḍu minad-danas. Allāhummaghsilnī min khaṭāyāya bits-tsalji wal-mā\'i wal-barad.',
        meaning:
            'Ya Allah, jauhkanlah antara aku dan kesalahan-kesalahanku sebagaimana Engkau menjauhkan antara timur dan barat. Ya Allah, sucikanlah aku dari kesalahan-kesalahanku sebagaimana baju putih dibersihkan dari kotoran. Ya Allah, cucilah kesalahan-kesalahanku dengan salju, air, dan embun.',
        source: 'HR. Bukhari no. 744, Muslim no. 598',
      ),
      PrayerStepRecitation(
        label: 'Doa Iftitah (Pilihan 2 — Ringkas)',
        arabic:
            'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ',
        latin:
            'Subḥānakallāhumma wa biḥamdika, wa tabārakasmuka, wa ta\'ālā jadduka, wa lā ilāha ghairuk.',
        meaning:
            'Mahasuci Engkau ya Allah dan segala puji bagi-Mu, Mahaberkah nama-Mu, Mahatinggi keagungan-Mu, dan tiada ilah yang berhak disembah selain Engkau.',
        source: 'HR. Abu Dawud no. 775, Tirmidzi no. 243 (sahih)',
      ),
      PrayerStepRecitation(
        label: 'Ta\'awudz (Sirr / Lirih)',
        arabic: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
        latin: 'A\'ūdzu billāhi minasy-syaiṭānir-rajīm',
        meaning: 'Aku berlindung kepada Allah dari setan yang terkutuk.',
      ),
    ],
  ),
  PrayerStep(
    image: 'qiyam.png',
    title: 'Membaca Al-Fatihah & Surat',
    ruling: 'Rukun',
    description:
        'Membaca Al-Fatihah di setiap rakaat secara tartil (berhenti pada setiap ayat). '
        'Nabi ﷺ bersabda: "Tidak sah shalat orang yang tidak membaca Al-Fatihah" (HR. Bukhari no. 756, Muslim no. 394). '
        'Seusai "waladh-dhaalliin", ucapkan "Aamiin", lalu pada dua rakaat pertama dilanjutkan membaca surat atau ayat Al-Qur\'an.',
    dalil: 'HR. Bukhari no. 756 & 780, Muslim no. 394',
    recitations: [
      PrayerStepRecitation(
        label: 'Surat Al-Fatihah',
        arabic:
            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ ۝ آمِينَ',
        latin:
            'Bismillāhir-raḥmānir-raḥīm. Al-ḥamdu lillāhi rabbil-\'ālamīn. Ar-raḥmānir-raḥīm. Māliki yaumid-dīn. Iyyāka na\'budu wa iyyāka nasta\'īn. Ihdinaṣ-ṣirāṭal-mustaqīm. Ṣirāṭal-ladzīna an\'amta \'alaihim ghairil-maghḍūbi \'alaihim wa laḍ-ḍāllīn. Āmīn.',
        meaning:
            'Segala puji bagi Allah Rabb semesta alam... Tunjukilah kami jalan yang lurus... (Aamiin: Ya Allah, kabulkanlah).',
      ),
    ],
  ),
  PrayerStep(
    image: 'ruku.png',
    title: 'Ruku\' dengan Thuma\'ninah',
    ruling: 'Rukun',
    description:
        'Mengangkat kedua tangan seraya bertakbir lalu membungkuk meratakan punggung sejajar dengan kepala (tidak mendongak maupun menunduk). '
        'Kedua telapak tangan mencengkeram lutut dengan jari-jari renggang, siku sedikit direnggangkan dari lambung, dalam keadaan tenang (thuma\'ninah).',
    dalil: 'HR. Bukhari no. 735 & 828, Muslim no. 498 & 772',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan Ruku\' (Wajib minimal 1x, Sunnah 3x)',
        arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
        latin: 'Subḥāna rabbiyal-\'aẓīm',
        meaning: 'Mahasuci Rabbku Yang Mahaagung.',
        source: 'HR. Muslim no. 772, Abu Dawud no. 870',
      ),
      PrayerStepRecitation(
        label: 'Variasi Doa Ruku\' (Sunnah)',
        arabic: 'سُبْحَانَكَ اللَّهُمَّ رَبَّنَا وَبِحَمْدِكَ، اللَّهُمَّ اغْفِرْ لِي',
        latin: 'Subḥānakallāhumma rabbanā wa biḥamdika, allāhummaghfir lī.',
        meaning:
            'Mahasuci Engkau ya Allah Rabb kami dan segala puji bagi-Mu. Ya Allah, ampunilah aku.',
        source: 'HR. Bukhari no. 794, Muslim no. 484',
      ),
    ],
  ),
  PrayerStep(
    image: 'itidal.png',
    title: 'I\'tidal (Bangkit dari Ruku\')',
    ruling: 'Rukun',
    description:
        'Bangkit dari ruku\' sambil mengangkat kedua tangan sejajar bahu atau telinga sebagaimana takbiratul ihram, '
        'hingga seluruh ruas tulang belakang kembali berdiri tegak dan tenang (thuma\'ninah).',
    dalil: 'HR. Bukhari no. 735 & 799, Muslim no. 390',
    recitations: [
      PrayerStepRecitation(
        label: 'Saat bangkit (Imam & Munfarid)',
        arabic: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ',
        latin: 'Sami\'allāhu liman ḥamidah',
        meaning: 'Allah mendengar orang yang memuji-Nya.',
      ),
      PrayerStepRecitation(
        label: 'Saat berdiri tegak',
        arabic: 'رَبَّنَا وَلَكَ الْحَمْدُ، حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ',
        latin:
            'Rabbanā wa lakal-ḥamd, ḥamdan katsīran ṭayyiban mubārakan fīh.',
        meaning:
            'Wahai Rabb kami, hanya bagi-Mu segala puji; pujian yang banyak, baik, lagi penuh berkah.',
        source: 'HR. Bukhari no. 799',
      ),
    ],
  ),
  PrayerStep(
    image: 'sujud.png',
    title: 'Sujud di Atas Tujuh Anggota',
    ruling: 'Rukun',
    description:
        'Bertakbir lalu turun sujud (tanpa mengangkat tangan). Tujuh anggota badan menempel sempurna: dahi bersama hidung, '
        'dua telapak tangan sejajar bahu atau telinga dengan jari rapat menghadap kiblat, dua lutut, dan dua ujung jari kaki yang ditekuk menghadap kiblat. '
        'Angkat kedua lengan agar tidak menempel ke lantai dan jauhkan perut dari paha.',
    dalil: 'HR. Bukhari no. 812 & 822, Muslim no. 490 & 493',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan Sujud (Wajib minimal 1x, Sunnah 3x)',
        arabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَى',
        latin: 'Subḥāna rabbiyal-a\'lā',
        meaning: 'Mahasuci Rabbku Yang Mahatinggi.',
        source: 'HR. Muslim no. 772, Abu Dawud no. 870',
      ),
      PrayerStepRecitation(
        label: 'Perbanyak Doa saat Sujud',
        arabic: 'سُبْحَانَكَ اللَّهُمَّ رَبَّنَا وَبِحَمْدِكَ، اللَّهُمَّ اغْفِرْ لِي',
        latin: 'Subḥānakallāhumma rabbanā wa biḥamdika, allāhummaghfir lī.',
        meaning:
            'Jarak terdekat hamba dengan Rabbnya adalah saat sujud, maka perbanyaklah doa di dalamnya (HR. Muslim no. 482).',
        source: 'HR. Bukhari no. 794, Muslim no. 484',
      ),
    ],
  ),
  PrayerStep(
    image: 'julus.png',
    title: 'Duduk di Antara Dua Sujud',
    ruling: 'Rukun',
    description:
        'Bangkit dari sujud seraya bertakbir lalu duduk iftirasy: telapak kaki kiri dibentangkan dan diduduki, '
        'telapak kaki kanan ditegakkan dengan ujung jari menghadap kiblat. Kedua tangan diletakkan di atas paha atau lutut dalam keadaan tenang (thuma\'ninah).',
    dalil: 'HR. Bukhari no. 828, Abu Dawud no. 850 & 874',
    recitations: [
      PrayerStepRecitation(
        label: 'Bacaan Ringkas (Shahih)',
        arabic: 'رَبِّ اغْفِرْ لِي، رَبِّ اغْفِرْ لِي',
        latin: 'Rabbighfir lī, rabbighfir lī.',
        meaning: 'Ya Rabbku, ampunilah aku; ya Rabbku, ampunilah aku.',
        source: 'HR. Abu Dawud no. 874, Nasa\'i no. 1145 (sahih)',
      ),
      PrayerStepRecitation(
        label: 'Bacaan Lengkap',
        arabic:
            'اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَاجْبُرْنِي وَاهْدِنِي وَعَافِنِي وَارْزُقْنِي',
        latin:
            'Allāhummaghfir lī warḥamnī wajburnī wahdinī wa \'āfinī warzuqnī.',
        meaning:
            'Ya Allah, ampunilah aku, rahmatilah aku, cukupilah kekuranganku, berilah aku petunjuk, kesehatan, dan rezeki.',
        source: 'HR. Abu Dawud no. 850, Tirmidzi no. 284 (hasan)',
      ),
    ],
  ),
  PrayerStep(
    image: 'tashahhud.png',
    title: 'Tasyahhud Awal (Duduk Iftirasy)',
    ruling: 'Wajib',
    description:
        'Pada shalat 3 atau 4 rakaat, duduk iftirasy di akhir rakaat kedua. Tangan kiri dibentangkan di atas paha/lutut kiri; '
        'tangan kanan menggenggam jari kelingking & manis (atau melingkarkan ibu jari dengan jari tengah) sambil mengacungkan telunjuk ke kiblat dan memandangnya.',
    dalil: 'HR. Bukhari no. 828 & 831, Muslim no. 579 & 580',
    recitations: [
      PrayerStepRecitation(
        label: 'Tahiyyat (Riwayat Ibnu Mas\'ud)',
        arabic:
            'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
        latin:
            'At-taḥiyyātu lillāhi waṣ-ṣalawātu waṭ-ṭayyibāt. As-salāmu \'alaika ayyuhan-nabiyyu wa raḥmatullāhi wa barakātuh. As-salāmu \'alainā wa \'alā \'ibādillāhiṣ-ṣāliḥīn. Asyhadu allā ilāha illallāh, wa asyhadu anna Muḥammadan \'abduhū wa rasūluh.',
        meaning:
            'Segala penghormatan, shalawat, dan kebaikan bagi Allah. Semoga keselamatan, rahmat, dan berkah Allah atasmu wahai Nabi. Semoga keselamatan atas kami dan hamba-hamba Allah yang saleh. Aku bersaksi tiada ilah selain Allah, dan Muhammad adalah hamba serta utusan-Nya.',
        source: 'HR. Bukhari no. 831, Muslim no. 402',
      ),
    ],
  ),
  PrayerStep(
    image: 'tashahhud.png',
    title: 'Tasyahhud Akhir, Shalawat & Doa Berlindung',
    ruling: 'Rukun',
    description:
        'Pada rakaat terakhir shalat 3 atau 4 rakaat, disunnahkan duduk tawarruk: memasukkan kaki kiri ke bawah betis kanan dan menempelkan pinggul kiri ke lantai, sementara telapak kaki kanan ditegakkan. '
        '(Pada shalat 2 rakaat tetap duduk iftirasy). Baca tahiyyat, shalawat Ibrahimiyah, lalu doa berlindung dari empat perkara sebelum salam.',
    dalil: 'HR. Bukhari no. 828 & 3370, Muslim no. 406 & 588',
    recitations: [
      PrayerStepRecitation(
        label: 'Shalawat Ibrahimiyah',
        arabic:
            'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ. اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
        latin:
            'Allāhumma ṣalli \'alā Muḥammadiw wa \'alā āli Muḥammad, kamā ṣallaita \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka ḥamīdum majīd. Allāhumma bārik \'alā Muḥammadiw wa \'alā āli Muḥammad, kamā bārakta \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka ḥamīdum majīd.',
        meaning:
            'Ya Allah, limpahkan shalawat dan berkah kepada Muhammad dan keluarganya, sebagaimana Engkau melimpahkannya kepada Ibrahim dan keluarganya. Sungguh Engkau Maha Terpuji lagi Maha Mulia.',
        source: 'HR. Bukhari no. 3370, Muslim no. 406',
      ),
      PrayerStepRecitation(
        label: 'Doa Berlindung dari Empat Perkara (Sebelum Salam)',
        arabic:
            'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ جَهَنَّمَ، وَمِنْ عَذَابِ الْقَبْرِ، وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ، وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ',
        latin:
            'Allāhumma innī a\'ūdzu bika min \'adzābi jahannam, wa min \'adzābil-qabr, wa min fitnatil-maḥyā wal-mamāt, wa min syarri fitnatil-masīḥid-dajjāl.',
        meaning:
            'Ya Allah, aku berlindung kepada-Mu dari azab Jahannam, dari azab kubur, dari fitnah kehidupan dan kematian, serta dari keburukan fitnah Al-Masih Ad-Dajjal.',
        source: 'HR. Muslim no. 588',
      ),
    ],
  ),
  PrayerStep(
    image: 'salam.png',
    title: 'Salam',
    ruling: 'Rukun',
    description:
        'Menoleh ke kanan hingga pipi kanan terlihat dari belakang sambil mengucapkan salam, kemudian menoleh ke kiri hingga pipi kiri terlihat sambil mengucapkan salam.',
    dalil: 'HR. Muslim no. 582, Abu Dawud no. 996 (sahih)',
    recitations: [
      PrayerStepRecitation(
        label: 'Salam (Kanan & Kiri)',
        arabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
        latin: 'As-salāmu \'alaikum wa raḥmatullāh',
        meaning: 'Semoga keselamatan dan rahmat Allah terlimpah atas kalian.',
      ),
    ],
  ),
];
