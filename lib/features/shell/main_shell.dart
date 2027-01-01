import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../state/dhikr_controller.dart';
import '../adhkar/adhkar_screen.dart';
import '../audio/audio_screen.dart';
import '../audio/full_player_sheet.dart';
import '../home/home_screen.dart';
import '../mushaf/mushaf_screen.dart';
import '../prayers/prayers_screen.dart';

/// الهيكل الرئيسي للتطبيق ويضم العلامة المائية والمشغل المصغر وشريط التنقل التراثي.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final tab = c.activeTab;

    Widget body;
    switch (tab) {
      case 0:
        body = HomeScreen(controller: c);
      case 1:
        body = MushafScreen(controller: c);
      case 2:
        body = AudioScreen(controller: c);
      case 3:
        body = AdhkarScreen(controller: c);
      default:
        body = PrayersScreen(controller: c);
    }

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned.fill(child: body),
          // علامة مائية خفيفة لحماية التطبيق بصرياً — وتُحفظ خارج نص الآيات في المصحف
          if (tab != 1)
            Positioned.fill(
              child: CreatorWatermarkOverlay(
                palette: p,
                opacityScale: 0.9,
              ),
            ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniPlayerBar(controller: c),
          _HeritageBottomNav(
            palette: p,
            activeTab: tab,
            onSelect: c.setActiveTab,
          ),
        ],
      ),
    );
  }
}

class _MiniPlayerBar extends StatelessWidget {
  const _MiniPlayerBar({required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.lapis, p.lapisDark],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.audioError != null ? const Color(0xFFE58C79) : p.gold, width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: c.togglePlayPause,
            borderRadius: BorderRadius.circular(20),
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
                      fontSize: 11,
                      color: c.audioError != null ? const Color(0xFFFFB4A2) : const Color(0xFFD6E2EA),
                    ),
                  ),
                  const SizedBox(height: 5),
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
          const SizedBox(width: 10),
          Text(
            c.duration.inMilliseconds > 0
                ? DhikrController.formatDuration(c.position)
                : c.currentTrackDuration,
            style: const TextStyle(fontSize: 11, color: Color(0xFFD6E2EA)),
          ),
        ],
      ),
    );
  }
}

class _HeritageBottomNav extends StatelessWidget {
  const _HeritageBottomNav({
    required this.palette,
    required this.activeTab,
    required this.onSelect,
  });

  final DhikrPalette palette;
  final int activeTab;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 'الرئيسية'),
      (Icons.menu_book_rounded, 'المصحف'),
      (Icons.headphones_rounded, 'الصوتيات'),
      (Icons.blur_circular_rounded, 'الأذكار'),
      (Icons.nightlight_round, 'المواقيت'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: palette.navBg,
        border: Border(top: BorderSide(color: palette.gold, width: 1.1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == activeTab;
              final item = items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (active)
                        Transform.rotate(
                          angle: 0.785,
                          child: Container(
                            width: 5.5,
                            height: 5.5,
                            margin: const EdgeInsets.only(bottom: 3),
                            color: palette.gold,
                          ),
                        )
                      else
                        const SizedBox(height: 8.5),
                      Icon(
                        item.$1,
                        size: 21,
                        color: active ? palette.gold : palette.inkMuted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? palette.gold : palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
