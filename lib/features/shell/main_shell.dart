import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/liquid_glass.dart';
import '../../state/dhikr_controller.dart';
import '../adhkar/adhkar_screen.dart';
import '../audio/audio_screen.dart';
import '../audio/full_player_sheet.dart';
import '../home/home_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../prayers/prayers_screen.dart';
import '../settings/settings_screen.dart';

/// الهيكل الرئيسي فائق الخفة والسرعة (بدون BackdropFilter المكلف) مع انتقالات سلسة.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final tab = c.activeTab;

    final Widget body = switch (tab) {
      0 => HomeScreen(key: const ValueKey('tab_home'), controller: c),
      1 => MushafScreen(key: const ValueKey('tab_mushaf'), controller: c),
      2 => AudioScreen(key: const ValueKey('tab_audio'), controller: c),
      3 => AdhkarScreen(key: const ValueKey('tab_adhkar'), controller: c),
      4 => PrayersScreen(key: const ValueKey('tab_prayers'), controller: c),
      _ => SettingsScreen(key: const ValueKey('tab_settings'), controller: c),
    };

    return Scaffold(
      backgroundColor: p.bg,
      body: LiquidGlassBackground(
        palette: p,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(opacity: animation, child: child);
          },
          child: body,
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LightMiniPlayerBar(controller: c),
              const SizedBox(height: 6),
              _LightGlassBottomNav(
                controller: c,
                activeTab: tab,
                onSelect: c.setActiveTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LightMiniPlayerBar extends StatelessWidget {
  const _LightMiniPlayerBar({required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [p.lapis, p.lapisDark],
          ),
          border: Border.all(
            color: c.audioError != null
                ? const Color(0xFFE58C79)
                : p.goldBright.withValues(alpha: 0.65),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            LiquidPressScale(
              onTap: c.togglePlayPause,
              scaleDown: 0.88,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.goldBright,
                ),
                child: c.isBuffering
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF19221D),
                        ),
                      )
                    : Icon(
                        c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: const Color(0xFF19221D),
                        size: 21,
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: () => showFullAudioPlayerSheet(context, c),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      c.currentReciterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DhikrTextStyles.heritage(
                        size: 13.5,
                        color: const Color(0xFFF6E4B5),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      c.audioError ?? c.currentTrackTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: c.audioError != null
                            ? const Color(0xFFFFB4A2)
                            : const Color(0xFFD6E2EA),
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: c.playbackProgress,
                        minHeight: 3,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(p.goldBright),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              c.duration.inMilliseconds > 0
                  ? DhikrController.formatDuration(c.position)
                  : c.currentTrackDuration,
              style: const TextStyle(fontSize: 10.5, color: Color(0xFFD6E2EA)),
            ),
          ],
        ),
      ),
    );
  }
}

class _LightGlassBottomNav extends StatelessWidget {
  const _LightGlassBottomNav({
    required this.controller,
    required this.activeTab,
    required this.onSelect,
  });

  final DhikrController controller;
  final int activeTab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final items = [
      (Icons.home_rounded, s.navHome),
      (Icons.menu_book_rounded, s.navQuran),
      (Icons.headphones_rounded, s.navAudio),
      (Icons.blur_circular_rounded, s.navAdhkar),
      (Icons.nightlight_round, s.navPrayers),
      (Icons.settings_rounded, s.navSettings),
    ];

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: p.isDark
                ? [const Color(0xFF1A2E2A), const Color(0xFF12201D)]
                : [Colors.white, p.navBg],
          ),
          border: Border.all(
            color: p.isDark
                ? p.goldBright.withValues(alpha: 0.34)
                : p.gold.withValues(alpha: 0.42),
            width: 1.15,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: p.isDark ? 0.25 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final active = i == activeTab;
            final item = items[i];
            return Expanded(
              child: LiquidPressScale(
                onTap: () => onSelect(i),
                scaleDown: 0.9,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: active ? p.goldSoft : Colors.transparent,
                    border: active
                        ? Border.all(color: p.gold.withValues(alpha: 0.5), width: 0.9)
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        item.$1,
                        size: 19,
                        color: active ? p.gold : p.inkMuted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? p.gold : p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
