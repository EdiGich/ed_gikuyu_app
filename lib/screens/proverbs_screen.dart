import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../proverbs/proverbs_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Stack of proverb cards. Swipe left = next, swipe right = favourite + next.
/// The deck loops 1..N forever.
class ProverbsScreen extends ConsumerStatefulWidget {
  const ProverbsScreen({super.key});
  @override
  ConsumerState<ProverbsScreen> createState() => _ProverbsScreenState();
}

class _ProverbsScreenState extends ConsumerState<ProverbsScreen> with SingleTickerProviderStateMixin {
  static const _swipeDistance = 110.0;
  static const _swipeVelocity = 800.0;

  late final AnimationController _anim;
  List<Proverb> _all = const [];
  List<Proverb> _deck = const [];
  bool _ready = false, _favOnly = false, _busy = false;
  int _index = 0;
  Offset _drag = Offset.zero, _from = Offset.zero, _to = Offset.zero;
  VoidCallback? _onDone;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))
      ..addListener(() => setState(() => _drag = Offset.lerp(_from, _to, Curves.easeOut.transform(_anim.value))!))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _onDone?.call();
      });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _animateTo(Offset to, VoidCallback done) {
    _from = _drag;
    _to = to;
    _onDone = done;
    _anim.forward(from: 0);
  }

  void _setFilter(bool favOnly) {
    final favs = ref.read(proverbFavoritesProvider);
    setState(() {
      _favOnly = favOnly;
      _deck = favOnly ? _all.where((p) => favs.contains(p.id)).toList() : _all;
      _index = 0;
      _drag = Offset.zero;
      _busy = false;
    });
  }

  void _swipe(bool right) {
    if (_busy || _deck.isEmpty) return;
    _busy = true;
    final card = _deck[_index];
    // Highlight the heart straight away so it is visible while the card flies off.
    if (right) ref.read(proverbFavoritesProvider.notifier).add(card.id);
    final w = MediaQuery.sizeOf(context).width;
    _animateTo(Offset((right ? 1 : -1) * w * 1.4, _drag.dy), () {
      if (!mounted) return;
      setState(() {
        _index = (_index + 1) % _deck.length;
        _drag = Offset.zero;
        _busy = false;
      });
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_busy) return;
    final vx = d.velocity.pixelsPerSecond.dx;
    if (_drag.dx > _swipeDistance || (vx > _swipeVelocity && _drag.dx > 20)) {
      _swipe(true);
    } else if (_drag.dx < -_swipeDistance || (vx < -_swipeVelocity && _drag.dx < -20)) {
      _swipe(false);
    } else {
      _animateTo(Offset.zero, () {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(proverbsProvider);
    final favs = ref.watch(proverbFavoritesProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.bg, elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.ink,
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load proverbs: $e')),
        data: (all) {
          if (!_ready) {
            _all = all;
            _deck = all;
            _ready = true;
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ScreenHeader(
                eyebrow: 'Thimo · Proverbs',
                title: 'Words of the elders.',
                subtitle: 'Swipe right to keep one. Swipe left for the next.',
              ),
              Row(children: [
                ChoiceChip(
                  label: Text('All ${all.length}'),
                  selected: !_favOnly,
                  onSelected: (_) => _setFilter(false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Favourites ${favs.length}'),
                  selected: _favOnly,
                  onSelected: (_) => _setFilter(true),
                ),
              ]),
              const SizedBox(height: 16),
              Expanded(child: _deck.isEmpty ? _empty() : _deckView(all.length)),
              if (_deck.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _swipe(false),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Next'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.ink, minimumSize: const Size.fromHeight(48),
                          side: const BorderSide(color: AppColors.line)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _swipe(true),
                      icon: const Icon(Icons.favorite),
                      label: const Text('Favourite'),
                      iconAlignment: IconAlignment.end,
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.terracotta, minimumSize: const Size.fromHeight(48)),
                    ),
                  ),
                ]),
              ],
            ]),
          );
        },
      ),
    );
  }

  Widget _empty() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.favorite_border, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          const Text('No favourites yet.\nSwipe a proverb right, or tap its heart.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, height: 1.4)),
          const SizedBox(height: 16),
          TextButton(onPressed: () => _setFilter(false), child: const Text('Browse all proverbs')),
        ]),
      );

  Widget _deckView(int total) => LayoutBuilder(builder: (context, c) {
        const peek = 18.0; // how much of each card behind shows below the front card (increased for better visibility)
        final count = math.min(4, _deck.length); // show up to 4 cards in stack for better depth perception
        final h = c.maxHeight - peek * (count - 1);
        final w = c.maxWidth;
        final t = (_drag.dx.abs() / 160).clamp(0.0, 1.0); // front card leaving => others move up

        final cards = <Widget>[];
        for (var depth = count - 1; depth >= 0; depth--) {
          final p = _deck[(_index + depth) % _deck.length];
          if (depth == 0) {
            cards.add(Positioned(
              top: 0, left: 0, right: 0, height: h,
              child: GestureDetector(
                onPanStart: (_) => _busy ? null : _anim.stop(),
                onPanUpdate: (d) {
                  if (_busy) return;
                  setState(() => _drag = Offset(_drag.dx + d.delta.dx, _drag.dy + d.delta.dy * .3));
                },
                onPanEnd: _onPanEnd,
                child: Transform.translate(
                  offset: _drag,
                  child: Transform.rotate(
                    angle: _drag.dx / w * .35,
                    child: Stack(children: [
                      _ProverbCard(proverb: p, total: total, interactive: true),
                      Positioned.fill(child: IgnorePointer(child: _stamp())),
                    ]),
                  ),
                ),
              ),
            ));
          } else {
            final eff = depth - t; // 3 -> 2 -> 1 -> 0 as the front card is dragged away
            final scale = 1 - 0.08 * eff; // more pronounced scale difference
            cards.add(Positioned(
              top: 0, left: 0, right: 0, height: h,
              child: Transform.translate(
                offset: Offset(0, h * 0.04 * eff + peek * eff),
                child: Transform.scale(
                  scale: scale,
                  alignment: Alignment.topCenter,
                  child: IgnorePointer(
                    child: _ProverbCard(proverb: p, total: total, interactive: false, depth: eff),
                  ),
                ),
              ),
            ));
          }
        }
        return Stack(clipBehavior: Clip.none, children: cards);
      });

  /// FAVOURITE / NEXT label that fades in while dragging.
  Widget _stamp() {
    final dx = _drag.dx;
    if (dx.abs() < 24) return const SizedBox.shrink();
    final right = dx > 0;
    final opacity = (dx.abs() / 120).clamp(0.0, 1.0);
    final color = right ? AppColors.terracotta : AppColors.muted;
    return Align(
      alignment: right ? Alignment.topLeft : Alignment.topRight,
      child: Opacity(
        opacity: opacity,
        child: Container(
          margin: const EdgeInsets.all(18),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 2.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (right) Icon(Icons.favorite, color: color, size: 18),
            if (right) const SizedBox(width: 6),
            Text(right ? 'FAVOURITE' : 'NEXT',
                style: TextStyle(color: color, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ]),
        ),
      ),
    );
  }
}

