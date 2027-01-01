/// لغات التطبيق المدعومة.
enum AppLanguage {
  ar('العربية', 'AR'),
  en('English', 'EN');

  const AppLanguage(this.label, this.shortCode);
  final String label;
  final String shortCode;

  bool get isRtl => this == AppLanguage.ar;
}

/// قاموس الترجمة الكامل للتطبيق (العربية والإنجليزية).
class AppStrings {
  const AppStrings(this.lang);

  final AppLanguage lang;
  bool get isAr => lang == AppLanguage.ar;

  String get appName => isAr ? 'ذِكر' : 'Dhikr';
  String get creatorName => isAr ? 'عبدالرحمن عيد' : 'Abdelrahman Eid';
  String get tagline => isAr
      ? 'المصحف • مواقيت الصلاة • قراء الإذاعة • الأذكار'
      : 'Quran • Prayer Times • Egyptian Reciters • Adhkar';
  String get copyright => isAr
      ? '© جميع الحقوق محفوظة — عبدالرحمن عيد'
      : '© All Rights Reserved — Abdelrahman Eid';
  String get designedBy => isAr
      ? 'تصميم وتطوير: عبدالرحمن عيد'
      : 'Designed & Developed by Abdelrahman Eid';
  String get version => isAr ? 'الإصدار 1.2.0' : 'Version 1.2.0';

  // شريط التنقل
  String get navHome => isAr ? 'الرئيسية' : 'Home';
  String get navQuran => isAr ? 'المصحف' : 'Quran';
  String get navAudio => isAr ? 'الصوتيات' : 'Audio';
  String get navAdhkar => isAr ? 'الأذكار' : 'Adhkar';
  String get navPrayers => isAr ? 'المواقيت' : 'Prayers';
  String get navSettings => isAr ? 'الإعدادات' : 'Settings';

  // الرئيسية
  String get nextPrayer => isAr ? 'الصلاة القادمة' : 'Next Prayer';
  String get authorityShort => isAr ? 'المساحة' : 'EG Survey';
  String get authorityFull => isAr
      ? 'الهيئة المصرية العامة للمساحة'
      : 'Egyptian General Authority of Survey';
  String get continueQuran => isAr ? 'استكمال المصحف' : 'Continue Reading';
  String get lastRecitation => isAr ? 'آخر تلاوة' : 'Last Recitation';
  String get radioReciters => isAr ? 'قراء الإذاعة' : 'Radio Reciters';
  String get dailyDhikrSection => isAr ? 'وِرد الذكر اليومي' : 'Daily Remembrance';
  String get viewAll => isAr ? 'عرض الكل' : 'View All';
  String get morning => isAr ? 'الصباح' : 'Morning';
  String get evening => isAr ? 'المساء' : 'Evening';
  String get adhkarWord => isAr ? 'أذكار' : 'Adhkar';
  String get tasbeehWord => isAr ? 'السبحة' : 'Tasbeeh';
  String get dhikrOfDay => isAr ? 'ذكر اليوم' : 'Dhikr of the Day';
  String get dhikrOfDaySub => isAr
      ? 'متفق عليه — كلمتان خفيفتان على اللسان ثقيلتان في الميزان'
      : 'Agreed upon — light on the tongue, heavy on the scale';
  String get pageLabel => isAr ? 'صفحة' : 'Page';
  String get ofLabel => isAr ? 'من' : 'of';
  String get juzLabel => isAr ? 'الجزء' : 'Juz';
  String get juzShort => isAr ? 'ج' : 'Juz';

  // أسماء الصلوات
  String prayerName(String key) {
    switch (key) {
      case 'fajr':
        return isAr ? 'الفجر' : 'Fajr';
      case 'shuruq':
        return isAr ? 'الشروق' : 'Sunrise';
      case 'dhuhr':
        return isAr ? 'الظهر' : 'Dhuhr';
      case 'asr':
        return isAr ? 'العصر' : 'Asr';
      case 'maghrib':
        return isAr ? 'المغرب' : 'Maghrib';
      default:
        return isAr ? 'العشاء' : 'Isha';
    }
  }

  String cityName(String id, String arName) {
    if (isAr) return arName;
    const map = {
      'cairo': 'Cairo',
      'giza': 'Giza',
      'alex': 'Alexandria',
      'mansoura': 'Mansoura',
      'tanta': 'Tanta',
      'portsaid': 'Port Said',
      'suez': 'Suez',
      'ismailia': 'Ismailia',
      'zagazig': 'Zagazig',
      'minya': 'Minya',
      'asyut': 'Asyut',
      'sohag': 'Sohag',
      'luxor': 'Luxor',
      'aswan': 'Aswan',
    };
    return map[id] ?? arName;
  }

