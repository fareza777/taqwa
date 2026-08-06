class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.count,
    required this.source,
  });

  final int id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final int count;
  final String source;
}

class DhikrCategory {
  const DhikrCategory({
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<DhikrItem> items;
}

// ---------------------------------------------------------------------------
// Bacaan lengkap (tidak dipotong) sesuai riwayat yang sahih.
// ---------------------------------------------------------------------------

const String _ayatKursiArab =
    'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ';

const String _ayatKursiLatin =
    'Allāhu lā ilāha illā huwa al-ḥayyul-qayyūm, lā ta\'khudzuhu sinatuw wa lā naum, lahū mā fis-samāwāti wa mā fil-arḍ, man dzalladzī yasyfa\'u \'indahū illā bi-idznih, ya\'lamu mā baina aidīhim wa mā khalfahum, wa lā yuḥīṭūna bisyai\'im min \'ilmihī illā bimā syā\', wasi\'a kursiyyuhus-samāwāti wal-arḍ, wa lā ya\'ūduhū ḥifẓuhumā, wa huwal-\'aliyyul-\'aẓīm.';

const String _ayatKursiIndo =
    'Allah, tidak ada tuhan selain Dia, Yang Mahahidup, yang terus-menerus mengurus (makhluk-Nya). Dia tidak mengantuk dan tidak tidur. Milik-Nyalah apa yang ada di langit dan apa yang ada di bumi. Tidak ada yang dapat memberi syafaat di sisi-Nya tanpa izin-Nya. Dia mengetahui apa yang di hadapan mereka dan apa yang di belakang mereka, dan mereka tidak mengetahui sesuatu apa pun dari ilmu-Nya melainkan apa yang Dia kehendaki. Kursi-Nya meliputi langit dan bumi. Dan Dia tidak merasa berat memelihara keduanya. Dan Dia Mahatinggi lagi Mahabesar.';

const String _ikhlasArab =
    'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ';
const String _ikhlasLatin =
    'Qul huwallāhu aḥad. Allāhuṣ-ṣamad. Lam yalid wa lam yūlad. Wa lam yakul lahū kufuwan aḥad.';
const String _ikhlasIndo =
    'Katakanlah, "Dialah Allah, Yang Maha Esa. Allah adalah (Tuhan) yang segala sesuatu bergantung kepada-Nya. Dia tidak beranak dan tidak pula diperanakkan. Dan tidak ada seorang pun yang setara dengan-Nya."';

const String _falaqArab =
    'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ';
const String _falaqLatin =
    'Qul a\'ūdzu birabbil-falaq. Min syarri mā khalaq. Wa min syarri ghāsiqin idzā waqab. Wa min syarrin-naffātsāti fil-\'uqad. Wa min syarri ḥāsidin idzā ḥasad.';
const String _falaqIndo =
    'Katakanlah, "Aku berlindung kepada Tuhan yang menguasai subuh, dari kejahatan makhluk-Nya, dari kejahatan malam apabila telah gelap gulita, dari kejahatan para penyihir yang meniup pada buhulan (tali), dan dari kejahatan pendengki apabila dia dengki."';

const String _nasArab =
    'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ';
const String _nasLatin =
    'Qul a\'ūdzu birabbin-nās. Malikin-nās. Ilāhin-nās. Min syarril-waswāsil-khannās. Alladzī yuwaswisu fī ṣudūrin-nās. Minal-jinnati wan-nās.';
const String _nasIndo =
    'Katakanlah, "Aku berlindung kepada Tuhan (yang memelihara dan menguasai) manusia, Raja manusia, sembahan manusia, dari kejahatan (bisikan) setan yang biasa bersembunyi, yang membisikkan (kejahatan) ke dalam dada manusia, dari (golongan) jin dan manusia."';

const String _istighfarArab =
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ';
const String _istighfarLatin =
    'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa anā \'abduk, wa anā \'alā \'ahdika wa wa\'dika mastaṭa\'t, a\'ūdzu bika min syarri mā ṣana\'t, abū\'u laka bini\'matika \'alayy, wa abū\'u laka bidzanbī, faghfir lī, fa\'innahū lā yaghfirudz-dzunūba illā ant.';
const String _istighfarIndo =
    'Ya Allah, Engkau adalah Rabbku, tidak ada sesembahan yang berhak disembah kecuali Engkau. Engkau menciptakanku dan aku adalah hamba-Mu. Aku berada di atas janji dan perjanjian-Mu semampuku. Aku berlindung kepada-Mu dari keburukan yang telah aku perbuat. Aku mengakui nikmat-Mu kepadaku dan aku mengakui dosaku. Maka ampunilah aku, karena tidak ada yang dapat mengampuni dosa kecuali Engkau.';

const String _pagiPembukaArab =
    'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ';
const String _pagiPembukaLatin =
    'Aṣbaḥnā wa aṣbaḥal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamd, wa huwa \'alā kulli syai\'in qadīr. Rabbi as\'aluka khaira mā fī hādzal-yaumi wa khaira mā ba\'dah, wa a\'ūdzu bika min syarri mā fī hādzal-yaumi wa syarri mā ba\'dah. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.';
const String _pagiPembukaIndo =
    'Kami telah memasuki waktu pagi dan kerajaan hanya milik Allah. Segala puji bagi Allah. Tidak ada sesembahan yang berhak disembah kecuali Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji, dan Dia Mahakuasa atas segala sesuatu. Ya Rabb, aku memohon kepada-Mu kebaikan hari ini dan kebaikan sesudahnya. Aku berlindung kepada-Mu dari kejahatan hari ini dan kejahatan sesudahnya. Ya Rabb, aku berlindung kepada-Mu dari kemalasan dan keburukan hari tua. Ya Rabb, aku berlindung kepada-Mu dari azab neraka dan azab kubur.';

const String _petangPembukaArab =
    'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ';
const String _petangPembukaLatin =
    'Amsainā wa amsal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamd, wa huwa \'alā kulli syai\'in qadīr. Rabbi as\'aluka khaira mā fī hādzihil-lailati wa khaira mā ba\'dahā, wa a\'ūdzu bika min syarri mā fī hādzihil-lailati wa syarri mā ba\'dahā. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.';
const String _petangPembukaIndo =
    'Kami telah memasuki waktu petang dan kerajaan hanya milik Allah. Segala puji bagi Allah. Tidak ada sesembahan yang berhak disembah kecuali Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji, dan Dia Mahakuasa atas segala sesuatu. Ya Rabb, aku memohon kepada-Mu kebaikan malam ini dan kebaikan sesudahnya. Aku berlindung kepada-Mu dari kejahatan malam ini dan kejahatan sesudahnya. Ya Rabb, aku berlindung kepada-Mu dari kemalasan dan keburukan hari tua. Ya Rabb, aku berlindung kepada-Mu dari azab neraka dan azab kubur.';

const String _syahidPagiArab =
    'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ';
const String _syahidPagiLatin =
    'Allāhumma innī aṣbaḥtu usyhiduka wa usyhidu ḥamalata \'arsyik, wa malā\'ikataka wa jamī\'a khalqik, annaka antallāhu lā ilāha illā anta waḥdaka lā syarīka lak, wa anna muḥammadan \'abduka wa rasūluk.';
const String _syahidPagiIndo =
    'Ya Allah, sesungguhnya aku memasuki waktu pagi dengan mempersaksikan Engkau, para pemikul \'Arsy-Mu, para malaikat-Mu, dan seluruh makhluk-Mu, bahwa Engkau adalah Allah, tidak ada sesembahan yang berhak disembah kecuali Engkau semata, tiada sekutu bagi-Mu, dan bahwa Muhammad adalah hamba dan utusan-Mu.';

const String _syahidPetangArab =
    'اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَٰهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ';
const String _syahidPetangLatin =
    'Allāhumma innī amsaitu usyhiduka wa usyhidu ḥamalata \'arsyik, wa malā\'ikataka wa jamī\'a khalqik, annaka antallāhu lā ilāha illā anta waḥdaka lā syarīka lak, wa anna muḥammadan \'abduka wa rasūluk.';
const String _syahidPetangIndo =
    'Ya Allah, sesungguhnya aku memasuki waktu petang dengan mempersaksikan Engkau, para pemikul \'Arsy-Mu, para malaikat-Mu, dan seluruh makhluk-Mu, bahwa Engkau adalah Allah, tidak ada sesembahan yang berhak disembah kecuali Engkau semata, tiada sekutu bagi-Mu, dan bahwa Muhammad adalah hamba dan utusan-Mu.';

const String _bismillahArab =
    'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ';
const String _bismillahLatin =
    'Bismillāhilladzī lā yaḍurru ma\'asmihī syai\'un fil-arḍi wa lā fis-samā\'i wa huwas-samī\'ul-\'alīm.';
const String _bismillahIndo =
    'Dengan nama Allah yang bersama nama-Nya tidak ada sesuatu pun yang dapat membahayakan, baik di bumi maupun di langit. Dan Dia Maha Mendengar lagi Maha Mengetahui.';

const String _kalimatArab =
    'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ';
const String _kalimatLatin =
    'A\'ūdzu bikalimātillāhit-tāmmāti min syarri mā khalaq.';
const String _kalimatIndo =
    'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari kejahatan segala makhluk yang Dia ciptakan.';

const String _hammiArab =
    'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ';
const String _hammiLatin =
    'Allāhumma innī a\'ūdzu bika minal-hammi wal-ḥazan, wal-\'ajzi wal-kasal, wal-bukhli wal-jubn, wa ḍala\'id-daini wa ghalabatir-rijāl.';
const String _hammiIndo =
    'Ya Allah, aku berlindung kepada-Mu dari kegelisahan dan kesedihan, dari kelemahan dan kemalasan, dari kekikiran dan sifat pengecut, serta dari lilitan utang dan tekanan orang.';

const String _tasbihArab = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ';
const String _tasbihLatin = 'Subḥānallāhi wa biḥamdih.';
const String _tasbihIndo = 'Mahasuci Allah dan segala puji bagi-Nya.';

/// Dzikir Pagi & Petang sesuai sunnah (HR. Bukhari, Muslim, Abu Dawud,
/// Tirmidzi). Seluruh bacaan ditulis lengkap tanpa potongan.
const List<DhikrCategory> dhikrData = [
  DhikrCategory(
    title: 'Dzikir Pagi',
    subtitle: 'Dibaca setelah shalat Subuh hingga menjelang matahari tergelincir',
    items: [
      DhikrItem(
        id: 1,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'QS. Al-Baqarah: 255',
      ),
      DhikrItem(
        id: 2,
        title: 'Surat Al-Ikhlas',
        arabic: _ikhlasArab,
        transliteration: _ikhlasLatin,
        translation: _ikhlasIndo,
        count: 3,
        source: 'QS. Al-Ikhlas: 1-4',
      ),
      DhikrItem(
        id: 3,
        title: 'Surat Al-Falaq',
        arabic: _falaqArab,
        transliteration: _falaqLatin,
        translation: _falaqIndo,
        count: 3,
        source: 'QS. Al-Falaq: 1-5',
      ),
      DhikrItem(
        id: 4,
        title: 'Surat An-Nas',
        arabic: _nasArab,
        transliteration: _nasLatin,
        translation: _nasIndo,
        count: 3,
        source: 'QS. An-Nas: 1-6',
      ),
      DhikrItem(
        id: 5,
        title: 'Doa Memasuki Pagi',
        arabic: _pagiPembukaArab,
        transliteration: _pagiPembukaLatin,
        translation: _pagiPembukaIndo,
        count: 1,
        source: 'HR. Muslim',
      ),
      DhikrItem(
        id: 6,
        title: 'Sayyidul Istighfar',
        arabic: _istighfarArab,
        transliteration: _istighfarLatin,
        translation: _istighfarIndo,
        count: 1,
        source: 'HR. Bukhari',
      ),
      DhikrItem(
        id: 7,
        title: 'Persaksian Pagi',
        arabic: _syahidPagiArab,
        transliteration: _syahidPagiLatin,
        translation: _syahidPagiIndo,
        count: 1,
        source: 'HR. Abu Dawud',
      ),
      DhikrItem(
        id: 8,
        title: 'Perlindungan dengan Nama Allah',
        arabic: _bismillahArab,
        transliteration: _bismillahLatin,
        translation: _bismillahIndo,
        count: 3,
        source: 'HR. Abu Dawud & Tirmidzi',
      ),
      DhikrItem(
        id: 9,
        title: 'Tasbih',
        arabic: _tasbihArab,
        transliteration: _tasbihLatin,
        translation: _tasbihIndo,
        count: 100,
        source: 'HR. Bukhari & Muslim',
      ),
      DhikrItem(
        id: 10,
        title: 'Doa Perlindungan dari Kesusahan',
        arabic: _hammiArab,
        transliteration: _hammiLatin,
        translation: _hammiIndo,
        count: 1,
        source: 'HR. Bukhari',
      ),
    ],
  ),
  DhikrCategory(
    title: 'Dzikir Petang',
    subtitle: 'Dibaca setelah shalat Ashar hingga matahari terbenam',
    items: [
      DhikrItem(
        id: 11,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'QS. Al-Baqarah: 255',
      ),
      DhikrItem(
        id: 12,
        title: 'Surat Al-Ikhlas',
        arabic: _ikhlasArab,
        transliteration: _ikhlasLatin,
        translation: _ikhlasIndo,
        count: 3,
        source: 'QS. Al-Ikhlas: 1-4',
      ),
      DhikrItem(
        id: 13,
        title: 'Surat Al-Falaq',
        arabic: _falaqArab,
        transliteration: _falaqLatin,
        translation: _falaqIndo,
        count: 3,
        source: 'QS. Al-Falaq: 1-5',
      ),
      DhikrItem(
        id: 14,
        title: 'Surat An-Nas',
        arabic: _nasArab,
        transliteration: _nasLatin,
        translation: _nasIndo,
        count: 3,
        source: 'QS. An-Nas: 1-6',
      ),
      DhikrItem(
        id: 15,
        title: 'Doa Memasuki Petang',
        arabic: _petangPembukaArab,
        transliteration: _petangPembukaLatin,
        translation: _petangPembukaIndo,
        count: 1,
        source: 'HR. Muslim',
      ),
      DhikrItem(
        id: 16,
        title: 'Sayyidul Istighfar',
        arabic: _istighfarArab,
        transliteration: _istighfarLatin,
        translation: _istighfarIndo,
        count: 1,
        source: 'HR. Bukhari',
      ),
      DhikrItem(
        id: 17,
        title: 'Persaksian Petang',
        arabic: _syahidPetangArab,
        transliteration: _syahidPetangLatin,
        translation: _syahidPetangIndo,
        count: 1,
        source: 'HR. Abu Dawud',
      ),
      DhikrItem(
        id: 18,
        title: 'Kalimat Allah yang Sempurna',
        arabic: _kalimatArab,
        transliteration: _kalimatLatin,
        translation: _kalimatIndo,
        count: 3,
        source: 'HR. Muslim',
      ),
      DhikrItem(
        id: 19,
        title: 'Perlindungan dengan Nama Allah',
        arabic: _bismillahArab,
        transliteration: _bismillahLatin,
        translation: _bismillahIndo,
        count: 3,
        source: 'HR. Abu Dawud & Tirmidzi',
      ),
      DhikrItem(
        id: 20,
        title: 'Tasbih',
        arabic: _tasbihArab,
        transliteration: _tasbihLatin,
        translation: _tasbihIndo,
        count: 100,
        source: 'HR. Bukhari & Muslim',
      ),
      DhikrItem(
        id: 21,
        title: 'Doa Perlindungan dari Kesusahan',
        arabic: _hammiArab,
        transliteration: _hammiLatin,
        translation: _hammiIndo,
        count: 1,
        source: 'HR. Bukhari',
      ),
    ],
  ),
];
