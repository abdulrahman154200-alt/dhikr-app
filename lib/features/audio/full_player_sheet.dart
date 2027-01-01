import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_brand.dart';
import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../state/dhikr_controller.dart';

/// مشغل صوت كامل بالتحكم في التقديم والسرعة والتكرار ومؤقت النوم.
void showFullAudioPlayerSheet(BuildContext context, DhikrController controller) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FullPlayerSheet(controller: controller),
  );
}

class _FullPlayerSheet extends StatelessWidget {
  const _FullPlayerSheet({required this.controller});

  final DhikrController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) {
        final c = controller;
        final p = c.palette;
        final maxMs = c.duration.inMilliseconds > 0 ? c.duration.inMilliseconds.toDouble() : 1.0;
        final valMs = c.position.inMilliseconds.toDouble().clamp(0.0, maxMs);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.lapis, p.lapisDark],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(top: BorderSide(color: p.goldBright, width: 1.8)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x16D4AF63),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.goldBright.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 18),
                    DhikrEmblemBadge(palette: p, size: 110),
                    const SizedBox(height: 16),
                    Text(
                      c.currentReciterName,
                      textAlign: TextAlign.center,
                      style: DhikrTextStyles.heritage(
                        size: 23,
                        color: const Color(0xFFF6E4B5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.currentTrackTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: Color(0xFFD6E2EA)),
                    ),
                    if (c.audioError != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0x40C84B31),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE58C79)),
                        ),
                        child: Text(
                          c.audioError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Slider(
                      value: valMs,
                      min: 0,
                      max: maxMs,
                      activeColor: p.goldBright,
                      inactiveColor: Colors.white.withValues(alpha: 0.22),
                      onChanged: c.duration.inMilliseconds > 0
                          ? (ms) => c.seekAudio(Duration(milliseconds: ms.round()))
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DhikrController.formatDuration(c.position),
                            style: const TextStyle(fontSize: 12, color: Color(0xFFD6E2EA)),
                          ),
                          Text(
                            c.duration.inMilliseconds > 0
                                ? DhikrController.formatDuration(c.duration)
                                : c.currentTrackDuration,
                            style: const TextStyle(fontSize: 12, color: Color(0xFFD6E2EA)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          iconSize: 30,
                          color: const Color(0xFFF6E4B5),
                          onPressed: c.isPlayingRareRecording ? null : c.playPreviousSurah,
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                        const SizedBox(width: 14),
                        InkWell(
                          onTap: c.togglePlayPause,
                          borderRadius: BorderRadius.circular(36),
                          child: Container(
                            width: 66,
                            height: 66,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.goldBright,
                            ),
                            child: c.isBuffering
                                ? const SizedBox(
                                    width: 26,
                                    height: 26,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.6,
                                      color: Color(0xFF19221D),
                                    ),
                                  )
                                : Icon(
                                    c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    size: 38,
                                    color: const Color(0xFF19221D),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        IconButton(
                          iconSize: 30,
                          color: const Color(0xFFF6E4B5),
                          onPressed: c.isPlayingRareRecording ? null : c.playNextSurah,
                          icon: const Icon(Icons.skip_previous_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // تكرار
                        _ToolChip(
                          icon: Icons.repeat_rounded,
                          label: c.repeatEnabled ? 'تكرار مفعّل' : 'تكرار',
                          active: c.repeatEnabled,
                          gold: p.goldBright,
                          onTap: c.toggleRepeat,
                        ),
                        // السرعة
                        _ToolChip(
                          icon: Icons.speed_rounded,
                          label: '${ArabicFormat.digits(c.playbackSpeed)}×',
                          active: c.playbackSpeed != 1.0,
                          gold: p.goldBright,
                          onTap: () {
                            const speeds = [0.75, 1.0, 1.25, 1.5];
                            final next = speeds[(speeds.indexOf(c.playbackSpeed) + 1) % speeds.length];
                            c.setPlaybackSpeed(next);
                          },
                        ),
                        // مؤقت النوم
                        _ToolChip(
                          icon: Icons.bedtime_rounded,
                          label: c.sleepTimerRemaining == null
                              ? 'مؤقت نوم'
                              : '${ArabicFormat.digits(c.sleepTimerRemaining!.inMinutes + 1)} د',
                          active: c.sleepTimerRemaining != null,
                          gold: p.goldBright,
                          onTap: () {
                            if (c.sleepTimerRemaining == null) {
                              c.setSleepTimer(const Duration(minutes: 15));
                            } else if (c.sleepTimerRemaining!.inMinutes < 20) {
                              c.setSleepTimer(const Duration(minutes: 30));
                            } else {
                              c.setSleepTimer(null);
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${AppBrand.appName} • ${AppBrand.creatorName}',
                      style: DhikrTextStyles.heritage(
                        size: 11.5,
                        color: p.goldBright.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToolChip extends StatelessWidget {
  const _ToolChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.gold,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final Color gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? gold.withValues(alpha: 0.24) : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: active ? gold : Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: active ? gold : const Color(0xFFD6E2EA)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: active ? gold : const Color(0xFFD6E2EA),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