  // المصحف
  String get indexAndSearch => isAr ? 'الفهرس والبحث' : 'Index & Search';
  String get fontBtn => isAr ? 'الخط' : 'Font';
  String get copyBtn => isAr ? 'نسخ' : 'Copy';
  String get listenBtn => isAr ? 'استماع' : 'Listen';
  String get savedBtn => isAr ? 'محفوظة' : 'Saved';
  String get bookmarkBtn => isAr ? 'علامة' : 'Mark';
  String get prevBtn => isAr ? 'السابقة' : 'Prev';
  String get nextBtn => isAr ? 'التالية' : 'Next';
  String get surahsTab => isAr ? 'السور' : 'Surahs';
  String get juzsTab => isAr ? 'الأجزاء' : 'Juz';
  String get bookmarksTab => isAr ? 'العلامات' : 'Bookmarks';
  String get searchTab => isAr ? 'بحث' : 'Search';
  String get searchSurahHint => isAr ? 'ابحث باسم السورة...' : 'Search surah name...';
  String get searchAyahHint =>
      isAr ? 'ابحث بكلمة داخل القرآن الكريم...' : 'Search Arabic words in the Quran...';
  String get readingSettings => isAr ? 'إعدادات القراءة' : 'Reading Settings';
  String get quranFontSize => isAr ? 'حجم خط المصحف' : 'Quran Font Size';
  String get keepScreenAwake =>
      isAr ? 'منع انطفاء الشاشة أثناء القراءة' : 'Keep screen awake while reading';
  String get noBookmarks => isAr ? 'لا توجد علامات مرجعية محفوظة بعد' : 'No saved bookmarks yet';
  String get searchMinChars =>
      isAr ? 'اكتب حرفين على الأقل للبحث في الآيات' : 'Type at least 2 characters to search';
  String get noResults => isAr ? 'لا توجد نتائج مطابقة' : 'No matching results';
  String get copiedPageMsg => isAr ? 'تم نسخ آيات الصفحة' : 'Page verses copied to clipboard';

  // الصوتيات
  String get audioTitle => isAr ? 'دولة التلاوة المصرية' : 'Egyptian Recitation Heritage';
  String get audioSubtitle => isAr
      ? 'بث مباشر موثق لأعلام إذاعة القرآن الكريم'
      : 'Verified live streaming from Egyptian Radio masters';
  String get recitersTab => isAr ? 'القراء' : 'Reciters';
  String get rareTab => isAr ? 'حفلات نادرة' : 'Rare Live';
  String get favoritesTab => isAr ? 'المفضلة' : 'Favorites';
  String get noRecitersFound =>
      isAr ? 'لا يوجد قراء في هذا التصنيف حالياً' : 'No reciters in this filter';
  String get repeatLabel => isAr ? 'تكرار' : 'Repeat';
  String get repeatOnLabel => isAr ? 'تكرار مفعّل' : 'Repeat On';
  String get sleepTimerLabel => isAr ? 'مؤقت نوم' : 'Sleep Timer';
  String get minShort => isAr ? 'د' : 'm';

  String tagLabel(String enumName, String arLabel) {
    if (isAr) return arLabel;
    switch (enumName) {
      case 'all':
        return 'All';
      case 'murattal':
        return 'Murattal';
      case 'mujawwad':
        return 'Mujawwad';
      case 'muallim':
        return 'Muallim';
      case 'radio':
        return 'Radio Heritage';
      case 'live':
        return 'Rare Live';
      default:
        return arLabel;
    }
  }

