/// Ayat pilihan yang bergilir setiap hari (31 ayat, satu per tanggal).
/// Terjemahan mengikuti terjemah resmi Kemenag RI (ringkas).
class DailyVerse {
  const DailyVerse({
    required this.arabic,
    required this.translation,
    required this.reference,
  });

  final String arabic;
  final String translation;
  final String reference;
}

const List<DailyVerse> dailyVerses = [
  DailyVerse(
    arabic: 'فَاذْكُرُونِي أَذْكُرْكُمْ وَاشْكُرُوا لِي وَلَا تَكْفُرُونِ',
    translation:
        'Maka ingatlah kepada-Ku, Aku pun akan ingat kepadamu. Bersyukurlah kepada-Ku dan janganlah kamu ingkar.',
    reference: 'QS. Al-Baqarah: 152',
  ),
  DailyVerse(
    arabic: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
    translation:
        'Allah tidak membebani seseorang melainkan sesuai dengan kesanggupannya.',
    reference: 'QS. Al-Baqarah: 286',
  ),
  DailyVerse(
    arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    translation:
        'Ingatlah, hanya dengan mengingat Allah hati menjadi tenteram.',
    reference: "QS. Ar-Ra'd: 28",
  ),
  DailyVerse(
    arabic: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا ۝ إِنَّ مَعَ الْعُسْرِ يُسْرًا',
    translation:
        'Maka sesungguhnya bersama kesulitan ada kemudahan. Sungguh, bersama kesulitan ada kemudahan.',
    reference: 'QS. Al-Insyirah: 5-6',
  ),
  DailyVerse(
    arabic: 'وَمَنْ يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ',
    translation:
        'Dan barangsiapa bertawakal kepada Allah, niscaya Allah akan mencukupkan (keperluan)nya.',
    reference: 'QS. Ath-Thalaq: 3',
  ),
  DailyVerse(
    arabic: 'لَا تَقْنَطُوا مِنْ رَحْمَةِ اللَّهِ',
    translation:
        'Janganlah kamu berputus asa dari rahmat Allah.',
    reference: 'QS. Az-Zumar: 53',
  ),
  DailyVerse(
    arabic: 'وَالَّذِينَ جَاهَدُوا فِينَا لَنَهْدِيَنَّهُمْ سُبُلَنَا',
    translation:
        'Dan orang-orang yang berjihad untuk (mencari keridhaan) Kami, sungguh Kami akan tunjukkan kepada mereka jalan-jalan Kami.',
    reference: 'QS. Al-Ankabut: 69',
  ),
  DailyVerse(
    arabic:
        'وَلَا تَهِنُوا وَلَا تَحْزَنُوا وَأَنْتُمُ الْأَعْلَوْنَ إِنْ كُنْتُمْ مُؤْمِنِينَ',
    translation:
        'Janganlah kamu merasa lemah dan jangan pula bersedih hati, sebab kamu paling unggul jika kamu orang beriman.',
    reference: "QS. Ali 'Imran: 139",
  ),
  DailyVerse(
    arabic: 'وَعَسَى أَنْ تَكْرَهُوا شَيْئًا وَهُوَ خَيْرٌ لَكُمْ',
    translation:
        'Boleh jadi kamu tidak menyukai sesuatu, padahal itu baik bagimu.',
    reference: 'QS. Al-Baqarah: 216',
  ),
  DailyVerse(
    arabic: 'لَئِنْ شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
    translation:
        'Sungguh, jika kamu bersyukur, niscaya Aku akan menambah (nikmat) kepadamu.',
    reference: 'QS. Ibrahim: 7',
  ),
  DailyVerse(
    arabic: 'ادْعُونِي أَسْتَجِبْ لَكُمْ',
    translation: 'Berdoalah kepada-Ku, niscaya Aku kabulkan bagimu.',
    reference: 'QS. Ghafir: 60',
  ),
  DailyVerse(
    arabic: 'وَأَمَّا بِنِعْمَةِ رَبِّكَ فَحَدِّثْ',
    translation:
        'Dan terhadap nikmat Rabbmu, hendaklah engkau nyatakan (dengan bersyukur).',
    reference: 'QS. Adh-Dhuha: 11',
  ),
  DailyVerse(
    arabic:
        'وَالْعَصْرِ ۝ إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ ۝ إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
    translation:
        'Demi masa. Sungguh, manusia berada dalam kerugian, kecuali orang-orang yang beriman dan mengerjakan kebajikan serta saling menasihati untuk kebenaran dan saling menasihati untuk kesabaran.',
    reference: "QS. Al-'Ashr: 1-3",
  ),
  DailyVerse(
    arabic:
        'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    translation:
        'Katakanlah, "Dialah Allah, Yang Maha Esa. Allah tempat meminta segala sesuatu. Dia tidak beranak dan tidak diperanakkan. Dan tidak ada sesuatu pun yang setara dengan-Nya."',
    reference: 'QS. Al-Ikhlas: 1-4',
  ),
  DailyVerse(
    arabic: 'إِنَّهُ لَا يَيْئَسُ مِنْ رَوْحِ اللَّهِ إِلَّا الْقَوْمُ الْكَافِرُونَ',
    translation:
        'Sesungguhnya tidak ada yang berputus asa dari rahmat Allah kecuali kaum yang kafir.',
    reference: 'QS. Yusuf: 87',
  ),
  DailyVerse(
    arabic: 'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
    translation:
        'Tidak ada ilah selain Engkau. Mahasuci Engkau. Sungguh, aku termasuk orang-orang yang zalim.',
    reference: 'QS. Al-Anbiya: 87',
  ),
  DailyVerse(
    arabic: 'إِنَّ الَّذِينَ قَالُوا رَبُّنَا اللَّهُ ثُمَّ اسْتَقَامُوا',
    translation:
        'Sesungguhnya orang-orang yang berkata, "Rabb kami adalah Allah," kemudian mereka istiqamah...',
    reference: 'QS. Fussilat: 30',
  ),
  DailyVerse(
    arabic: 'إِنَّ اللَّهَ وَمَلَائِكَتَهُ يُصَلُّونَ عَلَى النَّبِيِّ',
    translation:
        'Sesungguhnya Allah dan para malaikat-Nya bershalawat untuk Nabi.',
    reference: 'QS. Al-Ahzab: 56',
  ),
  DailyVerse(
    arabic: 'قُلْ لَنْ يُصِيبَنَا إِلَّا مَا كَتَبَ اللَّهُ لَنَا هُوَ مَوْلَانَا',
    translation:
        'Katakanlah, "Sekali-kali tidak akan menimpa kami melainkan apa yang telah ditetapkan Allah bagi kami. Dialah pelindung kami."',
    reference: 'QS. At-Taubah: 51',
  ),
  DailyVerse(
    arabic: 'رَبِّ إِنِّي لِمَا أَنْزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    translation:
        'Ya Rabbku, sesungguhnya aku sangat membutuhkan kebaikan apa pun yang Engkau turunkan kepadaku.',
    reference: 'QS. Al-Qasas: 24',
  ),
  DailyVerse(
    arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي ۝ وَيَسِّرْ لِي أَمْرِي',
    translation:
        'Ya Rabbku, lapangkanlah dadaku, dan mudahkanlah untukku urusanku.',
    reference: 'QS. Thaha: 25-26',
  ),
  DailyVerse(
    arabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
    translation:
        'Ya Rabb kami, anugerahkanlah kepada kami pasangan dan keturunan kami sebagai penyenang hati.',
    reference: 'QS. Al-Furqan: 74',
  ),
  DailyVerse(
    arabic: 'رَبِّ أَدْخِلْنِي مُدْخَلَ صِدْقٍ وَأَخْرِجْنِي مُخْرَجَ صِدْقٍ',
    translation:
        'Ya Rabbku, masukkanlah aku dengan cara yang benar dan keluarkanlah aku dengan cara yang benar.',
    reference: "QS. Al-Isra': 80",
  ),
  DailyVerse(
    arabic: 'رَبَّنَا آتِنَا مِنْ لَدُنْكَ رَحْمَةً وَهَيِّئْ لَنَا مِنْ أَمْرِنَا رَشَدًا',
    translation:
        'Ya Rabb kami, berikanlah rahmat kepada kami dari sisi-Mu dan sempurnakanlah petunjuk yang lurus bagi kami dalam urusan kami.',
    reference: 'QS. Al-Kahf: 10',
  ),
  DailyVerse(
    arabic:
        'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    translation:
        'Ya Rabb kami, berikanlah kepada kami kebaikan di dunia dan kebaikan di akhirat, serta lindungilah kami dari azab neraka.',
    reference: 'QS. Al-Baqarah: 201',
  ),
  DailyVerse(
    arabic: 'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِلْمُؤْمِنِينَ',
    translation:
        'Dan Kami turunkan dari Al-Qur\'an (sesuatu) yang menjadi penawar dan rahmat bagi orang yang beriman.',
    reference: "QS. Al-Isra': 82",
  ),
  DailyVerse(
    arabic: 'إِنَّ مَعِيَ رَبِّي سَيَهْدِينِ',
    translation:
        'Sesungguhnya Rabbku bersamaku, kelak Dia akan memberi petunjuk kepadaku.',
    reference: 'QS. Asy-Syu\'ara: 62',
  ),
  DailyVerse(
    arabic: 'فَإِنَّ ذِكْرَى تَنْفَعُ الْمُؤْمِنِينَ',
    translation:
        'Dan tetaplah engkau memberi peringatan, karena sesungguhnya peringatan itu bermanfaat bagi orang-orang mukmin.',
    reference: 'QS. Adz-Dzariyat: 55',
  ),
  DailyVerse(
    arabic: 'وَقُلْ رَبِّ زِدْنِي عِلْمًا',
    translation: 'Dan katakanlah, "Ya Rabbku, tambahkanlah ilmu kepadaku."',
    reference: 'QS. Thaha: 114',
  ),
  DailyVerse(
    arabic: 'إِنَّ اللَّهَ مَعَ الصَّابِرِينَ',
    translation: 'Sesungguhnya Allah beserta orang-orang yang sabar.',
    reference: 'QS. Al-Baqarah: 153',
  ),
  DailyVerse(
    arabic: 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنْتُمْ',
    translation: 'Dan Dia bersama kamu di mana saja kamu berada.',
    reference: 'QS. Al-Hadid: 4',
  ),
  DailyVerse(
    arabic: 'إِنَّا لَنَنْصُرُ رُسُلَنَا وَالَّذِينَ آمَنُوا فِي الْحَيَاةِ الدُّنْيَا',
    translation:
        'Sesungguhnya Kami akan menolong rasul-rasul Kami dan orang-orang yang beriman dalam kehidupan dunia.',
    reference: 'QS. Ghafir: 51',
  ),
];

/// Ayat untuk tanggal hari ini (bergilir otomatis setiap hari).
DailyVerse dailyVerseFor(DateTime date) =>
    dailyVerses[(date.day - 1) % dailyVerses.length];
