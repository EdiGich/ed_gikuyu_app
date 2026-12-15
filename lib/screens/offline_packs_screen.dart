import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/app_database.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class OfflinePacksScreen extends ConsumerWidget {
  const OfflinePacksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitsProvider).value ?? const <Unit>[];
    final due = ref.watch(dueCardsProvider).value?.length ?? 0;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0, foregroundColor: AppColors.adapt(context, AppColors.ink)),
      body: ListView(padding: const EdgeInsets.fromLTRB(24, 0, 24, 24), children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Wĩrute Gĩkũyũ', style: t.headlineMedium),
             Text('Your language. Your rhythm.', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
          ]),
          const Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            PillTag('🔥 5 Days', bg: AppColors.roseTint, fg: AppColors.terracotta),
            SizedBox(height: 8),
            PillTag('Offline Ready', dot: true),
          ]),
        ]),
        const SizedBox(height: 18),
        const KenteStripe(),
        const SizedBox(height: 14),
        SurfaceCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Daily Spaced Repetition', style: t.titleLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 6),
            Text('$due cards due • Kikuyu ↔ Kiswahili', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted))),
            const SizedBox(height: 16),
            PrimaryButton('Review Now', onTap: due == 0 ? null : () => _review(context, ref)),
          ]),
        ),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Your learning path', style: t.titleLarge),
          Text('${units.length} units', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        ]),
        const SizedBox(height: 12),
        for (final u in units) Padding(padding: const EdgeInsets.only(bottom: 12), child: _UnitCard(u)),
        const _GemmaPackCard(),
      ]),
    );
  }

  /// Minimal SM-2 review: show each due card, grade Again / Good / Easy.
  Future<void> _review(BuildContext context, WidgetRef ref) async {
    final db = ref.read(dbProvider);
    final cards = await db.watchDue().first;
    for (final c in cards) {
      if (!context.mounted) return;
      final q = await showModalBottomSheet<int>(
        context: context,
        backgroundColor: AppColors.adapt(context, AppColors.surface),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.kikuyuPhrase, style: Theme.of(context).textTheme.headlineMedium),
            Text('${c.swahiliTranslation} · ${c.englishTranslation}', style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 16)),
            const SizedBox(height: 6),
            Text(c.grammarNote, style:  TextStyle(color: AppColors.foreground(context, AppColors.green))),
            const SizedBox(height: 18),
            Row(children: [
              for (final g in const [('Again', 1), ('Good', 4), ('Easy', 5)])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: g.$2 == 1 ? AppColors.adapt(context, AppColors.muted) : AppColors.terracotta),
                      onPressed: () => Navigator.pop(context, g.$2),
                      child: Text(g.$1),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
      );
      if (q == null) return;
      await db.review(c, q);
    }
  }
}

class _UnitCard extends ConsumerWidget {
  const _UnitCard(this.u);
  final Unit u;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = u.completedLessons >= u.totalLessons;
    final active = !done && u.isDownloaded;
    final pct = u.totalLessons == 0 ? 0.0 : u.completedLessons / u.totalLessons;
    return SurfaceCard(
      border: active ? AppColors.terracotta : null,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 52, height: 52,
          child: !u.isDownloaded
              ? Container(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.adapt(context, AppColors.line), width: 3)),
                  child:  Icon(Icons.lock_outline, color: AppColors.adapt(context, AppColors.muted)))
              : done
                  ? Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.foreground(context, AppColors.green), width: 3)),
                      child:  Icon(Icons.check, color: AppColors.foreground(context, AppColors.green), size: 28))
                  : RingProgress(size: 52, value: pct, child: Text('${(pct * 100).round()}%', style:  TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.foreground(context, AppColors.terracotta)))),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Unit ${u.id}: ${u.titleKikuyu} (${u.description})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, height: 1.35)),
            Text(u.titleSwahili, style:  TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14)),
            const SizedBox(height: 10),
            if (done) const PillTag('Downloaded', bg: AppColors.greenTint),
            if (active)
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.terracotta, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  onPressed: () {},
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Continue'),
                  iconAlignment: IconAlignment.end,
                ),
              ),
            if (!u.isDownloaded)  Text('QUEUED', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.adapt(context, AppColors.muted), letterSpacing: .5)),
          ]),
        ),
        if (!u.isDownloaded)
          IconButton(
            onPressed: () => ref.read(dbProvider).markDownloaded(u.id, true), // swap for a real lesson-pack download
            icon: const Icon(Icons.download_outlined),
          ),
      ]),
    );
  }
}

/// Do not offer multi-GB downloads until an inference runtime is integrated.
class _GemmaPackCard extends StatelessWidget {
  const _GemmaPackCard();
  @override
  Widget build(BuildContext context) => SurfaceCard(
    color: AppColors.greenTint,
    child:  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Offline grammar reference', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
      SizedBox(height: 4),
      Text('All bundled grammar and local practice work offline. The AI tutor can search the grammar without a key. On-device Gemma inference is not implemented; no model download is needed.',
        style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13.5)),
    ]),
  );
}
