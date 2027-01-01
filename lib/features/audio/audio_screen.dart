import 'package:material_ui/material_ui.dart';

import '../../core/theme/dhikr_theme.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/creator_watermark.dart';
import '../../core/widgets/mamluk_ornaments.dart';
import '../../data/dhikr_catalog.dart';
import '../../data/quran_repository.dart';
import '../../state/dhikr_controller.dart';
import 'full_player_sheet.dart';

/// شاشة المصحف المسموع ودولة التلاوة المصرية ببث MP3 حقيقي وموثق.
class AudioScreen extends StatelessWidget {
  const AudioScreen({super.key, required this.controller});

  final DhikrController controller;

  void _openReciterSheet(BuildContext context, Reciter reciter) {
    final rare = DhikrCatalog.rareRecordingsForReciter(reciter.id);
    if (!reciter.hasDirectMoshaf && rare.isNotEmpty) {
      controller.playRareRecording(rare.first);
      showFullAudioPlayerSheet(context, controller);
      return;
    }
    if (!reciter.hasDirectMoshaf) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('سيتم إضافة تسجيلات موثقة لـ ${reciter.name} في تحديث الكتالوج القادم'),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: controller.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _ReciterSurahPickerSheet(
        controller: controller,
        reciter: reciter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final ar = s.isAr;

    List<Reciter> filteredReciters = DhikrCatalog.reciters;
    if (c.audioSubTab == 2) {
      filteredReciters =
          filteredReciters.where((r) => c.favoriteReciters.contains(r.id)).toList();
    } else if (c.audioFilter != RecitationTag.all) {
      filteredReciters =
          filteredReciters.where((r) => r.tags.contains(c.audioFilter)).toList();
    }

    return Column(
      children: [
        // ترويسة لازوردية مخطوطاتية مميزة لقسم الصوتيات
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.lapis, p.lapisDark],
            ),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
            border: Border(bottom: BorderSide(color: p.gold, width: 1.4)),
          ),
          child: MamlukPatternOverlay(
            color: const Color(0x18D4AF63),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.audioTitle,
                                style: DhikrTextStyles.heritage(
                                  size: 21,
                                  color: const Color(0xFFF4DFAB),
                                ),
                              ),
                              Text(
                                s.audioSubtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.lapisInk.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        MamlukStar(size: 22, color: p.goldBright),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        children: [
                          _SubTabButton(
                            label: '${s.recitersTab} (${ArabicFormat.digits(DhikrCatalog.reciters.length, arabic: ar)})',
                            active: c.audioSubTab == 0,
                            gold: p.goldBright,
                            onTap: () => c.setAudioSubTab(0),
                          ),
                          _SubTabButton(
                            label: s.rareTab,
                            active: c.audioSubTab == 1,
                            gold: p.goldBright,
                            onTap: () => c.setAudioSubTab(1),
                          ),
                          _SubTabButton(
                            label: s.favoritesTab,
                            active: c.audioSubTab == 2,
                            gold: p.goldBright,
                            onTap: () => c.setAudioSubTab(2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        if (c.audioSubTab != 1)
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              children: RecitationTag.values.map((tag) {
                final active = c.audioFilter == tag;
                return Padding(
                  padding: const EdgeInsets.only(left: 7, right: 2),
                  child: InkWell(
                    onTap: () => c.setAudioFilter(tag),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? p.emerald : p.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? p.gold : p.border),
                      ),
                      child: Text(
                        s.tagLabel(tag.name, tag.label),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? p.emeraldInk : p.inkMuted,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

        Expanded(
          child: c.audioSubTab == 1
              ? ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 148),
                  itemCount: DhikrCatalog.rareRecordings.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, idx) {
                    if (idx == DhikrCatalog.rareRecordings.length) {
                      return CreatorSignatureFooter(palette: p, strings: s);
                    }
                    final r = DhikrCatalog.rareRecordings[idx];
                    return InkWell(
                      onTap: () {
                        c.playRareRecording(r);
                        showFullAudioPlayerSheet(context, c);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: p.goldSoft,
                                shape: BoxShape.circle,
                                border: Border.all(color: p.gold),
                              ),
                              child: Icon(Icons.play_arrow_rounded, color: p.gold),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.title,
                                    style: DhikrTextStyles.heritage(size: 15, color: p.ink),
                                  ),
                                  Text(
                                    r.reciterName,
                                    style: TextStyle(fontSize: 12, color: p.inkMuted),
                                  ),
                                  Text(
                                    r.meta,
                                    style: TextStyle(fontSize: 10.5, color: p.gold),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              r.durationLabel,
                              style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : filteredReciters.isEmpty
                  ? Center(
                      child: Text(
                        s.noRecitersFound,
                        style: TextStyle(color: p.inkMuted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 148),
                      itemCount: filteredReciters.length + 1,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        if (idx == filteredReciters.length) {
                          return CreatorSignatureFooter(palette: p, strings: s);
                        }
                        final r = filteredReciters[idx];
                        final isFav = c.favoriteReciters.contains(r.id);
                        final hasRare = DhikrCatalog.rareRecordingsForReciter(r.id).isNotEmpty;
                        final isLiveReady = r.hasDirectMoshaf || hasRare;
                        return InkWell(
                          onTap: () => _openReciterSheet(context, r),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: p.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: p.gold, width: 1.5),
                                    gradient: const RadialGradient(
                                      center: Alignment(-0.25, -0.3),
                                      colors: [
                                        Color(0xFFE7D4AE),
                                        Color(0xFFB79458),
                                        Color(0xFF6E5226),
                                      ],
                                    ),
                                  ),
                                  child: Text(
                                    r.initials,
                                    style: DhikrTextStyles.heritage(
                                      size: 14,
                                      color: const Color(0xFF241908),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: DhikrTextStyles.heritage(size: 15.5, color: p.ink),
                                      ),
                                      Text(
                                        r.era,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 11.5, color: p.inkMuted),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        spacing: 5,
                                        runSpacing: 4,
                                        children: [
                                          if (isLiveReady)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: p.emerald.withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                r.hasDirectMoshaf
                                                    ? 'بث مباشر • ${ArabicFormat.digits(r.moshafStreams.first.surahCount)} سورة'
                                                    : 'تسجيلات نادرة متاحة',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  color: p.emeraldText,
                                                ),
                                              ),
                                            ),
                                          ...r.tags.take(2).map((t) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: p.goldSoft,
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                t.label,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: p.gold,
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => c.toggleFavoriteReciter(r.id),
                                  icon: Icon(
                                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                    color: isFav ? const Color(0xFFC84B31) : p.inkMuted,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _ReciterSurahPickerSheet extends StatefulWidget {
  const _ReciterSurahPickerSheet({
    required this.controller,
    required this.reciter,
  });

  final DhikrController controller;
  final Reciter reciter;

  @override
  State<_ReciterSurahPickerSheet> createState() => _ReciterSurahPickerSheetState();
}

class _ReciterSurahPickerSheetState extends State<_ReciterSurahPickerSheet> {
  int _selectedMoshaf = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final streams = widget.reciter.moshafStreams;
    final current = streams[_selectedMoshaf];
    final availableSurahs = current.sortedSurahs;
    final repo = QuranRepository.instance;

    return FractionallySizedBox(
      heightFactor: 0.78,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.reciter.name,
                style: DhikrTextStyles.heritage(size: 20, color: p.emeraldText),
              ),
              Text(
                widget.reciter.note,
                style: TextStyle(fontSize: 12, color: p.inkMuted),
              ),
              if (streams.length > 1) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: streams.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 7),
                    itemBuilder: (_, i) {
                      final active = _selectedMoshaf == i;
                      return InkWell(
                        onTap: () => setState(() => _selectedMoshaf = i),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: active ? p.emerald : p.bgAlt,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: active ? p.gold : p.border),
                          ),
                          child: Text(
                            streams[i].label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              color: active ? p.emeraldInk : p.inkMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: availableSurahs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final sNum = availableSurahs[i];
                    final sName = repo.isLoaded && sNum <= repo.surahs.length
                        ? repo.surahs[sNum - 1].name
                        : 'سورة ${ArabicFormat.digits(sNum)}';
                    return InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        widget.controller.playSurahStream(
                          reciter: widget.reciter,
                          moshafIndex: _selectedMoshaf,
                          surahNumber: sNum,
                        );
                        showFullAudioPlayerSheet(context, widget.controller);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: p.bgAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: p.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: p.goldSoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                ArabicFormat.digits(sNum),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: p.gold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                sName,
                                style: DhikrTextStyles.heritage(size: 16, color: p.ink),
                              ),
                            ),
                            Icon(Icons.play_circle_fill_rounded, color: p.emeraldText),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubTabButton extends StatelessWidget {
  const _SubTabButton({
    required this.label,
    required this.active,
    required this.gold,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? gold : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? const Color(0xFF1A221D) : const Color(0xFFE9EFF4),
            ),
          ),
        ),
      ),
    );
  }
}
