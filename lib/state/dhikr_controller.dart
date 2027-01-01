import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/localization/app_strings.dart';
import '../core/theme/dhikr_theme.dart';
import '../core/utils/arabic_format.dart';
import '../core/utils/prayer_calculator.dart';
import '../data/dhikr_catalog.dart';
import '../data/quran_repository.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

/// وحدة التحكم المركزية الفائقة الخفة لتطبيق «ذِكر».
/// تفصل نبضة الساعة (`clockNotifier`) عن إعادة بناء الشاشات لضمان سلاسة 60/120fps.
class DhikrController extends ChangeNotifier {
  DhikrController({this.enablePlatformPlugins = true}) {
    for (final cat in DhikrCatalog.adhkarCategories) {
      for (var i = 0; i < cat.items.length; i++) {
        _dhikrRemaining['${cat.id}-$i'] = cat.items[i].targetCount;
      }
    }
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final t = DateTime.now();
      _now = t;
      clockNotifier.value = t;
      if (_sleepTimerRemaining != null) {
        final next = _sleepTimerRemaining! - const Duration(seconds: 1);
        if (next <= Duration.zero) {
          _sleepTimerRemaining = null;
          pauseAudio();
          notifyListeners();
        } else {
          _sleepTimerRemaining = next;
        }
      }
    });
  }

  final bool enablePlatformPlugins;

  /// مُشعِر مستقل للعداد التنازلي — لا يعيد بناء الشاشات الأخرى كل ثانية!
  final ValueNotifier<DateTime> clockNotifier = ValueNotifier<DateTime>(DateTime.now());

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  bool _bootstrapped = false;

  // الصوت الفعلي
  AudioPlayer? _audioPlayer;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  bool _isBuffering = false;
  bool _isPlaying = false;
  bool _repeatEnabled = false;
  double _playbackSpeed = 1.0;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration? _sleepTimerRemaining;
  String? _audioError;
  String? _activeUrl;
  String _activeReciterId = 'husary';
  int _activeSurahNumber = 1;
  int _activeMoshafIndex = 0;
  bool _isPlayingRareRecording = false;
  String _currentReciterName = 'الشيخ محمود خليل الحصري';
  String _currentTrackTitle = 'سُورَةُ ٱلْفَاتِحَةِ — مرتل';
  String _currentTrackDuration = '٠١:٠٠';
  int _lastPositionNotifyMs = 0;

  // اللغة والمظهر والتنقل
  AppLanguage _language = AppLanguage.ar;
  DhikrThemeMode _themeMode = DhikrThemeMode.papyrus;
  int _activeTab = 0;

  // الحساب المحلي وتسجيل الدخول
  bool _isSignedIn = false;
  String _userName = '';
  String _userEmail = '';

  // المؤذن الافتراضي ولكل صلاة
  String _selectedMuezzinId = 'imran_adhan';
  final Map<String, String> _prayerMuezzins = {};

  // المصحف
  int _mushafPage = 1;
  double _mushafFontSize = 20.0;
  bool _keepScreenAwake = true;
  bool _openingAyahEnabled = true;
  final ValueNotifier<bool> openingAyahFinished = ValueNotifier<bool>(false);
  AudioPlayer? _openingPlayer;
  StreamSubscription<PlayerState>? _openingDoneSub;
  Set<int> _bookmarkedPages = {1};

  // الصوتيات
  int _audioSubTab = 0;
  RecitationTag _audioFilter = RecitationTag.all;
  Set<String> _favoriteReciters = {'imran', 'shuaisha', 'ramadan', 'rifaat', 'husary'};

  // الأذكار والسبحة
  int _adhkarSubTab = 0;
  int _selectedPhraseIndex = 0;
  int _tasbeehCount = 0;
  int _tasbeehTarget = 33;
  int _tasbeehRound = 1;
  int _tasbeehTotalToday = 0;
  bool _roundJustCompleted = false;
  String _activeDhikrCategoryId = 'sabah';
  final Map<String, int> _dhikrRemaining = {};

  // مواقيت الصلاة
  String _cityId = 'cairo';
  final Map<String, bool> _adhanEnabled = {
    'fajr': true,
    'shuruq': false,
    'dhuhr': true,
    'asr': true,
    'maghrib': true,
    'isha': true,
  };

  String get _todayKey => '${_now.year}-${_now.month}-${_now.day}';

  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    try {
      await QuranRepository.instance.ensureLoaded();
    } catch (_) {}

    if (enablePlatformPlugins) {
      try {
        final storage = StorageService.instance;
        await storage.init();

        _themeMode = storage.loadTheme();
        _language = storage.loadLanguageCode() == 'en' ? AppLanguage.en : AppLanguage.ar;
        _selectedMuezzinId = storage.loadMuezzinId();
        for (final k in _adhanEnabled.keys) {
          final specific = storage.loadMuezzinForPrayer(k);
          if (specific != null && specific.isNotEmpty) {
            _prayerMuezzins[k] = specific;
          }
        }
        _isSignedIn = storage.loadSignedIn();
        _userName = storage.loadUserName();
        _userEmail = storage.loadUserEmail();
        _mushafPage = storage.loadLastPage();
        _bookmarkedPages = storage.loadBookmarks();
        _mushafFontSize = storage.loadMushafFontSize();
        _keepScreenAwake = storage.loadKeepAwake();
        _openingAyahEnabled = storage.loadOpeningAyahEnabled();
        if (_openingAyahEnabled) {
          unawaited(_playOpeningAyah());
        } else {
          openingAyahFinished.value = true;
        }
        _cityId = storage.loadCityId();
        for (final k in _adhanEnabled.keys.toList()) {
          _adhanEnabled[k] = storage.loadAdhan(k, _adhanEnabled[k] ?? false);
        }
        _favoriteReciters = storage.loadFavoriteReciters();
        _activeReciterId = storage.loadLastReciterId();
        _activeSurahNumber = storage.loadLastSurahNumber();
        _tasbeehTotalToday = storage.loadTasbeehTotalToday(_todayKey);
        _tasbeehCount = storage.loadTasbeehCount();
        _tasbeehTarget = storage.loadTasbeehTarget();
        _tasbeehRound = storage.loadTasbeehRound();
        _selectedPhraseIndex = storage
            .loadTasbeehPhraseIndex()
            .clamp(0, DhikrCatalog.tasbeehPhrases.length - 1);

        final reciter = DhikrCatalog.reciterById(_activeReciterId);
        if (reciter != null && reciter.hasDirectMoshaf) {
          final moshaf = reciter.moshafStreams.first;
          _currentReciterName = reciter.name;
          final surah = QuranRepository.instance.isLoaded &&
                  _activeSurahNumber <= QuranRepository.instance.surahs.length
              ? QuranRepository.instance.surahs[_activeSurahNumber - 1].name
              : 'سورة ${ArabicFormat.digits(_activeSurahNumber)}';
          _currentTrackTitle = '$surah — ${moshaf.label}';
        }

        _initAudioPlayer();
        await PrayerNotificationService.instance.init();
        await _rescheduleAdhan();
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> _rescheduleAdhan() async {
    if (!enablePlatformPlugins) return;
    await PrayerNotificationService.instance.rescheduleDailyPrayers(
      city: currentCity,
      enabledPrayers: _adhanEnabled,
      muezzinIdForPrayer: (key) => muezzinIdForPrayer(key),
    );
  }

  void _initAudioPlayer() {
    if (!enablePlatformPlugins || _audioPlayer != null) return;
    final player = AudioPlayer();
    _audioPlayer = player;

    _playerStateSub = player.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isBuffering = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;

      if (state.processingState == ProcessingState.completed) {
        if (_repeatEnabled) {
          player.seek(Duration.zero);
          player.play();
        } else if (!_isPlayingRareRecording) {
          playNextSurah();
        } else {
          _isPlaying = false;
          _position = Duration.zero;
        }
      }
      notifyListeners();
    });

    // تقليل تحديثات الموضع الصوتي (مرة واحدة في الثانية بدل 5 مرات) لأداء سلس!
    _positionSub = player.positionStream.listen((pos) {
      _position = pos;
      final ms = pos.inMilliseconds;
      if ((ms - _lastPositionNotifyMs).abs() >= 900) {
        _lastPositionNotifyMs = ms;
        notifyListeners();
      }
    });

    _durationSub = player.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        _currentTrackDuration = formatDuration(dur);
        notifyListeners();
      }
    });
  }

  // ===== قراءات الحالة =====
  DateTime get now => _now;
  DhikrThemeMode get themeMode => _themeMode;
  DhikrPalette get palette => DhikrPalette.of(_themeMode);
  int get activeTab => _activeTab;

  int get mushafPage => _mushafPage;
  double get mushafFontSize => _mushafFontSize;
  bool get keepScreenAwake => _keepScreenAwake;
  bool isPageBookmarked(int page) => _bookmarkedPages.contains(page);
  List<int> get sortedBookmarks => (_bookmarkedPages.toList()..sort());

  int get audioSubTab => _audioSubTab;
  RecitationTag get audioFilter => _audioFilter;
  Set<String> get favoriteReciters => Set.unmodifiable(_favoriteReciters);
  String get currentReciterName => _currentReciterName;
  String get currentTrackTitle => _currentTrackTitle;
  String get currentTrackDuration => _currentTrackDuration;
  String get activeReciterId => _activeReciterId;
  int get activeSurahNumber => _activeSurahNumber;
  int get activeMoshafIndex => _activeMoshafIndex;
  bool get isPlayingRareRecording => _isPlayingRareRecording;
  bool get isPlaying => _isPlaying;
  bool get isBuffering => _isBuffering;
  bool get repeatEnabled => _repeatEnabled;
  double get playbackSpeed => _playbackSpeed;
  Duration get position => _position;
  Duration get duration => _duration;
  Duration? get sleepTimerRemaining => _sleepTimerRemaining;
  String? get audioError => _audioError;
  double get playbackProgress {
    if (_duration.inMilliseconds <= 0) return 0.0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);
  }

  int get adhkarSubTab => _adhkarSubTab;
  int get selectedPhraseIndex => _selectedPhraseIndex;
  int get tasbeehCount => _tasbeehCount;
  int get tasbeehTarget => _tasbeehTarget;
  int get tasbeehRound => _tasbeehRound;
  int get tasbeehTotalToday => _tasbeehTotalToday;
  bool get roundJustCompleted => _roundJustCompleted;
  String get activeDhikrCategoryId => _activeDhikrCategoryId;

  String get cityId => _cityId;
  EgyptianCity get currentCity => DhikrCatalog.cities.firstWhere(
        (c) => c.id == _cityId,
        orElse: () => DhikrCatalog.cities.first,
      );
  DailyPrayerTimes get todayPrayers => EgyptianPrayerCalculator.compute(_now, currentCity);
  bool isAdhanEnabled(String key) => _adhanEnabled[key] ?? false;

  int remainingForDhikr(String categoryId, int index, int fallback) =>
      _dhikrRemaining['$categoryId-$index'] ?? fallback;

  static String formatDuration(Duration d) {
    final totalMin = d.inMinutes;
    final secs = d.inSeconds % 60;
    if (totalMin >= 60) {
      final h = totalMin ~/ 60;
      final m = totalMin % 60;
      return ArabicFormat.digits(
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
      );
    }
    return ArabicFormat.digits(
      '${totalMin.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
    );
  }

  // ===== اللغة والحساب والمؤذن =====
  AppLanguage get language => _language;
  AppStrings get strings => AppStrings(_language);
  bool get isAr => _language.isRtl;

  bool get isSignedIn => _isSignedIn;
  String get userName => _userName;
  String get userEmail => _userEmail;

  String get selectedMuezzinId => _selectedMuezzinId;
  AdhanMuezzin get selectedMuezzin => DhikrCatalog.muezzinById(_selectedMuezzinId);

  String muezzinIdForPrayer(String prayerKey) =>
      _prayerMuezzins[prayerKey] ?? _selectedMuezzinId;

  AdhanMuezzin muezzinForPrayer(String prayerKey) =>
      DhikrCatalog.muezzinById(muezzinIdForPrayer(prayerKey));

  void setLanguage(AppLanguage lang) {
    _language = lang;
    HapticFeedback.selectionClick();
    if (enablePlatformPlugins) StorageService.instance.saveLanguageCode(lang.name);
    notifyListeners();
  }

  Future<void> signIn({required String name, required String email}) async {
    _isSignedIn = true;
    _userName = name.trim();
    _userEmail = email.trim();
    HapticFeedback.lightImpact();
    if (enablePlatformPlugins) {
      await StorageService.instance.saveAccount(
        signedIn: true,
        name: _userName,
        email: _userEmail,
      );
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    _isSignedIn = false;
    _userName = '';
    _userEmail = '';
    HapticFeedback.selectionClick();
    if (enablePlatformPlugins) {
      await StorageService.instance.saveAccount(signedIn: false, name: '', email: '');
    }
    notifyListeners();
  }

  Future<void> setMuezzinForPrayer({
    required String prayerKey,
    required AdhanMuezzin muezzin,
    bool applyToAll = false,
  }) async {
    HapticFeedback.selectionClick();
    if (applyToAll) {
      _selectedMuezzinId = muezzin.id;
      for (final k in _adhanEnabled.keys) {
        _prayerMuezzins[k] = muezzin.id;
        if (enablePlatformPlugins) {
          await StorageService.instance.saveMuezzinForPrayer(k, muezzin.id);
        }
      }
      if (enablePlatformPlugins) {
        await StorageService.instance.saveMuezzinId(muezzin.id);
      }
    } else {
      _prayerMuezzins[prayerKey] = muezzin.id;
      if (enablePlatformPlugins) {
        await StorageService.instance.saveMuezzinForPrayer(prayerKey, muezzin.id);
      }
    }
    await _rescheduleAdhan();
    notifyListeners();
  }

  Future<void> previewMuezzin(AdhanMuezzin muezzin) async {
    _isPlayingRareRecording = true;
    _currentReciterName = isAr ? muezzin.nameAr : muezzin.nameEn;
    _currentTrackTitle = isAr ? muezzin.titleAr : muezzin.titleEn;
    _currentTrackDuration = muezzin.durationLabel;
    await _startStreamUrl(muezzin.audioUrl);
  }

  Future<void> sendTestAdhanNotification(String prayerKey) async {
    final muezzin = muezzinForPrayer(prayerKey);
    final label = strings.prayerName(prayerKey);
    await PrayerNotificationService.instance.sendTestAdhan(
      muezzin: muezzin,
      prayerLabel: label,
      cityName: currentCity.name,
    );
  }

  // ===== المظهر والتنقل =====
  void setThemeMode(DhikrThemeMode mode) {
    _themeMode = mode;
    if (enablePlatformPlugins) StorageService.instance.saveTheme(mode);
    notifyListeners();
  }

  void setActiveTab(int index) {
    if (_activeTab == index) return;
    _activeTab = index;
    _syncWakelock();
    notifyListeners();
  }

  void _syncWakelock() {
    if (!enablePlatformPlugins || kIsWeb) return;
    try {
      if (_activeTab == 1 && _keepScreenAwake) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {}
  }

  // ===== المصحف =====
  void setMushafPage(int page) {
    final clamped = page.clamp(1, 604);
    if (_mushafPage == clamped) return;
    _mushafPage = clamped;
    if (enablePlatformPlugins) StorageService.instance.saveLastPage(_mushafPage);
    notifyListeners();
  }

  void setMushafFontSize(double size) {
    _mushafFontSize = size.clamp(16.0, 30.0);
    if (enablePlatformPlugins) StorageService.instance.saveMushafFontSize(_mushafFontSize);
    notifyListeners();
  }

  void toggleKeepScreenAwake() {
    _keepScreenAwake = !_keepScreenAwake;
    if (enablePlatformPlugins) StorageService.instance.saveKeepAwake(_keepScreenAwake);
    _syncWakelock();
    notifyListeners();
  }

  void toggleBookmark(int page) {
    if (_bookmarkedPages.contains(page)) {
      _bookmarkedPages.remove(page);
    } else {
      _bookmarkedPages.add(page);
    }
    HapticFeedback.lightImpact();
    if (enablePlatformPlugins) StorageService.instance.saveBookmarks(_bookmarkedPages);
    notifyListeners();
  }

  // ===== الصوتيات الفعلية =====
  void setAudioSubTab(int index) {
    _audioSubTab = index;
    notifyListeners();
  }

  void setAudioFilter(RecitationTag tag) {
    _audioFilter = tag;
    notifyListeners();
  }

  void toggleFavoriteReciter(String id) {
    if (_favoriteReciters.contains(id)) {
      _favoriteReciters.remove(id);
    } else {
      _favoriteReciters.add(id);
    }
    HapticFeedback.selectionClick();
    if (enablePlatformPlugins) StorageService.instance.saveFavoriteReciters(_favoriteReciters);
    notifyListeners();
  }

  Future<void> playSurahStream({
    required Reciter reciter,
    required int moshafIndex,
    required int surahNumber,
  }) async {
    if (reciter.moshafStreams.isEmpty) return;
    final safeIdx = moshafIndex.clamp(0, reciter.moshafStreams.length - 1);
    final moshaf = reciter.moshafStreams[safeIdx];
    if (!moshaf.supportsSurah(surahNumber)) {
      _audioError = 'هذه السورة غير متوفرة في هذا التسجيل للقارئ';
      notifyListeners();
      return;
    }

    final surahTitle = QuranRepository.instance.isLoaded &&
            surahNumber >= 1 &&
            surahNumber <= QuranRepository.instance.surahs.length
        ? QuranRepository.instance.surahs[surahNumber - 1].name
        : 'سورة رقم ${ArabicFormat.digits(surahNumber)}';

    _activeReciterId = reciter.id;
    _activeMoshafIndex = safeIdx;
    _activeSurahNumber = surahNumber;
    _isPlayingRareRecording = false;
    _currentReciterName = reciter.name;
    _currentTrackTitle = '$surahTitle — ${moshaf.label}';
    _currentTrackDuration = '٠٠:٠٠';

    if (enablePlatformPlugins) {
      StorageService.instance.saveLastReciterId(reciter.id);
      StorageService.instance.saveLastSurahNumber(surahNumber);
    }

    await _startStreamUrl(moshaf.urlForSurah(surahNumber));
  }

  Future<void> playRareRecording(RadioRecording recording) async {
    _activeReciterId = recording.reciterId;
    _isPlayingRareRecording = true;
    _currentReciterName = recording.reciterName;
    _currentTrackTitle = recording.title;
    _currentTrackDuration = recording.durationLabel;
    await _startStreamUrl(recording.audioUrl);
  }

  bool get openingAyahEnabled => _openingAyahEnabled;

  void toggleOpeningAyah() {
    _openingAyahEnabled = !_openingAyahEnabled;
    if (enablePlatformPlugins) {
      StorageService.instance.saveOpeningAyahEnabled(_openingAyahEnabled);
    }
    if (!_openingAyahEnabled) {
      _stopAndDisposeOpeningPlayer();
    }
    notifyListeners();
  }

  void skipOpeningAyah() {
    if (!openingAyahFinished.value) {
      openingAyahFinished.value = true;
    }
    unawaited(_stopAndDisposeOpeningPlayer());
  }

  Future<void> _playOpeningAyah() async {
    if (!enablePlatformPlugins || !_openingAyahEnabled) {
      openingAyahFinished.value = true;
      return;
    }
    try {
      await _stopAndDisposeOpeningPlayer();
      final player = AudioPlayer();
      _openingPlayer = player;
      _openingDoneSub = player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          openingAyahFinished.value = true;
          unawaited(_stopAndDisposeOpeningPlayer());
        }
      });
      await player.setAsset('assets/audio/opening_minshawi_51_55.mp3');
      await player.play();
    } catch (_) {
      openingAyahFinished.value = true;
      await _stopAndDisposeOpeningPlayer();
    }
  }

  Future<void> _stopAndDisposeOpeningPlayer() async {
    final sub = _openingDoneSub;
    _openingDoneSub = null;
    await sub?.cancel();
    final player = _openingPlayer;
    _openingPlayer = null;
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
      try {
        await player.dispose();
      } catch (_) {}
    }
  }

  Future<void> _startStreamUrl(String url) async {
    unawaited(_stopAndDisposeOpeningPlayer());
    _activeUrl = url;
    _audioError = null;
    _position = Duration.zero;
    _duration = Duration.zero;
    _isBuffering = true;
    notifyListeners();

    if (!enablePlatformPlugins) {
      _isBuffering = false;
      _isPlaying = true;
      notifyListeners();
      return;
    }

    try {
      _initAudioPlayer();
      final player = _audioPlayer!;
      await player.setUrl(url);
      await player.setSpeed(_playbackSpeed);
      await player.play();
    } catch (_) {
      _isBuffering = false;
      _isPlaying = false;
      _audioError = 'تعذّر تشغيل البث. تأكد من الاتصال بالإنترنت وحاول مرة أخرى.';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    HapticFeedback.selectionClick();
    if (!enablePlatformPlugins) {
      _isPlaying = !_isPlaying;
      notifyListeners();
      return;
    }

    if (_audioPlayer == null || _activeUrl == null) {
      final reciter = DhikrCatalog.reciterById(_activeReciterId) ??
          DhikrCatalog.reciterById('husary')!;
      if (reciter.hasDirectMoshaf) {
        final targetSurah = reciter.moshafStreams.first.supportsSurah(_activeSurahNumber)
            ? _activeSurahNumber
            : reciter.moshafStreams.first.sortedSurahs.first;
        await playSurahStream(
          reciter: reciter,
          moshafIndex: 0,
          surahNumber: targetSurah,
        );
      } else {
        await playRareRecording(DhikrCatalog.rareRecordings.first);
      }
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer!.pause();
      } else {
        _audioError = null;
        await _audioPlayer!.play();
      }
    } catch (_) {
      _audioError = 'تعذّر استئناف التشغيل. تحقق من الاتصال بالإنترنت.';
      notifyListeners();
    }
  }

  Future<void> pauseAudio() async {
    if (!enablePlatformPlugins) {
      _isPlaying = false;
      notifyListeners();
      return;
    }
    try {
      await _audioPlayer?.pause();
    } catch (_) {}
  }

  Future<void> seekAudio(Duration target) async {
    if (!enablePlatformPlugins) {
      _position = target;
      notifyListeners();
      return;
    }
    try {
      await _audioPlayer?.seek(target);
    } catch (_) {}
  }

  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    if (enablePlatformPlugins) {
      try {
        await _audioPlayer?.setSpeed(speed);
      } catch (_) {}
    }
    notifyListeners();
  }

  void toggleRepeat() {
    _repeatEnabled = !_repeatEnabled;
    notifyListeners();
  }

  void setSleepTimer(Duration? duration) {
    _sleepTimerRemaining = duration;
    notifyListeners();
  }

  Future<void> playNextSurah() async {
    final reciter = DhikrCatalog.reciterById(_activeReciterId);
    if (reciter == null || !reciter.hasDirectMoshaf) return;
    final moshaf =
        reciter.moshafStreams[_activeMoshafIndex.clamp(0, reciter.moshafStreams.length - 1)];
    final list = moshaf.sortedSurahs;
    final idx = list.indexOf(_activeSurahNumber);
    final nextIdx = idx >= 0 && idx + 1 < list.length ? idx + 1 : 0;
    await playSurahStream(
      reciter: reciter,
      moshafIndex: _activeMoshafIndex,
      surahNumber: list[nextIdx],
    );
  }

  Future<void> playPreviousSurah() async {
    final reciter = DhikrCatalog.reciterById(_activeReciterId);
    if (reciter == null || !reciter.hasDirectMoshaf) return;
    final moshaf =
        reciter.moshafStreams[_activeMoshafIndex.clamp(0, reciter.moshafStreams.length - 1)];
    final list = moshaf.sortedSurahs;
    final idx = list.indexOf(_activeSurahNumber);
    final prevIdx = idx > 0 ? idx - 1 : list.length - 1;
    await playSurahStream(
      reciter: reciter,
      moshafIndex: _activeMoshafIndex,
      surahNumber: list[prevIdx],
    );
  }

  // ===== الأذكار والسبحة =====
  void setAdhkarSubTab(int index) {
    _adhkarSubTab = index;
    notifyListeners();
  }

  void openDhikrCategory(String categoryId) {
    _activeTab = 3;
    _adhkarSubTab = 1;
    _activeDhikrCategoryId = categoryId;
    notifyListeners();
  }

  void openTasbeeh() {
    _activeTab = 3;
    _adhkarSubTab = 0;
    notifyListeners();
  }

  void selectTasbeehPhrase(int index) {
    _selectedPhraseIndex = index;
    _tasbeehCount = 0;
    _roundJustCompleted = false;
    if (enablePlatformPlugins) {
      StorageService.instance.saveTasbeehPhraseIndex(index);
      StorageService.instance.saveTasbeehCount(0);
    }
    notifyListeners();
  }

  void setTasbeehTarget(int target) {
    _tasbeehTarget = target;
    _roundJustCompleted = false;
    if (enablePlatformPlugins) StorageService.instance.saveTasbeehTarget(target);
    notifyListeners();
  }

  void resetTasbeeh() {
    _tasbeehCount = 0;
    _tasbeehRound = 1;
    _roundJustCompleted = false;
    if (enablePlatformPlugins) {
      StorageService.instance.saveTasbeehCount(0);
      StorageService.instance.saveTasbeehRound(1);
    }
    notifyListeners();
  }

  void tapTasbeeh() {
    _tasbeehCount += 1;
    _tasbeehTotalToday += 1;
    _roundJustCompleted = false;

    if (_tasbeehTarget > 0 && _tasbeehCount >= _tasbeehTarget) {
      _tasbeehCount = 0;
      _tasbeehRound += 1;
      _roundJustCompleted = true;
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }

    if (enablePlatformPlugins) {
      StorageService.instance.saveTasbeehCount(_tasbeehCount);
      StorageService.instance.saveTasbeehRound(_tasbeehRound);
      StorageService.instance.saveTasbeehTotalToday(_todayKey, _tasbeehTotalToday);
    }
    notifyListeners();
  }

  void tapDhikrItem(String categoryId, int index, int initialCount) {
    final key = '$categoryId-$index';
    final current = _dhikrRemaining[key] ?? initialCount;
    if (current > 0) {
      _dhikrRemaining[key] = current - 1;
      _tasbeehTotalToday += 1;
      HapticFeedback.lightImpact();
      if (enablePlatformPlugins) {
        StorageService.instance.saveTasbeehTotalToday(_todayKey, _tasbeehTotalToday);
      }
      notifyListeners();
    }
  }

  void resetDhikrCategory(DhikrCategory category) {
    for (var i = 0; i < category.items.length; i++) {
      _dhikrRemaining['${category.id}-$i'] = category.items[i].targetCount;
    }
    notifyListeners();
  }

  // ===== مواقيت الصلاة والإشعارات =====
  Future<void> setCity(String cityId) async {
    _cityId = cityId;
    if (enablePlatformPlugins) {
      await StorageService.instance.saveCityId(cityId);
      await _rescheduleAdhan();
    }
    notifyListeners();
  }

  Future<void> toggleAdhan(String key) async {
    final nextVal = !(_adhanEnabled[key] ?? false);
    _adhanEnabled[key] = nextVal;
    HapticFeedback.selectionClick();
    if (enablePlatformPlugins) {
      if (nextVal) {
        await PrayerNotificationService.instance.requestPermissions();
      }
      await StorageService.instance.saveAdhan(key, nextVal);
      await _rescheduleAdhan();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    clockNotifier.dispose();
    _playerStateSub?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _audioPlayer?.dispose();
    _openingDoneSub?.cancel();
    _openingPlayer?.dispose();
    openingAyahFinished.dispose();
    if (enablePlatformPlugins && !kIsWeb) {
      try {
        WakelockPlus.disable();
      } catch (_) {}
    }
    super.dispose();
  }
}