class _ProverbCard extends ConsumerWidget {
  const _ProverbCard({required this.proverb, required this.total, required this.interactive, this.depth = 0});
  final Proverb proverb;
  final int total;
  final bool interactive;
  final double depth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(proverbFavoritesProvider).contains(proverb.id);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 12, 22),
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.surface, AppColors.line, (.28 * depth).clamp(0.0, 1.0)),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Eyebrow('Thimo · ${proverb.id} of $total')),
          IconButton(
            tooltip: 'Copy proverb and meaning',
            onPressed: !interactive
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: proverb.copyText));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Copied. Paste it into a web search to read more.')));
                    }
                  },
            icon: const Icon(Icons.copy_rounded, size: 20, color: AppColors.muted),
          ),
          IconButton(
            tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
            onPressed: !interactive ? null : () => ref.read(proverbFavoritesProvider.notifier).toggle(proverb.id),
            style: IconButton.styleFrom(backgroundColor: isFav ? AppColors.roseTint : Colors.transparent),
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.terracotta : AppColors.muted),
          ),
        ]),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(right: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(proverb.kikuyu, style: t.headlineSmall?.copyWith(fontSize: 25, height: 1.4)),
              const SizedBox(height: 20),
              const KenteStripe(),
              const SizedBox(height: 18),
              const Eyebrow('Meaning', color: AppColors.muted),
              const SizedBox(height: 8),
              Text(proverb.meaning, style: const TextStyle(fontSize: 16.5, height: 1.5, color: AppColors.ink)),
            ]),
          ),
        ),
      ]),
    );
  }
}
