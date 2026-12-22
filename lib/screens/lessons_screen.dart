import 'dart:math' as math;
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../grammar_path/grammar_path_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
import 'chapter_screen.dart';
import 'library_screen.dart';
import 'offline_packs_screen.dart';
import 'idioms_screen.dart';
import 'proverbs_screen.dart';
import 'roots_screen.dart';
import 'songs_screen.dart';
import 'stories_screen.dart';

/// Learning path: one node per curriculum unit. Tap a node to see its lessons.
class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(grammarPathProvider);
    final done = ref.watch(grammarProgressProvider);
    return chapters.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load the learning path: $e')),
      data: (list) {
        final total = list.fold<int>(0, (a, c) => a + c.leaves.length);
        final learned = list.fold<int>(0, (a, c) => a + c.doneCount(done));
        final current = list.indexWhere((c) => !c.isComplete(done));
        return ListView(padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + MediaQuery.paddingOf(context).bottom), children: [
          const ScreenHeader(
            eyebrow: 'Learn Gĩkũyũ',
            title: 'Your learning path.',
            subtitle: 'Start with greetings and everyday words, then build up to real stories.',
          ),
          TexturedCard(
            key: const Key('lessons_progress'),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const IconBubble(LucideIcons.route, onDark: true, size: 44),
                const SizedBox(width: 12),
                Expanded(child: Text('OVERALL PROGRESS', style: TextStyle(color: Colors.white.withValues(alpha: .8),
                  fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: .6))),
              ]),
              const SizedBox(height: 14),
              Text('$learned of $total lessons', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
              const SizedBox(height: 12),
              AppProgressBar(total == 0 ? 0 : learned / total, color: AppColors.gold, track: Colors.white24),
            ]),
          ),
          const SizedBox(height: 24),
          _PathView(chapters: list, done: done, currentIndex: current),
          const SizedBox(height: 8),
          const KenteHeading('History & roots'),
          const SizedBox(height: 12),
          TexturedCard(
            key: const Key('lessons_roots'), colors: AppPalettes.earth, radius: 24,
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RootsScreen())),
            child: Row(children: [
              const IconBubble(LucideIcons.sprout, onDark: true, size: 46),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Mĩri ya Gĩkũyũ', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text('The family, home and dialects of your language, with a quiz.',
                  style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 13)),
              ])),
              const SizedBox(width: 8),
              const ArrowCircle(onDark: true, size: 30),
            ]),
          ),
          const SizedBox(height: 24),
          const KenteHeading('Explore more'),
          const SizedBox(height: 12),
          GroupedCard(children: [
            for (final (key, icon, accent, title, subtitle, screen) in [
              ('explore_library', LucideIcons.search, AppColors.green, 'Dictionary & saved words', 'Look up words and review the ones you saved.', const LibraryScreen()),
              ('explore_proverbs', LucideIcons.quote, AppColors.terracotta, 'Thimo · Proverbs', 'Wisdom from the elders, with meanings.', const ProverbsScreen()),
              ('explore_idioms', LucideIcons.messageSquareQuote, AppColors.green, 'Ciugo · Idioms', 'Words that mean more than they say.', const IdiomsScreen()),
              ('explore_readings', LucideIcons.bookOpenText, AppColors.gold, 'Recorded readings', 'Longer passages told by Gĩkũyũ speakers, with English.', const StoriesScreen()),
              ('explore_songs', LucideIcons.music, AppColors.terracotta, 'Nyĩmbo · Gospel songs', 'Find Gĩkũyũ gospel songs to listen to.', const SongsScreen()),
            ])
              GroupedRow(key: Key(key), icon: icon, accent: accent, title: title, subtitle: subtitle,
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen))),
          ]),
          const SizedBox(height: 16),
          RaisedTile(
            key: const Key('lessons_offline_packs'),
            color: AppColors.greenTint, accent: AppColors.green,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OfflinePacksScreen())),
            child: Row(children: [
              const IconBubble(LucideIcons.download, color: AppColors.green, size: 44),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Take lessons with you.', style: Theme.of(context).textTheme.titleMedium),
                Text('Optional flashcard packs; all lessons already work offline.', style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
              ])),
              const SizedBox(width: 8),
              const ArrowCircle(color: AppColors.green, size: 30),
            ]),
          ),
        ]);
      },
    );
  }
}

class _PathView extends StatelessWidget {
  const _PathView({required this.chapters, required this.done, required this.currentIndex});
  final List<PathChapter> chapters;
  final Set<String> done;
  final int currentIndex;

  static const _itemH = 180.0;
  static const _node = 76.0;
  static const _ring = 92.0;
  static const _labelW = 150.0;
  static const _pattern = [0.0, 1.0, 0.0, -1.0]; // centre, right, centre, left

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final amp = math.min(w * 0.26, 90.0);
        Offset centre(int i) => Offset(w / 2 + _pattern[i % 4] * amp, i * _itemH + 14 + _ring / 2);
        final centres = [for (var i = 0; i < chapters.length; i++) centre(i)];

