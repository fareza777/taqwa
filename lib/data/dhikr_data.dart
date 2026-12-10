class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.count,
    required this.source,
    this.benefit,
  });

  final int id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final int count;
  final String source;
  final String? benefit;
}

class DhikrCategory {
  const DhikrCategory({
    required this.key,
    required this.shortLabel,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String key;
  final String shortLabel;
  final String title;
  final String subtitle;
  final List<DhikrItem> items;
}

// ---------------------------------------------------------------------------
// Bacaan lengkap sesuai Al-Qur'an dan as-Sunnah yang sahih
// (Hisnul Muslim — Syaikh Sa'id bin 'Ali al-Qahthani & tahqiq al-Albani).
// ---------------------------------------------------------------------------

const String _fatihahArab =
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ۝ الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ ۝ الرَّحْمَٰنِ الرَّحِيمِ ۝ مَالِكِ يَوْمِ الدِّينِ ۝ إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ ۝ اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ ۝ صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ';
const String _fatihahLatin =
    'Bismillāhir-raḥmānir-raḥīm. Al-ḥamdu lillāhi rabbil-\'ālamīn. Ar-raḥmānir-raḥīm. Māliki yaumid-dīn. Iyyāka na\'budu wa iyyāka nasta\'īn. Ihdinaṣ-ṣirāṭal-mustaqīm. Ṣirāṭal-ladzīna an\'amta \'alaihim ghairil-maghḍūbi \'alaihim wa laḍ-ḍāllīn.';
const String _fatihahIndo =
    'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang. Segala puji bagi Allah, Rabb seluruh alam, Yang Maha Pengasih, Maha Penyayang, Pemilik hari pembalasan. Hanya kepada Engkaulah kami menyembah dan hanya kepada Engkaulah kami mohon pertolongan. Tunjukilah kami jalan yang lurus, (yaitu) jalan orang-orang yang telah Engkau beri nikmat kepadanya; bukan (jalan) mereka yang dimurkai, dan bukan (pula jalan) mereka yang sesat.';

const String _ayatKursiArab =
    'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ';
const String _ayatKursiLatin =
    'Allāhu lā ilāha illā huwa al-ḥayyul-qayyūm, lā ta\'khudzuhu sinatuw wa lā naum, lahū mā fis-samāwāti wa mā fil-arḍ, man dzalladzī yasyfa\'u \'indahū illā bi-idznih, ya\'lamu mā baina aidīhim wa mā khalfahum, wa lā yuḥīṭūna bisyai\'im min \'ilmihī illā bimā syā\', wasi\'a kursiyyuhus-samāwāti wal-arḍ, wa lā ya\'ūduhū ḥifẓuhumā, wa huwal-\'aliyyul-\'aẓīm.';
const String _ayatKursiIndo =
    'Allah, tidak ada ilah yang berhak disembah selain Dia, Yang Mahahidup, yang terus-menerus mengurus makhluk-Nya. Dia tidak mengantuk dan tidak tidur. Milik-Nya apa yang di langit dan di bumi. Tidak ada yang dapat memberi syafaat di sisi-Nya tanpa izin-Nya. Dia mengetahui apa yang di hadapan mereka dan di belakang mereka, dan mereka tidak mengetahui sesuatu pun dari ilmu-Nya melainkan apa yang Dia kehendaki. Kursi-Nya meliputi langit dan bumi. Dia tidak merasa berat memelihara keduanya. Dan Dia Mahatinggi lagi Mahabesar.';

const String _baqarahAkhirArab =
    'آمَنَ الرَّسُولُ بِمَا أُنْزِلَ إِلَيْهِ مِنْ رَبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِنْ رُسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ ۝ لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَا إِنْ نَسِينَا أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا إِصْرًا كَمَا حَمَلْتَهُ عَلَى الَّذِينَ مِنْ قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِ ۖ وَاعْفُ عَنَّا وَاغْفِرْ لَنَا وَارْحَمْنَا ۚ أَنْتَ مَوْلَانَا فَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ';
const String _baqarahAkhirLatin =
    'Āmanar-rasūlu bimā unzila ilaihi mir rabbihī wal-mu\'minūn, kullun āmana billāhi wa malā\'ikatihī wa kutubihī wa rusulih, lā nufarriqu baina aḥadim mir rusulih, wa qālū sami\'nā wa aṭa\'nā, ghufrānaka rabbanā wa ilaikal-maṣīr. Lā yukallifullāhu nafsan illā wus\'ahā, lahā mā kasabat wa \'alaihā maktasabat, rabbanā lā tu\'ākhidznā in nasīnā au akhṭa\'nā, rabbanā wa lā taḥmil \'alainā iṣran kamā ḥamaltahū \'alal-ladzīna min qablinā, rabbanā wa lā tuḥammilnā mā lā ṭāqata lanā bih, wa\'fu \'annā waghfir lanā warḥamnā, anta maulānā fanṣurnā \'alal-qaumil-kāfirīn.';
const String _baqarahAkhirIndo =
    'Rasul (Muhammad) beriman kepada apa yang diturunkan kepadanya dari Rabbnya, demikian pula orang-orang yang beriman. Semua beriman kepada Allah, malaikat-malaikat-Nya, kitab-kitab-Nya dan rasul-rasul-Nya... Allah tidak membebani seseorang melainkan sesuai dengan kesanggupannya... Ya Rabb kami, janganlah Engkau hukum kami jika kami lupa atau bersalah... Maafkanlah kami, ampunilah kami, dan rahmatilah kami. Engkaulah penolong kami, maka tolonglah kami menghadapi orang-orang kafir.';

const String _ikhlasArab =
    'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ';
const String _ikhlasLatin =
    'Qul huwallāhu aḥad. Allāhuṣ-ṣamad. Lam yalid wa lam yūlad. Wa lam yakul lahū kufuwan aḥad.';
const String _ikhlasIndo =
    'Katakanlah, "Dialah Allah, Yang Maha Esa. Allah adalah tempat bergantung segala sesuatu. Dia tidak beranak dan tidak pula diperanakkan. Dan tidak ada seorang pun yang setara dengan-Nya."';

const String _falaqArab =
    'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ';
const String _falaqLatin =
    'Qul a\'ūdzu birabbil-falaq. Min syarri mā khalaq. Wa min syarri ghāsiqin idzā waqab. Wa min syarrin-naffātsāti fil-\'uqad. Wa min syarri ḥāsidin idzā ḥasad.';
const String _falaqIndo =
    'Katakanlah, "Aku berlindung kepada Rabb yang menguasai subuh, dari kejahatan makhluk-Nya, dari kejahatan malam apabila telah gelap gulita, dari kejahatan para penyihir yang meniup pada buhulan, dan dari kejahatan pendengki apabila ia dengki."';

const String _nasArab =
    'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ';
const String _nasLatin =
    'Qul a\'ūdzu birabbin-nās. Malikin-nās. Ilāhin-nās. Min syarril-waswāsil-khannās. Alladzī yuwaswisu fī ṣudūrin-nās. Minal-jinnati wan-nās.';
const String _nasIndo =
    'Katakanlah, "Aku berlindung kepada Rabb manusia, Raja manusia, Sesembahan manusia, dari kejahatan bisikan setan yang biasa bersembunyi, yang membisikkan kejahatan ke dalam dada manusia, dari golongan jin dan manusia."';

const String _istighfarArab =
    'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ';
const String _istighfarLatin =
    'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa anā \'abduk, wa anā \'alā \'ahdika wa wa\'dika mastaṭa\'t, a\'ūdzu bika min syarri mā ṣana\'t, abū\'u laka bini\'matika \'alayy, wa abū\'u laka bidzanbī, faghfir lī, fa\'innahū lā yaghfirudz-dzunūba illā ant.';
const String _istighfarIndo =
    'Ya Allah, Engkau adalah Rabbku, tiada sesembahan yang berhak disembah kecuali Engkau. Engkau menciptakanku dan aku hamba-Mu. Aku berada di atas perjanjian dan janji-Mu semampuku. Aku berlindung kepada-Mu dari keburukan perbuatanku. Aku mengakui nikmat-Mu kepadaku dan mengakui dosaku. Maka ampunilah aku, karena tiada yang mengampuni dosa kecuali Engkau.';

const String _pagiPembukaArab =
    'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ';
const String _pagiPembukaLatin =
    'Aṣbaḥnā wa aṣbaḥal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamd, wa huwa \'alā kulli syai\'in qadīr. Rabbi as\'aluka khaira mā fī hādzal-yaumi wa khaira mā ba\'dah, wa a\'ūdzu bika min syarri mā fī hādzal-yaumi wa syarri mā ba\'dah. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.';
const String _pagiPembukaIndo =
    'Kami telah memasuki waktu pagi dan kerajaan hanya milik Allah. Segala puji bagi Allah. Tiada sesembahan yang berhak disembah kecuali Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji, dan Dia Mahakuasa atas segala sesuatu. Ya Rabb, aku memohon kebaikan hari ini dan sesudahnya, serta berlindung dari keburukannya. Ya Rabb, aku berlindung dari kemalasan, keburukan hari tua, azab neraka, dan azab kubur.';

const String _petangPembukaArab =
    'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ';
const String _petangPembukaLatin =
    'Amsainā wa amsal-mulku lillāh, wal-ḥamdu lillāh, lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamd, wa huwa \'alā kulli syai\'in qadīr. Rabbi as\'aluka khaira mā fī hādzihil-lailati wa khaira mā ba\'dahā, wa a\'ūdzu bika min syarri mā fī hādzihil-lailati wa syarri mā ba\'dahā. Rabbi a\'ūdzu bika minal-kasali wa sū\'il-kibar. Rabbi a\'ūdzu bika min \'adzābin fin-nāri wa \'adzābin fil-qabr.';
const String _petangPembukaIndo =
    'Kami telah memasuki waktu petang dan kerajaan hanya milik Allah. Segala puji bagi Allah. Tiada sesembahan yang berhak disembah kecuali Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji, dan Dia Mahakuasa atas segala sesuatu. Ya Rabb, aku memohon kebaikan malam ini dan sesudahnya, serta berlindung dari keburukannya. Ya Rabb, aku berlindung dari kemalasan, keburukan hari tua, azab neraka, dan azab kubur.';

const String _bikaPagiArab =
    'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ';
const String _bikaPagiLatin =
    'Allāhumma bika aṣbaḥnā, wa bika amsainā, wa bika naḥyā, wa bika namūtu, wa ilaikan-nusyūr.';
const String _bikaPagiIndo =
    'Ya Allah, dengan rahmat dan pertolongan-Mu kami memasuki waktu pagi, dengan-Mu kami memasuki waktu petang, dengan-Mu kami hidup, dengan-Mu kami mati, dan kepada-Mu kami dibangkitkan.';

const String _bikaPetangArab =
    'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ';
const String _bikaPetangLatin =
    'Allāhumma bika amsainā, wa bika aṣbaḥnā, wa bika naḥyā, wa bika namūtu, wa ilaikal-maṣīr.';
const String _bikaPetangIndo =
    'Ya Allah, dengan rahmat dan pertolongan-Mu kami memasuki waktu petang, dengan-Mu kami memasuki waktu pagi, dengan-Mu kami hidup, dengan-Mu kami mati, dan kepada-Mu tempat kembali.';

const String _afwaArab =
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي';
const String _afwaLatin =
    'Allāhumma innī as\'alukal-\'afwa wal-\'āfiyata fid-dunyā wal-ākhirah. Allāhumma innī as\'alukal-\'afwa wal-\'āfiyata fī dīnī wa dunyāya wa ahlī wa mālī. Allāhummastur \'aurātī wa āmin rau\'ātī. Allāhummaḥfaẓnī mim baini yadayya wa min khalfī wa \'an yamīnī wa \'an syimālī wa min fauqī, wa a\'ūdzu bi\'aẓamatika an ughtāla min taḥtī.';
const String _afwaIndo =
    'Ya Allah, aku memohon ampunan dan keselamatan di dunia dan akhirat. Ya Allah, aku memohon ampunan dan keselamatan dalam agamaku, duniaku, keluargaku, dan hartaku. Ya Allah, tutupilah aibku dan tenangkanlah rasa takutku. Ya Allah, jagalah aku dari depan, belakang, kanan, kiri, dan atasku, dan aku berlindung dengan keagungan-Mu agar tidak disambar dari bawahku.';

const String _alimalGhaibArab =
    'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ';
const String _alimalGhaibLatin =
    'Allāhumma \'ālimal-ghaibi wasy-syahādah, fāṭiras-samāwāti wal-arḍ, rabba kulli syai\'in wa malīkah, asyhadu allā ilāha illā ant, a\'ūdzu bika min syarri nafsī, wa min syarrisy-syaiṭāni wa syirkih, wa an aqtarifa \'alā nafsī sū\'an au ajurrahū ilā muslim.';
const String _alimalGhaibIndo =
    'Ya Allah Yang Mengetahui yang ghaib dan yang tampak, Pencipta langit dan bumi, Rabb dan Penguasa segala sesuatu. Aku bersaksi tiada ilah yang berhak disembah selain Engkau. Aku berlindung kepada-Mu dari keburukan jiwaku, keburukan setan dan sekutunya, serta dari berbuat buruk terhadap diriku sendiri atau menyeretnya kepada seorang muslim.';

const String _bismillahArab =
    'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ';
const String _bismillahLatin =
    'Bismillāhilladzī lā yaḍurru ma\'asmihī syai\'un fil-arḍi wa lā fis-samā\'i wa huwas-samī\'ul-\'alīm.';
const String _bismillahIndo =
    'Dengan nama Allah yang bersama nama-Nya tidak ada sesuatu pun yang dapat membahayakan, baik di bumi maupun di langit. Dan Dia Maha Mendengar lagi Maha Mengetahui.';

const String _radhituArab =
    'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا';
const String _radhituLatin =
    'Raḍītu billāhi rabbā, wa bil-islāmi dīnā, wa bi-muḥammadin ṣallallāhu \'alaihi wa sallama nabiyyā.';
const String _radhituIndo =
    'Aku ridha Allah sebagai Rabbku, Islam sebagai agamaku, dan Muhammad ﷺ sebagai Nabiku.';

const String _yaHayyuArab =
    'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ';
const String _yaHayyuLatin =
    'Yā ḥayyu yā qayyūmu biraḥmatika astaghīts, aṣliḥ lī sya\'nī kullah, wa lā takilnī ilā nafsī ṭarfata \'ain.';
const String _yaHayyuIndo =
    'Wahai Dzat Yang Mahahidup lagi terus-menerus mengurus makhluk-Nya, dengan rahmat-Mu aku memohon pertolongan. Perbaikilah segala urusanku dan janganlah Engkau serahkan aku kepada diriku sendiri walau sekejap mata.';

const String _fitrahPagiArab =
    'أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ';
const String _fitrahPagiLatin =
    'Aṣbaḥnā \'alā fiṭratil-islām, wa \'alā kalimatil-ikhlāṣ, wa \'alā dīni nabiyyinā muḥammadin ṣallallāhu \'alaihi wa sallam, wa \'alā millati abīnā ibrāhīma ḥanīfan musliman wa mā kāna minal-musyrikīn.';
const String _fitrahPagiIndo =
    'Di waktu pagi kami berada di atas fitrah Islam, kalimat ikhlas (tauhid), agama Nabi kami Muhammad ﷺ, dan ajaran bapak kami Ibrahim yang lurus lagi berserah diri, dan beliau tidak termasuk orang-orang musyrik.';

const String _fitrahPetangArab =
    'أَمْسَيْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَعَلَى كَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ، وَعَلَى مِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ';
const String _fitrahPetangLatin =
    'Amsainā \'alā fiṭratil-islām, wa \'alā kalimatil-ikhlāṣ, wa \'alā dīni nabiyyinā muḥammadin ṣallallāhu \'alaihi wa sallam, wa \'alā millati abīnā ibrāhīma ḥanīfan musliman wa mā kāna minal-musyrikīn.';
const String _fitrahPetangIndo =
    'Di waktu petang kami berada di atas fitrah Islam, kalimat ikhlas (tauhid), agama Nabi kami Muhammad ﷺ, dan ajaran bapak kami Ibrahim yang lurus lagi berserah diri, dan beliau tidak termasuk orang-orang musyrik.';

const String _kalimatArab =
    'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ';
const String _kalimatLatin =
    'A\'ūdzu bikalimātillāhit-tāmmāti min syarri mā khalaq.';
const String _kalimatIndo =
    'Aku berlindung dengan kalimat-kalimat Allah yang sempurna dari kejahatan segala makhluk yang Dia ciptakan.';

const String _tahlilArab =
    'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ';
const String _tahlilLatin =
    'Lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syai\'in qadīr.';
const String _tahlilIndo =
    'Tiada ilah yang berhak disembah selain Allah semata, tiada sekutu bagi-Nya. Milik-Nya kerajaan dan segala puji, dan Dia Mahakuasa atas segala sesuatu.';

const String _tasbihArab = 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ';
const String _tasbihLatin = 'Subḥānallāhi wa biḥamdih.';
const String _tasbihIndo = 'Mahasuci Allah dan segala puji bagi-Nya.';

const String _tasbihAdadaArab =
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ: عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ';
const String _tasbihAdadaLatin =
    'Subḥānallāhi wa biḥamdihī \'adada khalqihī, wa riḍā nafsihī, wa zinata \'arsyihī, wa midāda kalimātih.';
const String _tasbihAdadaIndo =
    'Mahasuci Allah dan segala puji bagi-Nya sebanyak bilangan makhluk-Nya, sejauh keridhaan-Nya, seberat timbangan \'Arsy-Nya, dan sebanyak tinta kalimat-kalimat-Nya.';

const String _ilmuNafiArab =
    'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا';
const String _ilmuNafiLatin =
    'Allāhumma innī as\'aluka \'ilman nāfi\'ā, wa rizqan ṭayyibā, wa \'amalan mutaqabbalā.';
const String _ilmuNafiIndo =
    'Ya Allah, sesungguhnya aku memohon kepada-Mu ilmu yang bermanfaat, rezeki yang baik, dan amal yang diterima.';

const String _istighfarRingkasArab = 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ';
const String _istighfarRingkasLatin = 'Astaghfirullāha wa atūbu ilaih.';
const String _istighfarRingkasIndo =
    'Aku memohon ampun kepada Allah dan bertaubat kepada-Nya.';

/// Seluruh kategori Dzikir & Ruqyah Syar'iyyah sesuai Sunnah yang sahih.
const List<DhikrCategory> dhikrData = [
  // ============================================================== DZIKIR PAGI
  DhikrCategory(
    key: 'pagi',
    shortLabel: 'Pagi',
    title: 'Dzikir Pagi',
    subtitle: 'Dibaca setelah shalat Subuh hingga terbit matahari (boleh hingga menjelang Dzuhur)',
    items: [
      DhikrItem(
        id: 1,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'HR. Al-Hakim 1/562 (sahih al-Albani)',
        benefit: 'Dijaga dari gangguan jin hingga petang hari.',
      ),
      DhikrItem(
        id: 2,
        title: 'Surat Al-Ikhlas',
        arabic: _ikhlasArab,
        transliteration: _ikhlasLatin,
        translation: _ikhlasIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
      ),
      DhikrItem(
        id: 3,
        title: 'Surat Al-Falaq',
        arabic: _falaqArab,
        transliteration: _falaqLatin,
        translation: _falaqIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
      ),
      DhikrItem(
        id: 4,
        title: 'Surat An-Nas',
        arabic: _nasArab,
        transliteration: _nasLatin,
        translation: _nasIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
        benefit: 'Membaca 3 Qul masing-masing 3x mencukupkan dari segala keburukan.',
      ),
      DhikrItem(
        id: 5,
        title: 'Doa Memasuki Pagi',
        arabic: _pagiPembukaArab,
        transliteration: _pagiPembukaLatin,
        translation: _pagiPembukaIndo,
        count: 1,
        source: 'HR. Muslim no. 2723',
      ),
      DhikrItem(
        id: 6,
        title: 'Dzikir Pagi (Bika Ashbahna)',
        arabic: _bikaPagiArab,
        transliteration: _bikaPagiLatin,
        translation: _bikaPagiIndo,
        count: 1,
        source: 'HR. Tirmidzi no. 3391 (sahih)',
      ),
      DhikrItem(
        id: 7,
        title: 'Sayyidul Istighfar',
        arabic: _istighfarArab,
        transliteration: _istighfarLatin,
        translation: _istighfarIndo,
        count: 1,
        source: 'HR. Bukhari no. 6306',
        benefit: 'Barangsiapa membacanya dengan yakin di pagi hari lalu wafat sebelum sore, ia termasuk penghuni surga.',
      ),
      DhikrItem(
        id: 8,
        title: 'Memohon Ampunan & Keselamatan',
        arabic: _afwaArab,
        transliteration: _afwaLatin,
        translation: _afwaIndo,
        count: 1,
        source: 'HR. Abu Dawud no. 5074, Ibnu Majah no. 3871 (sahih)',
      ),
      DhikrItem(
        id: 9,
        title: 'Berlindung dari Keburukan Jiwa & Setan',
        arabic: _alimalGhaibArab,
        transliteration: _alimalGhaibLatin,
        translation: _alimalGhaibIndo,
        count: 1,
        source: 'HR. Tirmidzi no. 3392, Abu Dawud no. 5067 (sahih)',
      ),
      DhikrItem(
        id: 10,
        title: 'Perlindungan dengan Nama Allah',
        arabic: _bismillahArab,
        transliteration: _bismillahLatin,
        translation: _bismillahIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5088, Tirmidzi no. 3388 (sahih)',
      ),
      DhikrItem(
        id: 11,
        title: 'Ikrar Ridha',
        arabic: _radhituArab,
        transliteration: _radhituLatin,
        translation: _radhituIndo,
        count: 3,
        source: 'HR. Ahmad 4/337, Abu Dawud no. 5072 (hasan)',
      ),
      DhikrItem(
        id: 12,
        title: 'Istighatsah kepada Al-Hayyul Qayyum',
        arabic: _yaHayyuArab,
        transliteration: _yaHayyuLatin,
        translation: _yaHayyuIndo,
        count: 1,
        source: 'HR. Al-Hakim 1/545 (hasan al-Albani)',
      ),
      DhikrItem(
        id: 13,
        title: 'Di Atas Fitrah Islam',
        arabic: _fitrahPagiArab,
        transliteration: _fitrahPagiLatin,
        translation: _fitrahPagiIndo,
        count: 1,
        source: 'HR. Ahmad 3/406 (sahih)',
      ),
      DhikrItem(
        id: 14,
        title: 'Tasbih Berlipat Ganda (Khusus Pagi)',
        arabic: _tasbihAdadaArab,
        transliteration: _tasbihAdadaLatin,
        translation: _tasbihAdadaIndo,
        count: 3,
        source: 'HR. Muslim no. 2726',
      ),
      DhikrItem(
        id: 15,
        title: 'Memohon Ilmu Bermanfaat (Khusus Pagi)',
        arabic: _ilmuNafiArab,
        transliteration: _ilmuNafiLatin,
        translation: _ilmuNafiIndo,
        count: 1,
        source: 'HR. Ibnu Majah no. 925 (sahih)',
      ),
      DhikrItem(
        id: 16,
        title: 'Tahlil',
        arabic: _tahlilArab,
        transliteration: _tahlilLatin,
        translation: _tahlilIndo,
        count: 10,
        source: 'HR. Abu Dawud no. 5077 (sahih); 100x HR. Bukhari-Muslim',
      ),
      DhikrItem(
        id: 17,
        title: 'Tasbih & Tahmid',
        arabic: _tasbihArab,
        transliteration: _tasbihLatin,
        translation: _tasbihIndo,
        count: 100,
        source: 'HR. Muslim no. 2692',
      ),
      DhikrItem(
        id: 18,
        title: 'Istighfar & Taubat',
        arabic: _istighfarRingkasArab,
        transliteration: _istighfarRingkasLatin,
        translation: _istighfarRingkasIndo,
        count: 100,
        source: 'HR. Bukhari no. 6307, Muslim no. 2702',
      ),
    ],
  ),

  // ============================================================ DZIKIR PETANG
  DhikrCategory(
    key: 'petang',
    shortLabel: 'Petang',
    title: 'Dzikir Petang',
    subtitle: 'Dibaca setelah shalat Ashar hingga matahari terbenam (boleh hingga awal malam)',
    items: [
      DhikrItem(
        id: 21,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'HR. Al-Hakim 1/562 (sahih al-Albani)',
        benefit: 'Dijaga dari gangguan jin hingga pagi hari.',
      ),
      DhikrItem(
        id: 22,
        title: 'Surat Al-Ikhlas',
        arabic: _ikhlasArab,
        transliteration: _ikhlasLatin,
        translation: _ikhlasIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
      ),
      DhikrItem(
        id: 23,
        title: 'Surat Al-Falaq',
        arabic: _falaqArab,
        transliteration: _falaqLatin,
        translation: _falaqIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
      ),
      DhikrItem(
        id: 24,
        title: 'Surat An-Nas',
        arabic: _nasArab,
        transliteration: _nasLatin,
        translation: _nasIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5082, Tirmidzi no. 3575 (hasan)',
      ),
      DhikrItem(
        id: 25,
        title: 'Doa Memasuki Petang',
        arabic: _petangPembukaArab,
        transliteration: _petangPembukaLatin,
        translation: _petangPembukaIndo,
        count: 1,
        source: 'HR. Muslim no. 2723',
      ),
      DhikrItem(
        id: 26,
        title: 'Dzikir Petang (Bika Amsaina)',
        arabic: _bikaPetangArab,
        transliteration: _bikaPetangLatin,
        translation: _bikaPetangIndo,
        count: 1,
        source: 'HR. Tirmidzi no. 3391 (sahih)',
      ),
      DhikrItem(
        id: 27,
        title: 'Sayyidul Istighfar',
        arabic: _istighfarArab,
        transliteration: _istighfarLatin,
        translation: _istighfarIndo,
        count: 1,
        source: 'HR. Bukhari no. 6306',
      ),
      DhikrItem(
        id: 28,
        title: 'Memohon Ampunan & Keselamatan',
        arabic: _afwaArab,
        transliteration: _afwaLatin,
        translation: _afwaIndo,
        count: 1,
        source: 'HR. Abu Dawud no. 5074, Ibnu Majah no. 3871 (sahih)',
      ),
      DhikrItem(
        id: 29,
        title: 'Berlindung dari Keburukan Jiwa & Setan',
        arabic: _alimalGhaibArab,
        transliteration: _alimalGhaibLatin,
        translation: _alimalGhaibIndo,
        count: 1,
        source: 'HR. Tirmidzi no. 3392, Abu Dawud no. 5067 (sahih)',
      ),
      DhikrItem(
        id: 30,
        title: 'Perlindungan dengan Nama Allah',
        arabic: _bismillahArab,
        transliteration: _bismillahLatin,
        translation: _bismillahIndo,
        count: 3,
        source: 'HR. Abu Dawud no. 5088, Tirmidzi no. 3388 (sahih)',
      ),
      DhikrItem(
        id: 31,
        title: 'Ikrar Ridha',
        arabic: _radhituArab,
        transliteration: _radhituLatin,
        translation: _radhituIndo,
        count: 3,
        source: 'HR. Ahmad 4/337, Abu Dawud no. 5072 (hasan)',
      ),
      DhikrItem(
        id: 32,
        title: 'Istighatsah kepada Al-Hayyul Qayyum',
        arabic: _yaHayyuArab,
        transliteration: _yaHayyuLatin,
        translation: _yaHayyuIndo,
        count: 1,
        source: 'HR. Al-Hakim 1/545 (hasan al-Albani)',
      ),
      DhikrItem(
        id: 33,
        title: 'Di Atas Fitrah Islam',
        arabic: _fitrahPetangArab,
        transliteration: _fitrahPetangLatin,
        translation: _fitrahPetangIndo,
        count: 1,
        source: 'HR. Ahmad 3/406 (sahih)',
      ),
      DhikrItem(
        id: 34,
        title: 'Kalimat Allah yang Sempurna (Khusus Petang)',
        arabic: _kalimatArab,
        transliteration: _kalimatLatin,
        translation: _kalimatIndo,
        count: 3,
        source: 'HR. Muslim no. 2709',
      ),
      DhikrItem(
        id: 35,
        title: 'Tahlil',
        arabic: _tahlilArab,
        transliteration: _tahlilLatin,
        translation: _tahlilIndo,
        count: 10,
        source: 'HR. Abu Dawud no. 5077 (sahih)',
      ),
      DhikrItem(
        id: 36,
        title: 'Tasbih & Tahmid',
        arabic: _tasbihArab,
        transliteration: _tasbihLatin,
        translation: _tasbihIndo,
        count: 100,
        source: 'HR. Muslim no. 2692',
      ),
    ],
  ),

  // =================================================== DZIKIR SETELAH SHALAT
  DhikrCategory(
    key: 'shalat',
    shortLabel: 'Ba\'da Shalat',
    title: 'Dzikir Setelah Shalat Fardhu',
    subtitle: 'Dibaca sendiri-sendiri dengan suara pelan/sedang setelah salam sesuai Sunnah Nabi ﷺ',
    items: [
      DhikrItem(
        id: 41,
        title: 'Istighfar',
        arabic: 'أَسْتَغْفِرُ اللَّهَ',
        transliteration: 'Astaghfirullāh.',
        translation: 'Aku memohon ampun kepada Allah.',
        count: 3,
        source: 'HR. Muslim no. 591',
      ),
      DhikrItem(
        id: 42,
        title: 'Allahumma Antas-Salam',
        arabic:
            'اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
        transliteration:
            'Allāhumma antas-salām wa minkas-salām, tabārakta yā dzal-jalāli wal-ikrām.',
        translation:
            'Ya Allah, Engkaulah Maha Pemberi keselamatan dan dari-Mu keselamatan. Mahasuci Engkau wahai Pemilik keagungan dan kemuliaan.',
        count: 1,
        source: 'HR. Muslim no. 591',
      ),
      DhikrItem(
        id: 43,
        title: 'Tahlil & Pujian Setelah Shalat',
        arabic:
            'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ',
        transliteration:
            'Lā ilāha illallāhu waḥdahū lā syarīka lah, lahul-mulku wa lahul-ḥamdu wa huwa \'alā kulli syai\'in qadīr. Allāhumma lā māni\'a limā a\'ṭait, wa lā mu\'ṭiya limā mana\'t, wa lā yanfa\'u dzal-jaddi minkal-jadd.',
        translation:
            'Tiada ilah selain Allah semata, tiada sekutu bagi-Nya... Ya Allah, tiada yang dapat menahan apa yang Engkau berikan, tiada yang dapat memberi apa yang Engkau tahan, dan kekayaan tidak bermanfaat bagi pemiliknya di hadapan-Mu.',
        count: 1,
        source: 'HR. Bukhari no. 844, Muslim no. 593',
      ),
      DhikrItem(
        id: 44,
        title: 'Tasbih (Subhanallah)',
        arabic: 'سُبْحَانَ اللَّهِ',
        transliteration: 'Subḥānallāh.',
        translation: 'Mahasuci Allah.',
        count: 33,
        source: 'HR. Muslim no. 597',
      ),
      DhikrItem(
        id: 45,
        title: 'Tahmid (Alhamdulillah)',
        arabic: 'الْحَمْدُ لِلَّهِ',
        transliteration: 'Alḥamdulillāh.',
        translation: 'Segala puji bagi Allah.',
        count: 33,
        source: 'HR. Muslim no. 597',
      ),
      DhikrItem(
        id: 46,
        title: 'Takbir (Allahu Akbar)',
        arabic: 'اللَّهُ أَكْبَرُ',
        transliteration: 'Allāhu akbar.',
        translation: 'Allah Mahabesar.',
        count: 33,
        source: 'HR. Muslim no. 597',
      ),
      DhikrItem(
        id: 47,
        title: 'Penggenap ke-100',
        arabic: _tahlilArab,
        transliteration: _tahlilLatin,
        translation: _tahlilIndo,
        count: 1,
        source: 'HR. Muslim no. 597',
        benefit: 'Diampuni dosa-dosanya meskipun sebanyak buih di lautan.',
      ),
      DhikrItem(
        id: 48,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'HR. An-Nasa\'i dalam Al-Kubra no. 9928 (sahih al-Albani)',
        benefit: 'Tidak ada yang menghalanginya masuk surga selain kematian.',
      ),
      DhikrItem(
        id: 49,
        title: 'Al-Ikhlas, Al-Falaq & An-Nas',
        arabic: '$_ikhlasArab\n\n$_falaqArab\n\n$_nasArab',
        transliteration: 'Al-Ikhlas, Al-Falaq, dan An-Nas (1x tiap shalat; 3x setelah Subuh & Maghrib).',
        translation: 'Dibaca 1 kali setiap selesai shalat fardhu, dan 3 kali khusus setelah shalat Subuh dan Maghrib.',
        count: 1,
        source: 'HR. Abu Dawud no. 1523, Tirmidzi no. 2903 (sahih)',
      ),
    ],
  ),

  // ==================================================== DZIKIR SEBELUM TIDUR
  DhikrCategory(
    key: 'tidur',
    shortLabel: 'Tidur',
    title: 'Dzikir Sebelum Tidur',
    subtitle: 'Berwudhu terlebih dahulu, berbaring miring ke kanan, lalu membaca dzikir sunnah sebelum tidur',
    items: [
      DhikrItem(
        id: 61,
        title: 'Meniup Telapak Tangan & Membaca 3 Qul',
        arabic: '$_ikhlasArab\n\n$_falaqArab\n\n$_nasArab',
        transliteration: 'Menggabungkan kedua telapak tangan, meniup lembut, membaca Al-Ikhlas, Al-Falaq, An-Nas, lalu mengusapkan ke seluruh tubuh yang terjangkau (diulang 3 kali).',
        translation: 'Sunnah rutin Nabi ﷺ setiap malam sebelum tidur.',
        count: 3,
        source: 'HR. Bukhari no. 5017',
      ),
      DhikrItem(
        id: 62,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'HR. Bukhari no. 2311',
        benefit: 'Allah mengutus penjaga (malaikat) dan setan tidak akan mendekatinya hingga pagi.',
      ),
      DhikrItem(
        id: 63,
        title: 'Dua Ayat Terakhir Al-Baqarah',
        arabic: _baqarahAkhirArab,
        transliteration: _baqarahAkhirLatin,
        translation: _baqarahAkhirIndo,
        count: 1,
        source: 'HR. Bukhari no. 5009, Muslim no. 808',
        benefit: 'Cukup baginya (melindungi dari segala keburukan pada malam itu).',
      ),
      DhikrItem(
        id: 64,
        title: 'Tasbih 33x, Tahmid 33x, Takbir 34x',
        arabic: 'سُبْحَانَ اللَّهِ (٣٣) ۝ الْحَمْدُ لِلَّهِ (٣٣) ۝ اللَّهُ أَكْبَرُ (٣٤)',
        transliteration: 'Subḥānallāh 33x, Alḥamdulillāh 33x, Allāhu akbar 34x.',
        translation: 'Mahasuci Allah, segala puji bagi Allah, Allah Mahabesar (wasiat Nabi ﷺ kepada Fathimah & Ali).',
        count: 100,
        source: 'HR. Bukhari no. 3705, Muslim no. 2727',
      ),
      DhikrItem(
        id: 65,
        title: 'Doa Berbaring di Pembaringan',
        arabic:
            'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ',
        transliteration:
            'Bismika rabbī waḍa\'tu janbī wa bika arfa\'uh, fa in amsakta nafsī farḥamhā, wa in arsaltahā faḥfaẓhā bimā taḥfaẓu bihī \'ibādakaṣ-ṣāliḥīn.',
        translation:
            'Dengan nama-Mu wahai Rabbku aku meletakkan lambungku dan dengan-Mu aku mengangkatnya. Jika Engkau menahan jiwaku, rahmatilah ia; jika Engkau melepaskannya, jagalah ia sebagaimana Engkau menjaga hamba-hamba-Mu yang saleh.',
        count: 1,
        source: 'HR. Bukhari no. 6320, Muslim no. 2714',
      ),
      DhikrItem(
        id: 66,
        title: 'Doa Penutup Sebelum Tidur',
        arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
        transliteration: 'Bismikallāhumma amūtu wa aḥyā.',
        translation: 'Dengan nama-Mu, ya Allah, aku mati dan aku hidup.',
        count: 1,
        source: 'HR. Bukhari no. 6324',
      ),
    ],
  ),

  // ======================================================== RUQYAH SYAR'IYYAH
  DhikrCategory(
    key: 'ruqyah',
    shortLabel: 'Ruqyah',
    title: 'Ruqyah Syar\'iyyah',
    subtitle: 'Ruqyah mandiri dengan ayat Al-Qur\'an & doa sahih; meyakini kesembuhan hanya datang dari Allah semata',
    items: [
      DhikrItem(
        id: 81,
        title: 'Surat Al-Fatihah (Induk Ruqyah)',
        arabic: _fatihahArab,
        transliteration: _fatihahLatin,
        translation: _fatihahIndo,
        count: 1,
        source: 'HR. Bukhari no. 2276, Muslim no. 2201',
      ),
      DhikrItem(
        id: 82,
        title: 'Ayat Kursi',
        arabic: _ayatKursiArab,
        transliteration: _ayatKursiLatin,
        translation: _ayatKursiIndo,
        count: 1,
        source: 'QS. Al-Baqarah: 255; HR. Bukhari no. 2311',
      ),
      DhikrItem(
        id: 83,
        title: 'Dua Ayat Terakhir Al-Baqarah',
        arabic: _baqarahAkhirArab,
        transliteration: _baqarahAkhirLatin,
        translation: _baqarahAkhirIndo,
        count: 1,
        source: 'QS. Al-Baqarah: 285-286; HR. Bukhari no. 5009',
      ),
      DhikrItem(
        id: 84,
        title: 'Al-Ikhlas, Al-Falaq & An-Nas',
        arabic: '$_ikhlasArab\n\n$_falaqArab\n\n$_nasArab',
        transliteration: 'Dibaca 3x seraya meniup lembut pada bagian yang sakit atau kedua telapak tangan lalu diusapkan.',
        translation: 'Perlindungan kepada Allah dari segala keburukan sihir, ain (pandangan hasad), dan gangguan makhluk.',
        count: 3,
        source: 'HR. Bukhari no. 5016',
      ),
      DhikrItem(
        id: 85,
        title: 'Doa Kesembuhan Nabi ﷺ',
        arabic:
            'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ، اشْفِهِ وَأَنْتَ الشَّافِي، لَا شِفَاءَ إِلَّا شِفَاؤُكَ، شِفَاءً لَا يُغَادِرُ سَقَمًا',
        transliteration:
            'Allāhumma rabban-nās adzhibil-ba\'s, isyfihī wa antasy-syāfī, lā syifā\'a illā syifā\'uk, syifā\'an lā yughādiru saqamā.',
        translation:
            'Ya Allah, Rabb manusia, hilangkanlah penyakit ini. Sembuhkanlah, Engkaulah Maha Penyembuh. Tidak ada kesembuhan kecuali kesembuhan dari-Mu, kesembuhan yang tidak menyisakan rasa sakit.',
        count: 3,
        source: 'HR. Bukhari no. 5743, Muslim no. 2191',
      ),
      DhikrItem(
        id: 86,
        title: 'Ruqyah Jibril kepada Nabi ﷺ',
        arabic:
            'بِاسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنِ حَاسِدٍ، اللَّهُ يَشْفِيكَ، بِاسْمِ اللَّهِ أَرْقِيكَ',
        transliteration:
            'Bismillāhi arqīk, min kulli syai\'in yu\'dzīk, min syarri kulli nafsin au \'aini ḥāsid, Allāhu yasyfīk, bismillāhi arqīk.',
        translation:
            'Dengan nama Allah aku meruqyahmu, dari segala sesuatu yang menyakitimu, dari kejahatan setiap jiwa atau pandangan mata pendengki. Semoga Allah menyembuhkanmu. Dengan nama Allah aku meruqyahmu.',
        count: 3,
        source: 'HR. Muslim no. 2186',
      ),
      DhikrItem(
        id: 87,
        title: 'Ruqyah Bagian Tubuh yang Sakit',
        arabic:
            'بِسْمِ اللَّهِ (٣×) ۝ أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ (٧×)',
        transliteration:
            'Letakkan tangan kanan di bagian tubuh yang sakit, baca Bismillāh 3x, lalu: A\'ūdzu billāhi wa qudratihī min syarri mā ajidu wa uḥādzir (7x).',
        translation:
            'Aku berlindung kepada Allah dan kekuasaan-Nya dari keburukan apa yang aku rasakan dan aku khawatirkan.',
        count: 7,
        source: 'HR. Muslim no. 2202',
      ),
    ],
  ),
];