  // الأذكار والسبحة
  String get adhkarTitle => isAr ? 'الأذكار والسبحة' : 'Adhkar & Tasbeeh';
  String get todayTotal => isAr ? 'اليوم' : 'Today';
  String get electronicTasbeeh => isAr ? 'السبحة الإلكترونية' : 'Digital Tasbeeh';
  String get dailyAdhkar => isAr ? 'الأذكار اليومية' : 'Daily Adhkar';
  String get tapToCount => isAr ? 'اضغط للتسبيح' : 'Tap to count';
  String get openCount => isAr ? 'مفتوح' : 'Open';
  String get openCountLabel => isAr ? 'عدّ مفتوح' : 'Free count';
  String get roundLabel => isAr ? 'الدورة' : 'Round';
  String get resetBtn => isAr ? 'تصفير' : 'Reset';
  String get roundDone => isAr ? 'تقبّل الله • اكتملت الدورة' : 'Accepted • Round Completed';
  String get resetCounters => isAr ? 'إعادة العد' : 'Reset';
  String get remainingWord => isAr ? 'المتبقي' : 'Left';
  String get doneWord => isAr ? 'تم' : 'Done';
  String get narratedBy => isAr ? 'رواه' : 'Source:';

  String adhkarCategoryTitle(String id, String arTitle) {
    if (isAr) return arTitle;
    switch (id) {
      case 'sabah':
        return 'Morning';
      case 'masa':
        return 'Evening';
      case 'after_prayer':
        return 'After Prayer';
      case 'sleep':
        return 'Before Sleep';
      case 'wakeup':
        return 'Waking Up';
      default:
        return arTitle;
    }
  }

  // المواقيت
  String get prayersTitle => isAr ? 'مواقيت الصلاة' : 'Prayer Times';
  String get upcomingBadge => isAr ? 'القادمة' : 'Next';

  // الإعدادات وتسجيل الدخول والمؤذنين
  String get settingsTitle => isAr ? 'الإعدادات' : 'Settings';
  String get settingsSubtitle =>
      isAr ? 'الحساب، اللغة، المؤذن، والمظهر' : 'Account, language, muezzin & appearance';
  String get accountSection => isAr ? 'الحساب وتسجيل الدخول' : 'Account & Sign In';
  String get signInTitle => isAr ? 'تسجيل الدخول' : 'Sign In';
  String get signInSubtitle => isAr
      ? 'احفظ اسمك وملفك الشخصي محلياً على جهازك (جاهز للربط السحابي لاحقاً)'
      : 'Save your local profile on this device (ready for cloud sync later)';
  String get fullNameHint => isAr ? 'الاسم الكامل' : 'Full Name';
  String get emailHint => isAr ? 'البريد الإلكتروني' : 'Email Address';
  String get signInBtn => isAr ? 'تسجيل الدخول' : 'Sign In';
  String get signOutBtn => isAr ? 'تسجيل الخروج' : 'Sign Out';
  String get signedInAs => isAr ? 'مرحباً بك' : 'Welcome';
  String get localAccountNote => isAr
      ? 'حساب محلي محفوظ على جهازك فقط — لا تُرسل بياناتك لأي خادم.'
      : 'Local profile stored on device only — no data sent to any server.';
  String get languageSection => isAr ? 'اللغة / Language' : 'Language / اللغة';
  String get appearanceSection => isAr ? 'مظهر الزجاج السائل' : 'Liquid Glass Theme';
  String get adhanMuezzinSection =>
      isAr ? 'صوت الأذان — مؤذنو الإذاعة' : 'Adhan Voice — Radio Muezzins';
  String get adhanMuezzinHint => isAr
      ? 'اختر المؤذن واستمع لمعاينة حية للأذان من تسجيلات الإذاعة الموثقة.'
      : 'Choose a muezzin and preview real verified Egyptian Radio Adhan audio.';
  String get previewBtn => isAr ? 'معاينة' : 'Preview';
  String get selectedBadge => isAr ? 'مختار' : 'Selected';
  String get adhanNote => isAr
      ? 'ملاحظة: يتم تشغيل صوت المؤذن المختار مباشرة داخل التطبيق للمعاينة، وتعمل التنبيهات المحلية في مواقيت الصلاة حسب إعدادات النظام.'
      : 'Note: The selected muezzin plays live inside the app; OS prayer reminders trigger according to your device notification settings.';
  String get locationSection => isAr ? 'المحافظة وطريقة الحساب' : 'City & Calculation Method';
  String get aboutSection => isAr ? 'حول التطبيق وحقوق الملكية' : 'About & Copyright';
  String get privacyPolicy => isAr ? 'سياسة الخصوصية' : 'Privacy Policy';

  String themeLabel(String enumName, String arLabel) {
    if (isAr) return arLabel;
    switch (enumName) {
      case 'papyrus':
        return 'Papyrus';
      case 'light':
        return 'Soft Light';
      case 'night':
        return 'Cairo Night';
      default:
        return arLabel;
    }
  }
}
