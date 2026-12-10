/// Doa-doa harian pilihan dari Al-Qur'an dan as-Sunnah yang sahih
/// (merujuk kitab Hisnul Muslim karya Syaikh Sa'id bin 'Ali al-Qahthani
/// dan tahqiq Syaikh Muhammad Nashiruddin al-Albani).
class DuaItem {
  const DuaItem({
    required this.id,
    required this.category,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translation,
    required this.source,
  });

  final int id;
  final String category;
  final String title;
  final String arabic;
  final String latin;
  final String translation;
  final String source;
}

const List<DuaItem> duaData = [
  // ---------------------------------------------------------- Tidur & Bangun
  DuaItem(
    id: 1,
    category: 'Tidur & Bangun',
    title: 'Doa Sebelum Tidur',
    arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    latin: 'Bismikallāhumma amūtu wa aḥyā.',
    translation: 'Dengan nama-Mu, ya Allah, aku mati dan aku hidup.',
    source: 'HR. Bukhari no. 6324',
  ),
  DuaItem(
    id: 2,
    category: 'Tidur & Bangun',
    title: 'Doa Bangun Tidur',
    arabic:
        'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    latin:
        'Alḥamdulillāhil-ladzī aḥyānā ba\'da mā amātanā wa ilaihin-nusyūr.',
    translation:
        'Segala puji bagi Allah yang telah menghidupkan kami setelah mematikan kami, dan kepada-Nya kami dibangkitkan.',
    source: 'HR. Bukhari no. 6312',
  ),

  // ---------------------------------------------------------- Makan & Minum
  DuaItem(
    id: 3,
    category: 'Makan & Minum',
    title: 'Doa Sebelum Makan',
    arabic: 'بِسْمِ اللَّهِ',
    latin: 'Bismillāh.',
    translation: 'Dengan menyebut nama Allah.',
    source: 'HR. Bukhari no. 5376, Muslim no. 2022',
  ),
  DuaItem(
    id: 4,
    category: 'Makan & Minum',
    title: 'Jika Lupa Membaca Bismillah di Awal Makan',
    arabic: 'بِسْمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ',
    latin: 'Bismillāhi fī awwalihi wa ākhirih.',
    translation: 'Dengan nama Allah pada awal dan akhirnya.',
    source: 'HR. Abu Dawud no. 3767, Tirmidzi no. 1858 (sahih)',
  ),
  DuaItem(
    id: 5,
    category: 'Makan & Minum',
    title: 'Doa Setelah Makan',
    arabic:
        'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    latin:
        'Alḥamdulillāhil-ladzī aṭ\'amanī hādzā wa razaqanīhi min ghairi ḥaulin minnī wa lā quwwah.',
    translation:
        'Segala puji bagi Allah yang telah memberiku makanan ini dan mengaruniakannya kepadaku tanpa daya dan kekuatan dariku.',
    source: 'HR. Abu Dawud no. 4023, Tirmidzi no. 3458 (hasan sahih)',
  ),
  DuaItem(
    id: 6,
    category: 'Makan & Minum',
    title: 'Doa Berbuka Puasa',
    arabic:
        'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    latin:
        'Dzahabaẓ-ẓama\'u wabtallatil-\'urūqu wa tsabatal-ajru insyā Allāh.',
    translation:
        'Telah hilang dahaga, urat-urat telah basah, dan pahala telah tetap, insya Allah.',
    source: 'HR. Abu Dawud no. 2357 (hasan)',
  ),

  // ------------------------------------------------------ Keluar-Masuk Rumah
  DuaItem(
    id: 7,
    category: 'Rumah',
    title: 'Doa Keluar Rumah',
    arabic:
        'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    latin:
        'Bismillāhi tawakkaltu \'alallāhi wa lā ḥaula wa lā quwwata illā billāh.',
    translation:
        'Dengan nama Allah, aku bertawakal kepada Allah; tiada daya dan kekuatan kecuali dengan (pertolongan) Allah.',
    source: 'HR. Abu Dawud no. 5095, Tirmidzi no. 3426 (sahih)',
  ),
  DuaItem(
    id: 8,
    category: 'Rumah',
    title: 'Dzikir & Salam Masuk Rumah',
    arabic: 'بِسْمِ اللَّهِ ۝ السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
    latin: 'Bismillāh. As-salāmu \'alaikum wa raḥmatullāhi wa barakātuh.',
    translation:
        'Dengan nama Allah (ketika masuk rumah agar setan tidak bermalam), lalu mengucapkan salam kepada penghuni rumah.',
    source: 'HR. Muslim no. 2018; QS. An-Nur: 61',
  ),

  // ------------------------------------------------------------------ Masjid
  DuaItem(
    id: 9,
    category: 'Masjid',
    title: 'Doa Masuk Masjid',
    arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    latin: 'Allāhummaftaḥ lī abwāba raḥmatik.',
    translation: 'Ya Allah, bukakanlah untukku pintu-pintu rahmat-Mu.',
    source: 'HR. Muslim no. 713',
  ),
  DuaItem(
    id: 10,
    category: 'Masjid',
    title: 'Doa Keluar Masjid',
    arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    latin: 'Allāhumma innī as\'aluka min faḍlik.',
    translation: 'Ya Allah, sesungguhnya aku memohon karunia-Mu.',
    source: 'HR. Muslim no. 713',
  ),

  // -------------------------------------------------------------- Perjalanan
  DuaItem(
    id: 11,
    category: 'Perjalanan',
    title: 'Doa Naik Kendaraan',
    arabic:
        'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
    latin:
        'Subḥānal-ladzī sakhkhara lanā hādzā wa mā kunnā lahū muqrinīn, wa innā ilā rabbinā lamunqalibūn.',
    translation:
        'Mahasuci Dzat yang telah menundukkan semua ini bagi kami, padahal sebelumnya kami tidak mampu menguasainya; dan sesungguhnya kami akan kembali kepada Rabb kami.',
    source: 'QS. Az-Zukhruf: 13-14; HR. Muslim no. 1342',
  ),
  DuaItem(
    id: 12,
    category: 'Perjalanan',
    title: 'Doa Masuk Pasar',
    arabic:
        'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ حَيٌّ لَا يَمُوتُ بِيَدِهِ الْخَيْرُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
    latin:
        'Lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamd, yuḥyī wa yumīt, wa huwa ḥayyun lā yamūt, biyadihil-khair, wa huwa \'alā kulli syai\'in qadīr.',
    translation:
        'Tiada ilah yang berhak disembah selain Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji. Dia menghidupkan dan mematikan. Dia Mahahidup dan tidak mati. Di tangan-Nya segala kebaikan, dan Dia Mahakuasa atas segala sesuatu.',
    source: 'HR. Tirmidzi no. 3428 (hasan)',
  ),

  // -------------------------------------------------------------- Kamar Mandi
  DuaItem(
    id: 13,
    category: 'Kamar Mandi',
    title: 'Doa Masuk Kamar Mandi',
    arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    latin: 'Allāhumma innī a\'ūdzu bika minal-khubutsi wal-khabā\'its.',
    translation:
        'Ya Allah, aku berlindung kepada-Mu dari setan laki-laki dan setan perempuan.',
    source: 'HR. Bukhari no. 142, Muslim no. 375',
  ),
  DuaItem(
    id: 14,
    category: 'Kamar Mandi',
    title: 'Doa Keluar Kamar Mandi',
    arabic: 'غُفْرَانَكَ',
    latin: 'Ghufrānaka.',
    translation: 'Aku memohon ampunan-Mu.',
    source: 'HR. Abu Dawud no. 30, Tirmidzi no. 7 (sahih)',
  ),

  // ------------------------------------------------------------- Doa Pilihan
  DuaItem(
    id: 15,
    category: 'Doa Pilihan',
    title: 'Doa Ketetapan Hati di Atas Agama',
    arabic: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَى دِينِكَ',
    latin: 'Yā muqallibal-qulūb, tsabbit qalbī \'alā dīnik.',
    translation:
        'Wahai Dzat yang membolak-balikkan hati, teguhkanlah hatiku di atas agama-Mu.',
    source: 'HR. Tirmidzi no. 2140 (sahih)',
  ),
  DuaItem(
    id: 16,
    category: 'Doa Pilihan',
    title: 'Sayyidul Istighfar',
    arabic:
        'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    latin:
        'Allāhumma anta rabbī lā ilāha illā anta, khalaqtanī wa anā \'abduka, wa anā \'alā \'ahdika wa wa\'dika mastaṭa\'tu, a\'ūdzu bika min syarri mā ṣana\'tu, abū\'u laka bini\'matika \'alayya, wa abū\'u bidzanbī, faghfir lī fa innahū lā yaghfirudz-dzunūba illā anta.',
    translation:
        'Ya Allah, Engkau adalah Rabbku, tiada ilah yang berhak disembah selain Engkau. Engkau telah menciptakanku dan aku adalah hamba-Mu, dan aku berada di atas perjanjian dan janji-Mu semampuku. Aku berlindung kepada-Mu dari keburukan yang aku perbuat. Aku mengakui nikmat-Mu kepadaku dan aku mengakui dosaku. Maka ampunilah aku, karena tidak ada yang mengampuni dosa selain Engkau.',
    source: 'HR. Bukhari no. 6306',
  ),
  DuaItem(
    id: 17,
    category: 'Doa Pilihan',
    title: 'Doa untuk Kedua Orang Tua',
    arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    latin: 'Rabbir-ḥamhumā kamā rabbayānī ṣaghīrā.',
    translation:
        'Ya Rabbku, sayangilah keduanya sebagaimana keduanya telah menyayangiku di waktu kecil.',
    source: 'QS. Al-Isra: 24',
  ),
  DuaItem(
    id: 18,
    category: 'Doa Pilihan',
    title: 'Doa Kebaikan Dunia & Akhirat',
    arabic:
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    latin:
        'Rabbanā ātinā fid-dunyā ḥasanah, wa fil-ākhirati ḥasanah, wa qinā \'adzāban-nār.',
    translation:
        'Ya Rabb kami, berikanlah kepada kami kebaikan di dunia dan kebaikan di akhirat, serta lindungilah kami dari azab neraka.',
    source: 'QS. Al-Baqarah: 201; HR. Bukhari no. 6389',
  ),
  DuaItem(
    id: 19,
    category: 'Doa Pilihan',
    title: 'Berlindung dari Gelisah, Malas & Utang',
    arabic:
        'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْبُخْلِ وَالْجُبْنِ وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
    latin:
        'Allāhumma innī a\'ūdzu bika minal-hammi wal-ḥazan, wal-\'ajzi wal-kasal, wal-bukhli wal-jubn, wa ḍala\'id-daini wa ghalabatir-rijāl.',
    translation:
        'Ya Allah, aku berlindung kepada-Mu dari kegelisahan dan kesedihan, dari kelemahan dan kemalasan, dari kekikiran dan kepengecutan, dari lilitan utang dan tekanan orang lain.',
    source: 'HR. Bukhari no. 6369',
  ),
  DuaItem(
    id: 20,
    category: 'Doa Pilihan',
    title: 'Doa Memohon Ilmu yang Bermanfaat',
    arabic:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
    latin:
        'Allāhumma innī as\'aluka \'ilman nāfi\'ā, wa rizqan ṭayyibā, wa \'amalan mutaqabbalā.',
    translation:
        'Ya Allah, aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang baik, dan amal yang diterima.',
    source: 'HR. Ibnu Majah no. 925 (sahih)',
  ),
  DuaItem(
    id: 21,
    category: 'Doa Pilihan',
    title: 'Doa Qunut Witir (Lengkap)',
    arabic:
        'اللَّهُمَّ اهْدِنِي فِيمَنْ هَدَيْتَ، وَعَافِنِي فِيمَنْ عَافَيْتَ، وَتَوَلَّنِي فِيمَنْ تَوَلَّيْتَ، وَبَارِكْ لِي فِيمَا أَعْطَيْتَ، وَقِنِي شَرَّ مَا قَضَيْتَ، فَإِنَّكَ تَقْضِي وَلَا يُقْضَى عَلَيْكَ، وَإِنَّهُ لَا يَذِلُّ مَنْ وَالَيْتَ، وَلَا يَعِزُّ مَنْ عَادَيْتَ، تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ',
    latin:
        'Allāhummahdinī fīman hadait, wa \'āfinī fīman \'āfait, wa tawallanī fīman tawallait, wa bārik lī fīmā a\'ṭait, wa qinī syarra mā qaḍait, fa innaka taqḍī wa lā yuqḍā \'alaik, wa innahū lā yadzillu man wālait, wa lā ya\'izzu man \'ādait, tabārakta rabbanā wa ta\'ālait.',
    translation:
        'Ya Allah, berilah aku petunjuk bersama orang-orang yang telah Engkau beri petunjuk, berilah aku keselamatan bersama orang-orang yang telah Engkau beri keselamatan, pimpinlah aku bersama orang-orang yang telah Engkau pimpin, berkahilah apa yang telah Engkau berikan kepadaku, dan lindungilah aku dari keburukan takdir-Mu. Sesungguhnya Engkau yang menetapkan dan tidak ada yang menetapkan atas-Mu. Sungguh tidak akan hina orang yang Engkau tolong dan tidak akan mulia orang yang Engkau musuhi. Mahasuci Engkau wahai Rabb kami dan Mahatinggi Engkau.',
    source: 'HR. Abu Dawud no. 1425, Tirmidzi no. 464 (sahih)',
  ),
  DuaItem(
    id: 22,
    category: 'Doa Pilihan',
    title: 'Doa Memohon Akhlak Mulia',
    arabic: 'اللَّهُمَّ كَمَا حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
    latin: 'Allāhumma kamā ḥassanta khalqī fa ḥassin khuluqī.',
    translation:
        'Ya Allah, sebagaimana Engkau telah membaguskan penciptaanku, maka baguskanlah pula akhlakku.',
    source: 'HR. Ahmad no. 24392 (sahih)',
  ),
  DuaItem(
    id: 23,
    category: 'Doa Pilihan',
    title: 'Doa Kafaratul Majelis',
    arabic:
        'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَسْتَغْفِرُكَ وَأَتُوبُ إِلَيْكَ',
    latin:
        'Subḥānakallāhumma wa biḥamdika, asyhadu allā ilāha illā anta, astaghfiruka wa atūbu ilaik.',
    translation:
        'Mahasuci Engkau ya Allah dan segala puji bagi-Mu. Aku bersaksi bahwa tiada ilah yang berhak disembah selain Engkau. Aku memohon ampun kepada-Mu dan bertaubat kepada-Mu.',
    source: 'HR. Tirmidzi no. 3433 (sahih)',
  ),
  DuaItem(
    id: 24,
    category: 'Doa Pilihan',
    title: 'Doa Ketika Turun Hujan',
    arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
    latin: 'Allāhumma ṣayyiban nāfi\'ā.',
    translation: 'Ya Allah, turunkanlah hujan yang bermanfaat.',
    source: 'HR. Bukhari no. 1032',
  ),
  DuaItem(
    id: 25,
    category: 'Doa Pilihan',
    title: 'Doa Setelah Turun Hujan',
    arabic: 'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
    latin: 'Muṭirnā bifaḍlillāhi wa raḥmatih.',
    translation: 'Kita diberi hujan karena karunia dan rahmat Allah.',
    source: 'HR. Bukhari no. 846, Muslim no. 71',
  ),
  DuaItem(
    id: 26,
    category: 'Doa Pilihan',
    title: 'Doa Ketika Tertimpa Musibah',
    arabic:
        'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ، اللَّهُمَّ أْجُرْنِي فِي مُصِيبَتِي وَأَخْلِفْ لِي خَيْرًا مِنْهَا',
    latin:
        'Innā lillāhi wa innā ilaihi rāji\'ūn, allāhummajurnī fī muṣībatī wa akhlif lī khairan minhā.',
    translation:
        'Sesungguhnya kami milik Allah dan kepada-Nya kami kembali. Ya Allah, berilah aku pahala dalam musibahku dan gantikanlah bagiku yang lebih baik darinya.',
    source: 'HR. Muslim no. 918',
  ),
  DuaItem(
    id: 27,
    category: 'Doa Pilihan',
    title: 'Doa Menjenguk Orang Sakit',
    arabic: 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
    latin: 'Lā ba\'sa ṭahūrun insyā Allāh.',
    translation: 'Tidak mengapa, semoga menjadi pembersih dosa, insya Allah.',
    source: 'HR. Bukhari no. 3616',
  ),
  DuaItem(
    id: 28,
    category: 'Doa Pilihan',
    title: 'Doa Ketika Bersin',
    arabic: 'الْحَمْدُ لِلَّهِ',
    latin: 'Alḥamdulillāh.',
    translation:
        'Segala puji bagi Allah. (Yang mendengar menjawab: yarḥamukallāh — semoga Allah merahmatimu; yang bersin membalas: yahdīkumullāhu wa yuṣliḥu bālakum.)',
    source: 'HR. Bukhari no. 6224',
  ),
];
