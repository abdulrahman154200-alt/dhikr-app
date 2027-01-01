import '../core/utils/prayer_calculator.dart';

/// تصنيفات التلاوات في مكتبة دولة التلاوة المصرية.
enum RecitationTag {
  all('الكل'),
  murattal('مرتل'),
  mujawwad('مجود'),
  muallim('معلم'),
  radio('تراث الإذاعة'),
  live('حفلات نادرة');

  const RecitationTag(this.label);
  final String label;
}

/// مصدر بث موثق لمصحف كامل أو جزئي عبر CDN.
class MoshafStream {
  const MoshafStream({
    required this.label,
    required this.serverBaseUrl,
    this.availableSurahs,
  });

  final String label;
  final String serverBaseUrl;

  /// إن كانت null فجميع السور ١..١١٤ متاحة، وإلا فهي القائمة الدقيقة الموثقة.
  final List<int>? availableSurahs;

  bool supportsSurah(int surahNumber) {
    if (availableSurahs == null) return surahNumber >= 1 && surahNumber <= 114;
    return availableSurahs!.contains(surahNumber);
  }

  int get surahCount => availableSurahs?.length ?? 114;

  List<int> get sortedSurahs =>
      availableSurahs ?? List<int>.generate(114, (i) => i + 1);

  String urlForSurah(int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, '0');
    return '$serverBaseUrl$padded.mp3';
  }
}

class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.initials,
    required this.era,
    required this.note,
    required this.tags,
    this.moshafStreams = const [],
  });

  final String id;
  final String name;
  final String initials;
  final String era;
  final String note;
  final List<RecitationTag> tags;
  final List<MoshafStream> moshafStreams;

  bool get hasDirectMoshaf => moshafStreams.isNotEmpty;
}

class RadioRecording {
  const RadioRecording({
    required this.id,
    required this.reciterId,
    required this.title,
    required this.reciterName,
    required this.meta,
    required this.durationLabel,
    required this.audioUrl,
  });

  final String id;
  final String reciterId;
  final String title;
  final String reciterName;
  final String meta;
  final String durationLabel;
  final String audioUrl;
}

