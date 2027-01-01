import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/dhikr_theme.dart';

/// خدمة التخزين المحلي الدائم لإعدادات المستخدم والختمة والسبحة والأذكار.
class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences? get prefs => _prefs;

  static const _kTheme = 'dhikr_theme_mode';
  static const _kLastPage = 'dhikr_last_page';
  static const _kBookmarks = 'dhikr_bookmarks';
  static const _kMushafFontSize = 'dhikr_mushaf_font_size';
  static const _kKeepAwake = 'dhikr_keep_awake';
  static const _kCityId = 'dhikr_city_id';
  static const _kAdhanPrefix = 'dhikr_adhan_';
  static const _kFavReciters = 'dhikr_fav_reciters';
  static const _kLastReciterId = 'dhikr_last_reciter_id';
  static const _kLastSurahNum = 'dhikr_last_surah_num';
  static const _kTasbeehTotal = 'dhikr_tasbeeh_total';
  static const _kTasbeehTotalDate = 'dhikr_tasbeeh_date';
  static const _kTasbeehCount = 'dhikr_tasbeeh_count';
  static const _kTasbeehTarget = 'dhikr_tasbeeh_target';
  static const _kTasbeehRound = 'dhikr_tasbeeh_round';
  static const _kTasbeehPhrase = 'dhikr_tasbeeh_phrase';

  DhikrThemeMode loadTheme() {
    final raw = _prefs?.getString(_kTheme);
    for (final m in DhikrThemeMode.values) {
      if (m.name == raw) return m;
    }
    return DhikrThemeMode.papyrus;
  }

  Future<void> saveTheme(DhikrThemeMode mode) async {
    await _prefs?.setString(_kTheme, mode.name);
  }

  int loadLastPage() => (_prefs?.getInt(_kLastPage) ?? 1).clamp(1, 604);
  Future<void> saveLastPage(int page) async => _prefs?.setInt(_kLastPage, page.clamp(1, 604));

  Set<int> loadBookmarks() {
    final list = _prefs?.getStringList(_kBookmarks);
    if (list == null) return {1};
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> saveBookmarks(Set<int> pages) async {
    await _prefs?.setStringList(_kBookmarks, pages.map((e) => e.toString()).toList());
  }

  double loadMushafFontSize() => (_prefs?.getDouble(_kMushafFontSize) ?? 20.0).clamp(15.0, 32.0);
  Future<void> saveMushafFontSize(double size) async =>
      _prefs?.setDouble(_kMushafFontSize, size.clamp(15.0, 32.0));

  bool loadKeepAwake() => _prefs?.getBool(_kKeepAwake) ?? true;
  Future<void> saveKeepAwake(bool v) async => _prefs?.setBool(_kKeepAwake, v);

  String loadCityId() => _prefs?.getString(_kCityId) ?? 'cairo';
  Future<void> saveCityId(String id) async => _prefs?.setString(_kCityId, id);

  bool loadAdhan(String key, bool fallback) => _prefs?.getBool('$_kAdhanPrefix$key') ?? fallback;
  Future<void> saveAdhan(String key, bool enabled) async =>
      _prefs?.setBool('$_kAdhanPrefix$key', enabled);

  Set<String> loadFavoriteReciters() {
    final list = _prefs?.getStringList(_kFavReciters);
    if (list == null) return {'imran', 'shuaisha', 'ramadan', 'rifaat', 'husary'};
    return list.toSet();
  }

  Future<void> saveFavoriteReciters(Set<String> ids) async =>
      _prefs?.setStringList(_kFavReciters, ids.toList());

  String loadLastReciterId() => _prefs?.getString(_kLastReciterId) ?? 'husary';
  Future<void> saveLastReciterId(String id) async => _prefs?.setString(_kLastReciterId, id);

  int loadLastSurahNumber() => (_prefs?.getInt(_kLastSurahNum) ?? 1).clamp(1, 114);
  Future<void> saveLastSurahNumber(int num) async =>
      _prefs?.setInt(_kLastSurahNum, num.clamp(1, 114));

  int loadTasbeehTotalToday(String todayKey) {
    final savedDate = _prefs?.getString(_kTasbeehTotalDate);
    if (savedDate != todayKey) return 0;
    return _prefs?.getInt(_kTasbeehTotal) ?? 0;
  }

  Future<void> saveTasbeehTotalToday(String todayKey, int total) async {
    await _prefs?.setString(_kTasbeehTotalDate, todayKey);
    await _prefs?.setInt(_kTasbeehTotal, total);
  }

  int loadTasbeehCount() => _prefs?.getInt(_kTasbeehCount) ?? 0;
  Future<void> saveTasbeehCount(int v) async => _prefs?.setInt(_kTasbeehCount, v);

  int loadTasbeehTarget() => _prefs?.getInt(_kTasbeehTarget) ?? 33;
  Future<void> saveTasbeehTarget(int v) async => _prefs?.setInt(_kTasbeehTarget, v);

  int loadTasbeehRound() => _prefs?.getInt(_kTasbeehRound) ?? 1;
  Future<void> saveTasbeehRound(int v) async => _prefs?.setInt(_kTasbeehRound, v);

  int loadTasbeehPhraseIndex() => _prefs?.getInt(_kTasbeehPhrase) ?? 0;
  Future<void> saveTasbeehPhraseIndex(int v) async => _prefs?.setInt(_kTasbeehPhrase, v);

  // اللغة
  static const _kLanguage = 'dhikr_language';
  String loadLanguageCode() => _prefs?.getString(_kLanguage) ?? 'ar';
  Future<void> saveLanguageCode(String code) async => _prefs?.setString(_kLanguage, code);

  // مؤذن الأذان (عام ولكل صلاة)
  static const _kMuezzinId = 'dhikr_muezzin_id';
  static const _kPrayerMuezzinPrefix = 'dhikr_muezzin_prayer_';
  String loadMuezzinId() => _prefs?.getString(_kMuezzinId) ?? 'imran_adhan';
  Future<void> saveMuezzinId(String id) async => _prefs?.setString(_kMuezzinId, id);
  String? loadMuezzinForPrayer(String prayerKey) =>
      _prefs?.getString('$_kPrayerMuezzinPrefix$prayerKey');
  Future<void> saveMuezzinForPrayer(String prayerKey, String id) async =>
      _prefs?.setString('$_kPrayerMuezzinPrefix$prayerKey', id);

  // الحساب المحلي
  static const _kSignedIn = 'dhikr_account_signed_in';
  static const _kUserName = 'dhikr_account_name';
  static const _kUserEmail = 'dhikr_account_email';

  bool loadSignedIn() => _prefs?.getBool(_kSignedIn) ?? false;
  String loadUserName() => _prefs?.getString(_kUserName) ?? '';
  String loadUserEmail() => _prefs?.getString(_kUserEmail) ?? '';

  Future<void> saveAccount({
    required bool signedIn,
    required String name,
    required String email,
  }) async {
    await _prefs?.setBool(_kSignedIn, signedIn);
    await _prefs?.setString(_kUserName, name);
    await _prefs?.setString(_kUserEmail, email);
  }

  // تلاوة آية الافتتاح «وذكّر» عند فتح التطبيق
  static const _kOpeningAyah = 'dhikr_opening_ayah_enabled';
  bool loadOpeningAyahEnabled() => _prefs?.getBool(_kOpeningAyah) ?? true;
  Future<void> saveOpeningAyahEnabled(bool v) async => _prefs?.setBool(_kOpeningAyah, v);
}