        return SizedBox(
          width: w,
          height: chapters.length * _itemH,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PathPainter(
                  centres: centres,
                  track: AppColors.adapt(context, AppColors.line),
                  completed: [for (final ch in chapters) ch.isComplete(done)],
                ),
              ),
            ),
            for (var i = 0; i < chapters.length; i++) ..._nodeWidgets(context, i, centres[i], w),
          ]),
        );
      });

  List<Widget> _nodeWidgets(BuildContext context, int i, Offset c, double w) {
    final ch = chapters[i];
    final complete = ch.isComplete(done);
    final isCurrent = i == currentIndex;

    void open() => Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterScreen(chapter: ch)));

    return [
      Positioned(
        left: c.dx - _ring / 2, top: c.dy - _ring / 2, width: _ring, height: _ring,
        child: GestureDetector(
          onTap: open,
          child: CustomPaint(
            painter: _RingPainter(
              ch.progress(done),
              complete ? AppColors.green : AppColors.terracotta,
              track: AppColors.adapt(context, AppColors.line),
              stroke: 6,
            ),
            child: Center(child: _nodeFace(context, ch, complete: complete, isCurrent: isCurrent)),
          ),
        ),
      ),
      if (isCurrent)
        Positioned(
          left: c.dx - 48, top: c.dy - _ring / 2 - 22, width: 96,
          child: const Center(child: FittedBox(child: PillTag('START', bg: AppColors.roseTint, fg: AppColors.terracotta))),
        ),
      Positioned(
        left: (c.dx - _labelW / 2).clamp(0.0, w - _labelW),
        top: c.dy + _ring / 2 + 4, width: _labelW,
        child: GestureDetector(
          onTap: open,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: AppColors.adapt(context, AppColors.bg), borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              Text(ch.friendlyTitle,
                  textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, height: 1.3)),
              Text('${ch.topics.length} ${ch.topics.length == 1 ? 'lesson' : 'lessons'} · ${ch.level}',
                  textAlign: TextAlign.center, style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 12)),
            ]),
          ),
        ),
      ),
    ];
  }

  Widget _nodeFace(BuildContext context, PathChapter ch, {required bool complete, required bool isCurrent}) {
    final fg = complete || isCurrent ? Colors.white : AppColors.adapt(context, AppColors.ink).withValues(alpha: .78);
    final colors = complete
        ? const [Color(0xFF3A7357), AppColors.green]
        : isCurrent
            ? const [Color(0xFFD9704F), AppColors.terracotta]
            : [AppColors.adapt(context, AppColors.bg), AppColors.adapt(context, AppColors.surface)];
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: _node, height: _node,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
          border: Border.all(color: complete || isCurrent ? Colors.transparent : AppColors.adapt(context, AppColors.line), width: 1.5),
          boxShadow: isCurrent
              ? [BoxShadow(color: AppColors.terracotta.withValues(alpha: .38), blurRadius: 18, spreadRadius: 1)]
              : null,
        ),
        child: Center(child: Icon(chapterIcon(ch.icon), size: 40, color: fg)),
      ),
      Positioned(
        top: -3, right: -3,
        child: Container(
          width: 26, height: 26, alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: complete ? AppColors.green : AppColors.adapt(context, AppColors.bg),
            border: Border.all(color: complete ? Colors.white : AppColors.adapt(context, AppColors.line), width: 2),
          ),
          child: complete
              ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
              : Text('${ch.number}',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, height: 1.1,
                      color: isCurrent ? AppColors.foreground(context, AppColors.terracotta) : AppColors.adapt(context, AppColors.ink))),
        ),
      ),
    ]);
  }
}

/// Dashed curve joining consecutive nodes. Solid and green once the earlier chapter is complete.
class _PathPainter extends CustomPainter {
  _PathPainter({required this.centres, required this.completed, required this.track});
  final Color track;
  final List<Offset> centres;
  final List<bool> completed;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < centres.length - 1; i++) {
      final a = centres[i], b = centres[i + 1];
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy + 80, b.dx, b.dy - 80, b.dx, b.dy);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = completed[i] ? AppColors.green.withValues(alpha: .5) : track;
      for (final PathMetric m in path.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          canvas.drawPath(m.extractPath(d, math.min(d + 9, m.length)), paint);
          d += 17;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PathPainter old) => old.completed.toString() != completed.toString() || old.centres != centres || old.track != track;
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, {this.stroke = 5.0, this.track = AppColors.line});
  final Color track;
  final double value;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset(stroke / 2, stroke / 2) & Size(size.width - stroke, size.height - stroke);
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    if (value > 0) canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, p..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color || old.stroke != stroke || old.track != track;
}