class AdhanMuezzin {
  const AdhanMuezzin({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.titleAr,
    required this.titleEn,
    required this.initials,
    required this.durationLabel,
    required this.audioUrl,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String titleAr;
  final String titleEn;
  final String initials;
  final String durationLabel;
  final String audioUrl;
}

class DhikrItem {
  const DhikrItem({
    required this.text,
    required this.targetCount,
    required this.reference,
  });

  final String text;
  final int targetCount;
  final String reference;
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<DhikrItem> items;
}

/// كتالوج تطبيق «ذِكر» — روابط بث حية وموثقة من mp3quran.net و archive.org.
abstract final class DhikrCatalog {
  static const List<int> _refaatSurahs = [
    1, 10, 11, 12, 17, 18, 19, 20, 48, 54, 55, 56, 69, 72, 73, 75, 76, 77,
    78, 79, 81, 82, 83, 85, 86, 87, 88, 89, 96, 98, 100,
  ];

  static const List<int> _sayyadSurahs = [
    2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 16, 17, 19, 20, 21, 22, 24, 26, 27,
    28, 29, 32, 33, 35, 38, 40, 41, 42, 43, 45, 46, 47, 52, 53, 54, 59, 60,
    67, 68, 69, 77, 78, 79, 80, 81, 82, 87, 88, 89, 90, 91, 92, 94, 95, 96,
    97, 98, 99, 100, 101, 102, 103, 104, 105,
  ];

  /// المحافظات المصرية الرئيسية لحساب مواقيت الصلاة محلياً وفق الهيئة المصرية العامة للمساحة.
  static const List<EgyptianCity> cities = [
    EgyptianCity(id: 'cairo', name: 'القاهرة', lat: 30.0444, lng: 31.2357),
    EgyptianCity(id: 'giza', name: 'الجيزة', lat: 30.0131, lng: 31.2089),
    EgyptianCity(id: 'alex', name: 'الإسكندرية', lat: 31.2001, lng: 29.9187),
    EgyptianCity(id: 'mansoura', name: 'المنصورة', lat: 31.0409, lng: 31.3785),
    EgyptianCity(id: 'tanta', name: 'طنطا', lat: 30.7865, lng: 31.0004),
    EgyptianCity(id: 'portsaid', name: 'بورسعيد', lat: 31.2653, lng: 32.3019),
    EgyptianCity(id: 'suez', name: 'السويس', lat: 29.9668, lng: 32.5498),
    EgyptianCity(id: 'ismailia', name: 'الإسماعيلية', lat: 30.5965, lng: 32.2715),
    EgyptianCity(id: 'zagazig', name: 'الزقازيق', lat: 30.5877, lng: 31.5020),
    EgyptianCity(id: 'minya', name: 'المنيا', lat: 28.0871, lng: 30.7618),
    EgyptianCity(id: 'asyut', name: 'أسيوط', lat: 27.1809, lng: 31.1837),
    EgyptianCity(id: 'sohag', name: 'سوهاج', lat: 26.5569, lng: 31.6948),
    EgyptianCity(id: 'luxor', name: 'الأقصر', lat: 25.6872, lng: 32.6396),
    EgyptianCity(id: 'aswan', name: 'أسوان', lat: 24.0889, lng: 32.8998),
  ];

  /// أعلام قراء إذاعة القرآن الكريم المصرية (دولة التلاوة المصرية).
  static const List<Reciter> reciters = [
    Reciter(
      id: 'imran',
      name: 'الشيخ محمد عمران',
      initials: 'م.ع',
      era: 'مدرسة روحانية فريدة',
      note: 'تلاوة خارجية نادرة متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'shuaisha',
      name: 'الشيخ أبو العينين شعيشع',
      initials: 'أ.ش',
      era: 'الجيل الذهبي للإذاعة',
      note: 'تلاوات إذاعية نادرة متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.mujawwad, RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'ramadan',
      name: 'الشيخ محمود محمد رمضان',
      initials: 'م.ر',
      era: 'صوت خاشع متميز',
      note: 'تلاوات نادرة وأمسيات متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'rifaat',
      name: 'الشيخ محمد رفعت',
      initials: 'م.ف',
      era: 'قيثارة السماء',
      note: '٣١ سورة موثقة من تراث الإذاعة المصرية',
      tags: [RecitationTag.radio],
      moshafStreams: [
        MoshafStream(
          label: 'تراث الإذاعة (٣١ سورة)',
          serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-refaat/r1/',
          availableSurahs: _refaatSurahs,
        ),
      ],
    ),
    Reciter(
      id: 'husary',
      name: 'الشيخ محمود خليل الحصري',
      initials: 'م.ح',
      era: 'شيخ عموم المقارئ المصرية',
      note: 'مصحف كامل مرتل ومجود ومعلم',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad, RecitationTag.muallim],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r2/'),
        MoshafStream(label: 'المعلم — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-husary/r6/'),
      ],
    ),
    Reciter(
      id: 'minshawi',
      name: 'الشيخ محمد صديق المنشاوي',
      initials: 'م.م',
      era: 'الصوت الباكي الخاشع',
      note: 'مصحف كامل مرتل ومجود ومعلم + تسجيل ١٩٦٧',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad, RecitationTag.muallim],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r2/'),
        MoshafStream(label: 'المعلم — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r3/'),
        MoshafStream(label: 'تسجيل ١٩٦٧م', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-minshawi/r4/'),
      ],
    ),
    Reciter(
      id: 'abdulbasit',
      name: 'الشيخ عبد الباسط عبد الصمد',
      initials: 'ع.ع',
      era: 'صوت مكة المكرمة',
      note: 'مصحف كامل مرتل ومجود',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/abdulbasit-abdulsamad/r3/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/abdulbasit-abdulsamad/r1/'),
      ],
    ),
    Reciter(
      id: 'mustafa',
      name: 'الشيخ مصطفى إسماعيل',
      initials: 'م.إ',
      era: 'سلطان دولة التلاوة',
      note: 'مصحف كامل مرتل ومجود',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad, RecitationTag.radio],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mustafa-ismail/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mustafa-ismail/r2/'),
      ],
    ),
    Reciter(
      id: 'banna',
      name: 'الشيخ محمود علي البنا',
      initials: 'م.ب',
      era: 'المدرسة الإذاعية الأصيلة',
      note: 'مصحف كامل مرتل ومجود',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-banna/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-banna/r2/'),
      ],
    ),
    Reciter(
      id: 'tablawi',
      name: 'الشيخ محمد محمود الطبلاوي',
      initials: 'م.ط',
      era: 'أعلام التلاوة المصرية',
      note: 'مصحف كامل مرتل ومجود',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-tablawi/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-tablawi/r2/'),
      ],
    ),
    Reciter(
      id: 'sayyad',
      name: 'الشيخ شعبان عبد العزيز الصياد',
      initials: 'ش.ص',
      era: 'صوت القلوب',
      note: '٦٥ سورة متاحة من التلاوات الإذاعية',
      tags: [RecitationTag.mujawwad, RecitationTag.radio],
      moshafStreams: [
        MoshafStream(
          label: 'تلاوات الإذاعة (٦٥ سورة)',
          serverBaseUrl: 'https://cdn.mp3quran.net/audio/shaban-sayyad/r1/',
          availableSurahs: _sayyadSurahs,
        ),
      ],
    ),
    Reciter(
      id: 'abdelhakam',
      name: 'الشيخ محمود عبد الحكم',
      initials: 'م.ك',
      era: 'قارئ إذاعة القرآن الكريم',
      note: 'مصحف كامل مرتل (١١٤ سورة)',
      tags: [RecitationTag.murattal, RecitationTag.radio],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/mahmoud-abdulhakam/r1/'),
      ],
    ),
    Reciter(
      id: 'suwaisi',
      name: 'الشيخ علي حجاج السويسي',
      initials: 'ع.س',
      era: 'قارئ الإذاعة المصرية',
      note: 'مصحف كامل مرتل (١١٤ سورة)',
      tags: [RecitationTag.murattal, RecitationTag.radio],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/ali-souissi/r1/'),
      ],
    ),
    Reciter(
      id: 'nuaina',
      name: 'الشيخ أحمد نعينع',
      initials: 'أ.ن',
      era: 'قارئ الإذاعة المصرية',
      note: 'مصحف كامل مرتل (١١٤ سورة)',
      tags: [RecitationTag.murattal, RecitationTag.radio],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/ahmad-naina/r1/'),
      ],
    ),
    Reciter(
      id: 'jibreel',
      name: 'الشيخ محمد جبريل',
      initials: 'م.ج',
      era: 'مدرسة القراء المصريين',
      note: 'مصحف كامل مرتل (١١٤ سورة)',
      tags: [RecitationTag.murattal],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/muhammad-jibreel/r1/'),
      ],
    ),
    Reciter(
      id: 'saber',
      name: 'الشيخ صابر عبد الحكم',
      initials: 'ص.ك',
      era: 'مقرئ الإذاعة المصرية',
      note: 'مصحف كامل مرتل ومجود ومعلم',
      tags: [RecitationTag.murattal, RecitationTag.mujawwad, RecitationTag.muallim],
      moshafStreams: [
        MoshafStream(label: 'مرتل — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/saber-abdulhakam/r1/'),
        MoshafStream(label: 'مجود — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/saber-abdulhakam/r5/'),
        MoshafStream(label: 'المعلم — حفص', serverBaseUrl: 'https://cdn.mp3quran.net/audio/saber-abdulhakam/r6/'),
      ],
    ),
    Reciter(
      id: 'bahtimi',
      name: 'الشيخ كامل يوسف البهتيمي',
      initials: 'ك.ب',
      era: 'تراث الإذاعة',
      note: 'تلاوة نادرة متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'fashni',
      name: 'الشيخ طه الفشني',
      initials: 'ط.ف',
      era: 'تراث الإذاعة',
      note: 'تلاوة مجودة متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'shaashai',
      name: 'الشيخ عبد الفتاح الشعشاعي',
      initials: 'ع.ش',
      era: 'رواد الإذاعة الأوائل',
      note: 'تلاوة خاشعة متاحة في قسم حفلات نادرة',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'damanhouri',
      name: 'الشيخ منصور الشامي الدمنهوري',
      initials: 'م.د',
      era: 'الجيل الأول',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio],
    ),
    Reciter(
      id: 'ali_mahmoud',
      name: 'الشيخ علي محمود',
      initials: 'ع.م',
      era: 'إمام القراء والمنشدين',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio],
    ),
    Reciter(
      id: 'zamel',
      name: 'الشيخ حمدي الزامل',
      initials: 'ح.ز',
      era: 'مدرسة الشرقية',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'ghalloush',
      name: 'الشيخ راغب مصطفى غلوش',
      initials: 'ر.غ',
      era: 'قارئ الإذاعة',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'hassan',
      name: 'الشيخ محمد عبد العزيز حصان',
      initials: 'م.ص',
      era: 'أستاذ الوقف والابتداء',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'anwar',
      name: 'الشيخ الشحات محمد أنور',
      initials: 'ش.أ',
      era: 'أعلام الإذاعة',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'shabib',
      name: 'الشيخ محمد أحمد شبيب',
      initials: 'م.ش',
      era: 'أعلام التلاوة',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
    Reciter(
      id: 'tarouti',
      name: 'الشيخ عبد الفتاح الطاروطي',
      initials: 'ع.ط',
      era: 'قارئ الإذاعة',
      note: 'سيُضاف أرشيف التلاوات عند توفر رابط موثق',
      tags: [RecitationTag.radio, RecitationTag.live],
    ),
  ];

  /// تلاوات إذاعية وحفلات نادرة — روابط بث MP3 حقيقية جرى التحقق منها (HTTP 200).
  static const List<RadioRecording> rareRecordings = [
    RadioRecording(
      id: 'imran_noor_1994',
      reciterId: 'imran',
      title: 'سورة النور — تسجيل خارجي ١٩٩٤م',
      reciterName: 'الشيخ محمد عمران',
      meta: 'أرشيف archive.org • بث مباشر MP3',
      durationLabel: '٣٨:٣٣',
      audioUrl:
          'https://archive.org/download/1994..YouTube/%D8%A7%D9%84%D8%B4%D9%8A%D8%AE%20%D9%85%D8%AD%D9%85%D8%AF%20%D8%B9%D9%85%D8%B1%D8%A7%D9%86%20-%20%D8%A7%D9%84%D9%86%D9%88%D8%B1%20-%20%D8%AA%D8%B3%D8%AC%D9%8A%D9%84%20%D8%AE%D8%A7%D8%B1%D8%AC%D9%8A%20%D8%B1%D8%A7%D8%A6%D8%B9%20%D8%AC%D8%AF%D9%8B%D8%A7%20%D8%AC%D8%AF%D9%8B%D8%A7%201994%20%D9%85%20..%20%D8%AD%D8%B5%D8%B1%D9%8A%D9%8B%D8%A7%20-%20YouTube.mp3',
    ),
    RadioRecording(
      id: 'shuaisha_qasas',
      reciterId: 'shuaisha',
      title: 'ما تيسر من سورة القصص — تلاوة شهيرة',
      reciterName: 'الشيخ أبو العينين شعيشع',
      meta: 'أرشيف archive.org • بث مباشر MP3',
      durationLabel: '١٧:٤٢',
      audioUrl:
          'https://archive.org/download/225-mp-3_202203/225%20%D9%85%D8%A7%20%D8%AA%D9%8A%D8%B3%D8%B1%20%D9%85%D9%86%20%D8%B3%D9%88%D8%B1%D8%A9%20%D8%A7%D9%84%D9%82%D8%B5%D8%B5%20%20%D8%A7%D9%84%D8%AA%D9%84%D8%A7%D9%88%D8%A9%20%D8%A7%D9%84%D8%B4%D9%87%D9%8A%D8%B1%D8%A9%20%D8%A7%D9%84%D8%B9%D8%B8%D9%8A%D9%85%D8%A9%20%D9%84%D9%84%D8%B5%D9%88%D8%AA%20%D8%A7%D9%84%D9%85%D9%84%D8%A7%D8%A6%D9%83%D9%8A%20%D8%A3%D8%A8%D9%88%20%D8%A7%D9%84%D8%B9%D9%8A%D9%86%D9%8A%D9%86%20%D8%B4%D8%B9%D9%8A%D8%B4%D8%B9%20%F0%9F%8C%BA%20%D9%85%D9%86%20%D9%86%D9%88%D8%A7%D8%AF%D8%B1%20%D8%A7%D9%84%D9%85%D8%AC%D8%AF%20%20%D8%B5%D9%88%D8%AA%D9%8A%20mp3.mp3',
    ),
    RadioRecording(
      id: 'shuaisha_ahzab',
      reciterId: 'shuaisha',
      title: 'سورة الأحزاب ١–١٧ — السلسلة الذهبية',
      reciterName: 'الشيخ أبو العينين شعيشع',
      meta: 'تراث الإذاعة • بث مباشر MP3',
      durationLabel: '٢٨:١٧',
      audioUrl:
          'https://archive.org/download/abo_eleneen_202203/Ahzab%201-17%20-%2030%20Min.mp3',
    ),
    RadioRecording(
      id: 'ramadan_short_surahs',
      reciterId: 'ramadan',
      title: 'البروج والطارق والأعلى والغاشية والفجر',
      reciterName: 'الشيخ محمود محمد رمضان',
      meta: 'تلاوة إذاعية نادرة • بث مباشر MP3',
      durationLabel: '٢٩:٤٨',
      audioUrl: 'https://archive.org/download/14-9-2015_192/14-9-2015301436.mp3',
    ),
    RadioRecording(
      id: 'ramadan_evening',
      reciterId: 'ramadan',
      title: 'أمسية قرآنية خاشعة مسجلة',
      reciterName: 'الشيخ محمود محمد رمضان',
      meta: 'أرشيف الحفلات • بث مباشر MP3',
      durationLabel: '٢٢:٠٠',
      audioUrl:
          'https://archive.org/download/AhmadElbakryElkholy2-9-201215shwwal1433/2-9-2012151433..mp3',
    ),
    RadioRecording(
      id: 'bahtimi_ahzab',
      reciterId: 'bahtimi',
      title: 'سورة الأحزاب — من النوادر الخاشعة',
      reciterName: 'الشيخ كامل يوسف البهتيمي',
      meta: 'تراث الإذاعة • بث مباشر MP3',
      durationLabel: '٢٩:٣١',
      audioUrl:
          'https://archive.org/download/060-albahtimiy-surt-al-ahzab-mp-3/060%20%D8%B3%D9%88%D8%B1%D8%A9%20%D8%A7%D9%84%D8%A3%D8%AD%D8%B2%D8%A7%D8%A8%F0%9F%8C%BF%20%D9%85%D9%86%20%D8%A7%D9%84%D9%86%D9%88%D8%A7%D8%AF%D8%B1%20%D8%A7%D9%84%D8%B9%D8%AC%D9%8A%D8%A8%D8%A9%20%F0%9F%8C%BF%20%D9%84%D9%84%D8%B4%D9%8A%D8%AE%20%D8%A7%D9%84%D8%A8%D9%83%D9%91%D8%A7%D8%A1%20%20%D9%83%D8%A7%D9%85%D9%84%20%D9%8A%D9%88%D8%B3%D9%81%20%D8%A7%D9%84%D8%A8%D9%87%D8%AA%D9%8A%D9%85%D9%8A%20%20albahtimiy%20-%20surt%20AlAhzab%20%D8%B5%D9%88%D8%AA%D9%8A%20mp3.mp3',
    ),
    RadioRecording(
      id: 'fashni_rare',
      reciterId: 'fashni',
      title: 'تلاوة مجودة خاشعة من تراث الإذاعة',
      reciterName: 'الشيخ طه الفشني',
      meta: 'أرشيف archive.org • بث مباشر MP3',
      durationLabel: '١٣:٤٣',
      audioUrl:
          'https://archive.org/download/333-fachni/333%20_%20%D8%B7%D9%87%20%D8%A7%D9%84%D9%81%D8%B4%D9%86%D9%8A%20Fachni%20%20%20%D8%AA%D9%84%D8%A7%D9%88%D8%A7%D8%AA%20%D9%85%D9%82%D8%B7%D8%B9%20%20%D8%AA%D9%84%D8%A7%D9%88%D8%A9%20%D8%AE%D8%A7%D8%B4%D8%B9%D8%A9%20%D9%85%D8%AC%D9%88%D8%AF%D8%A9%20%D9%84%20%D8%A7%D9%84%D9%82%D8%A7%D8%B1%D8%A6%20.mp3',
    ),
    RadioRecording(
      id: 'shaashai_qamar',
      reciterId: 'shaashai',
      title: 'سورة القمر — تلاوة خاشعة',
      reciterName: 'الشيخ عبد الفتاح الشعشاعي',
      meta: 'أرشيف archive.org • بث مباشر MP3',
      durationLabel: '٢٢:٢٣',
      audioUrl:
          'https://archive.org/download/469469647646464969469649469469649_118/054.mp3',
    ),
  ];

  static const List<String> tasbeehPhrases = [
    'سبحان الله',
    'الحمد لله',
    'الله أكبر',
    'لا إله إلا الله',
    'أستغفر الله العظيم',
    'اللهم صلِّ على محمد',
    'لا حول ولا قوة إلا بالله',
    'سبحان الله وبحمده',
  ];

  static const List<DhikrCategory> adhkarCategories = [
    DhikrCategory(
      id: 'sabah',
      title: 'أذكار الصباح',
      subtitle: 'حرز وبركة لبدء اليوم',
      items: [
        DhikrItem(
          text:
              'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          reference: 'مسلم',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ.',
          targetCount: 1,
          reference: 'الترمذي',
        ),
        DhikrItem(
          text:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          targetCount: 3,
          reference: 'أبو داود والترمذي',
        ),
        DhikrItem(
          text:
              'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
          targetCount: 3,
          reference: 'أبو داود',
        ),
        DhikrItem(
          text: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
          targetCount: 1,
          reference: 'النسائي والحاكم',
        ),
        DhikrItem(
          text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
          targetCount: 100,
          reference: 'مسلم',
        ),
      ],
    ),
    DhikrCategory(
      id: 'masa',
      title: 'أذكار المساء',
      subtitle: 'طمأنينة وسكينة المساء',
      items: [
        DhikrItem(
          text:
              'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          reference: 'مسلم',
        ),
        DhikrItem(
          text:
              'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
          targetCount: 1,
          reference: 'الترمذي',
        ),
        DhikrItem(
          text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
          targetCount: 3,
          reference: 'مسلم',
        ),
        DhikrItem(
          text:
              'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
          targetCount: 3,
          reference: 'أبو داود والترمذي',
        ),
        DhikrItem(
          text: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.',
          targetCount: 10,
          reference: 'الطبراني',
        ),
      ],
    ),
    DhikrCategory(
      id: 'after_prayer',
      title: 'بعد الصلاة',
      subtitle: 'السنن المأثورة عقب السلام',
      items: [
        DhikrItem(
          text:
              'أَسْتَغْفِرُ اللَّهَ (ثلاثاً)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
          targetCount: 1,
          reference: 'مسلم',
        ),
        DhikrItem(
          text: 'سُبْحَانَ اللَّهِ.',
          targetCount: 33,
          reference: 'مسلم',
        ),
        DhikrItem(
          text: 'الْحَمْدُ لِلَّهِ.',
          targetCount: 33,
          reference: 'مسلم',
        ),
        DhikrItem(
          text: 'اللَّهُ أَكْبَرُ.',
          targetCount: 33,
          reference: 'مسلم',
        ),
        DhikrItem(
          text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
          targetCount: 1,
          reference: 'مسلم',
        ),
      ],
    ),
    DhikrCategory(
      id: 'sleep',
      title: 'أذكار النوم',
      subtitle: 'السكينة قبل المنام',
      items: [
        DhikrItem(
          text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
          targetCount: 1,
          reference: 'البخاري',
        ),
        DhikrItem(
          text: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
          targetCount: 3,
          reference: 'أبو داود',
        ),
        DhikrItem(
          text: 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، إِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
          targetCount: 1,
          reference: 'متفق عليه',
        ),
      ],
    ),
    DhikrCategory(
      id: 'wakeup',
      title: 'الاستيقاظ',
      subtitle: 'حمد الله عند القيام من النوم',
      items: [
        DhikrItem(
          text: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.',
          targetCount: 1,
          reference: 'البخاري',
        ),
        DhikrItem(
          text: 'الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ.',
          targetCount: 1,
          reference: 'الترمذي',
        ),
      ],
    ),
  ];

  /// مؤذنو إذاعة القرآن الكريم المصرية — روابط أذان MP3 حقيقية موثقة (HTTP 200).
  static const List<AdhanMuezzin> muezzins = [
    AdhanMuezzin(
      id: 'imran_adhan',
      nameAr: 'الشيخ محمد عمران',
      nameEn: 'Sheikh Muhammad Imran',
      titleAr: 'صيغة الأذان بجودة عالية',
      titleEn: 'High-quality Egyptian Radio Adhan',
      initials: 'م.ع',
      durationLabel: '٠٣:٠٥',
      audioUrl:
          'https://archive.org/download/easyconv.net-azan-mohamed-imran-256-kbps/easyconv.net%20-%20Azan%20Mohamed%20Imran%20%D8%B5%D9%8A%D8%BA%D8%A9%20%D8%A7%D9%84%D8%A3%D8%B0%D8%A7%D9%86%20%D9%85%D8%AD%D9%85%D8%AF%20%D8%B9%D9%85%D8%B1%D8%A7%D9%86%20%D8%AC%D9%88%D8%AF%D8%A9%20%D8%B9%D8%A7%D9%84%D9%8A%D8%A9%20%28256%20KBps%29.mp3',
    ),
    AdhanMuezzin(
      id: 'tobar_adhan',
      nameAr: 'الشيخ نصر الدين طوبار',
      nameEn: 'Sheikh Nasr El-Din Tobar',
      titleAr: 'أذان الفجر الخاشع',
      titleEn: 'Classic Fajr Adhan',
      initials: 'ن.ط',
      durationLabel: '٠٤:٤٧',
      audioUrl:
          'https://archive.org/download/20210125_20210125_1047/%D8%A7%D8%B0%D8%A7%D9%86%20%D8%A7%D9%84%D9%81%D8%AC%D8%B1%20%D9%84%D9%81%D8%B6%D9%8A%D9%84%D8%A9%20%D8%A7%D9%84%D8%B4%D9%8A%D8%AE%20%D9%86%D8%B5%D8%B1%20%D8%A7%D9%84%D8%AF%D9%8A%D9%86%20%D8%B7%D9%88%D8%A8%D8%A7%D8%B1%20%D8%B1%D8%AD%D9%85%D8%A9%20%D8%A7%D9%84%D9%84%D9%87.mp3',
    ),
    AdhanMuezzin(
      id: 'minshawi_adhan',
      nameAr: 'الشيخ محمد صديق المنشاوي',
      nameEn: 'Sheikh Muhammad Al-Minshawi',
      titleAr: 'أذان نادر من فترة الخمسينات',
      titleEn: 'Rare 1950s Radio Adhan',
      initials: 'م.م',
      durationLabel: '٠٣:١٠',
      audioUrl:
          'https://archive.org/download/20230209_20230209_1744/%D8%A7%D8%B0%D8%A7%D9%86%20%D9%86%D8%A7%D8%AF%D8%B1%20%D8%AC%D8%AF%D8%A7%20%D8%AA%D8%AE%D8%B4%D8%B9%20%D9%84%D9%87%20%D8%A7%D9%84%D9%82%D9%84%D9%88%D8%A8%20%D8%A8%D8%B5%D9%88%D8%AA%20%D8%A7%D9%84%D8%B4%D9%8A%D8%AE%20%D9%85%D8%AD%D9%85%D8%AF%20%D8%B5%D8%AF%D9%8A%D9%82%20%D8%A7%D9%84%D9%85%D9%86%D8%B4%D8%A7%D9%88%D9%8A%20%D9%85%D9%86%20%D9%81%D8%AA%D8%B1%D8%A9%20%D8%A7%D9%84%D8%AE%D9%85%D8%B3%D9%8A%D9%86%D8%A7%D8%AA.mp3',
    ),
    AdhanMuezzin(
      id: 'mustafa_adhan',
      nameAr: 'الشيخ مصطفى إسماعيل',
      nameEn: 'Sheikh Mustafa Ismail',
      titleAr: 'أذان تاريخي مسجل عام ١٩٤٨م',
      titleEn: 'Historic 1948 Recorded Adhan',
      initials: 'م.إ',
      durationLabel: '٠٦:٥٣',
      audioUrl: 'https://archive.org/download/Mustafa_Azan/01-Azan_Royalpalace_1948.mp3',
    ),
    AdhanMuezzin(
      id: 'ali_mahmoud_adhan',
      nameAr: 'الشيخ علي محمود',
      nameEn: 'Sheikh Ali Mahmoud',
      titleAr: 'أذان المدرسة المصرية الأصيلة',
      titleEn: 'Classic Cairo Adhan',
      initials: 'ع.م',
      durationLabel: '٠٢:٢٩',
      audioUrl:
          'https://archive.org/download/hanyelbaik1971_hotmail_201307/%25D8%25A3%25D8%25B0%25D8%25A7%25D9%2586%20%25D8%25A7%25D9%2584%25D8%25B4%25D9%258A%25D8%25AE%20%25D8%25B9%25D9%2584%25D9%258A%20%25D9%2585%25D8%25AD%25D9%2585%25D9%2588%25D8%25AF.mp3',
    ),
  ];

  static AdhanMuezzin muezzinById(String id) {
    for (final m in muezzins) {
      if (m.id == id) return m;
    }
    return muezzins.first;
  }

  static Reciter? reciterById(String id) {
    for (final r in reciters) {
      if (r.id == id) return r;
    }
    return null;
  }

  static List<RadioRecording> rareRecordingsForReciter(String reciterId) {
    return rareRecordings.where((r) => r.reciterId == reciterId).toList();
  }
}
