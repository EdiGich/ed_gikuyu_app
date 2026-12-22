import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../proverbs/proverbs_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';

/// Stack of proverb cards. Swipe left = next, swipe right = favourite + next.
/// The deck loops 1..N forever.
class ProverbsScreen extends ConsumerStatefulWidget {
  const ProverbsScreen({super.key, this.showDaily = false, this.initialProverbId});
  final bool showDaily;
  final int? initialProverbId;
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
    if (MediaQuery.disableAnimationsOf(context)) {
      _anim.stop();
      setState(() => _drag = to);
      done();
      return;
    }
    _from = _drag;
    _to = to;
    _onDone = done;
    _anim.forward(from: 0);
  }

  void _setFilter(bool favOnly) {
    _anim.stop();
    _onDone = null;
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
    setState(() => _busy = true);
    final card = _deck[_index];
    // Highlight the heart straight away so it is visible while the card flies off.
    if (right) ref.read(proverbFavoritesProvider.notifier).add(card.id);
    final w = MediaQuery.sizeOf(context).width;
    _animateTo(Offset((right ? 1 : -1) * w * 1.4, _drag.dy), () {
      if (!mounted) return;
      setState(() {
        _index = _deck.isEmpty ? 0 : (_index + 1) % _deck.length;
        _drag = Offset.zero;
        _busy = false;
      });
    });
  }

  void _previous() {
    if (_busy || _deck.isEmpty) return;
    _anim.stop();
    setState(() {
      _drag = Offset.zero;
      _index = (_index - 1 + _deck.length) % _deck.length;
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
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load proverbs: $e')),
        data: (all) {
          if (!_ready) {
            _all = all;
            _deck = all;
            int startIndex = 0;
            if (widget.initialProverbId != null) {
              startIndex = all.indexWhere((p) => p.id == widget.initialProverbId);
              if (startIndex < 0) startIndex = 0;
            } else if (widget.showDaily && all.isNotEmpty) {
              final d = DateTime.now();
              startIndex = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2020)).inDays % all.length;
            }
            _index = startIndex;
            _ready = true;
          }
          if (_favOnly && !_busy && !_anim.isAnimating) {
            final previous = _deck.isEmpty ? null : _deck[_index].id;
            _deck = all.where((p) => favs.contains(p.id)).toList();
            final keep = _deck.indexWhere((p) => p.id == previous);
            _index = keep >= 0 ? keep : 0;
          }
          final warning = ref.read(proverbFavoritesProvider.notifier).persistenceWarning;
          return LayoutBuilder(builder: (context, box) {
          // With large text or a short screen the header leaves the card no room:
          // scroll the page and give the card a fixed height instead.
          final compact = box.maxHeight < 620 || MediaQuery.textScalerOf(context).scale(10) > 13;
          final deckHeight = (box.maxHeight * .72).clamp(440.0, 620.0);
          final deck = _deck.isEmpty ? _empty() : _deckView(all.length);
          final column = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ScreenHeader(
                eyebrow: 'Thimo · Proverbs',
                title: 'Words of the elders.',
                subtitle: 'Swipe right to keep one. Swipe left for the next.',
              ),
              if (warning != null)
                Text(warning, style: TextStyle(color: AppColors.foreground(context, AppColors.terracotta))),
              Wrap(spacing: 8, runSpacing: 4, children: [
                ChoiceChip(
                  label: Text('All ${all.length}'),
                  selected: !_favOnly,
                  onSelected: (_) => _setFilter(false),
                ),
                ChoiceChip(
                  label: Text('Favourites ${favs.length}'),
                  selected: _favOnly,
                  onSelected: (_) => _setFilter(true),
                ),
              ]),
              TextButton.icon(onPressed: _busy || all.isEmpty ? null : () { _setFilter(false); final d = DateTime.now(); setState(() => _index = DateTime.utc(d.year,d.month,d.day).difference(DateTime.utc(2020)).inDays % all.length); }, icon: const Icon(Icons.today), label: const Text('Proverb of the day')),
              const SizedBox(height: 4),
              if (compact) SizedBox(height: deckHeight, child: deck) else Expanded(child: deck),
              if (_deck.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: _navButton(context, 'Previous', Icons.arrow_back, _busy ? null : _previous, iconAtEnd: false)),
                  const SizedBox(width: 12),
                  Expanded(child: _navButton(context, 'Next', Icons.arrow_forward, _busy ? null : () => _swipe(false), iconAtEnd: true)),
                ]),
              ],
            ]);
          const padding = EdgeInsets.fromLTRB(24, 0, 24, 16);
          return compact
              ? SingleChildScrollView(padding: padding, child: column)
              : Padding(padding: padding, child: column);
          });
        },
      ),
    );
  }

  Widget _navButton(BuildContext context, String label, IconData icon, VoidCallback? onPressed, {required bool iconAtEnd}) =>
      OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label),
        iconAlignment: iconAtEnd ? IconAlignment.end : IconAlignment.start,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.adapt(context, AppColors.ink), minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: AppColors.adapt(context, AppColors.line))),
      );

  Widget _empty() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.favorite_border, size: 40, color: AppColors.adapt(context, AppColors.muted)),
          const SizedBox(height: 12),
          Text('No favourites yet.\nSwipe a proverb right, or tap its heart.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), height: 1.4)),
          const SizedBox(height: 16),
          TextButton(onPressed: () => _setFilter(false), child: const Text('Browse all proverbs')),
        ]),
      );

  /// The current card, with the previous and next proverbs peeking out behind it.
  /// The next card grows into place while the top card is dragged away.
  Widget _deckView(int total) => LayoutBuilder(builder: (context, c) {
    final w = c.maxWidth;
    final calm = MediaQuery.disableAnimationsOf(context);
    final n = _deck.length;
    final next = n > 1 ? _deck[(_index + 1) % n] : null;
    final prev = n > 2 ? _deck[(_index - 1 + n) % n] : null;
    final pull = (_drag.dx.abs() / (w * .6)).clamp(0.0, 1.0);

    Widget peek(Proverb p, int side) {
      final grow = side == 1 ? pull : 0.0;
      return Positioned.fill(
        top: 26 - 20 * grow, bottom: 26 - 20 * grow,
        child: ExcludeSemantics(
          child: Transform.translate(
            offset: Offset(side * 22 * (1 - grow), 0),
            child: Transform.rotate(
              angle: calm ? 0 : side * .04 * (1 - grow),
              child: Transform.scale(scale: .92 + .06 * grow, child: _PeekCard(proverb: p)),
            ),
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: [
      if (prev != null) peek(prev, -1),
      if (next != null) peek(next, 1),
      Positioned.fill(
        left: 12, right: 12,
        child: GestureDetector(
          onHorizontalDragStart: (_) { if (!_busy) _anim.stop(); },
          onHorizontalDragUpdate: (d) { if (!_busy) setState(() => _drag = Offset((_drag.dx + d.delta.dx).clamp(-w, w).toDouble(), 0)); },
          onHorizontalDragEnd: _onPanEnd,
          onHorizontalDragCancel: () { if (!_busy) _animateTo(Offset.zero, () {}); },
          child: Transform.translate(
            offset: _drag,
            child: Transform.rotate(
              angle: calm ? 0 : _drag.dx / w * .08,
              child: _ProverbCard(key: ValueKey(_deck[_index].id), proverb: _deck[_index], total: total, interactive: !_busy),
            ),
          ),
        ),
      ),
    ]);
  });
}

/// Card colours, picked by proverb id so each card differs from its neighbours.
List<Color> proverbPalette(int id) => AppPalettes.pick(id - 1);

class _PeekCard extends StatelessWidget {
  const _PeekCard({required this.proverb});
  final Proverb proverb;
  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .18), borderRadius: BorderRadius.circular(28)),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28)),
        child: TexturedBackground(colors: proverbPalette(proverb.id)),
      );
}

class _ProverbCard extends ConsumerWidget {
  const _ProverbCard({super.key, required this.proverb, required this.total, required this.interactive});
  final Proverb proverb;
  final int total;
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(proverbFavoritesProvider).contains(proverb.id);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 24, offset: const Offset(0, 10))],
      ),
      child: Stack(fit: StackFit.expand, children: [
        TexturedBackground(colors: proverbPalette(proverb.id)),
        Positioned(
          right: 10, bottom: 10,
          child: ExcludeSemantics(child: Text('\u201D', style: TextStyle(
            fontSize: 200, height: 1, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: .10)))),
        ),
        // Darken behind the text (top) so white text
        // stays readable on every palette, leaving the texture visible below.
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          stops: [0, .55, 1], colors: [Color(0x66000000), Color(0x1A000000), Color(0x40000000)]))),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: _GlassPill(child: Text('${proverb.id} OF $total',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: .6)))),
              const SizedBox(width: 8),
              _FrostedButton(
                tooltip: 'Share proverb', icon: Icons.share_outlined,
                onPressed: interactive ? () => Share.share(proverb.copyText) : null,
              ),
              const SizedBox(width: 6),
              _FrostedButton(
                tooltip: 'Copy proverb and meaning', icon: Icons.copy_rounded,
                onPressed: !interactive ? null : () async {
                  await Clipboard.setData(ClipboardData(text: proverb.copyText));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Copied. Paste it into a web search to read more.')));
                  }
                },
              ),
              const SizedBox(width: 6),
              _FrostedButton(
                tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
                icon: isFav ? Icons.favorite : Icons.favorite_border,
                selected: isFav,
                onPressed: interactive ? () => ref.read(proverbFavoritesProvider.notifier).toggle(proverb.id) : null,
              ),
            ]),
            const SizedBox(height: 18),
            // Content sits at the top, under the heart, sized to fill the card:
            // short proverbs get large type, long ones shrink instead of being cut off.
            Expanded(child: _FittedProverbFace(proverb: proverb)),
          ]),
        ),
      ]),
    );
  }
}

/// The proverb, its meaning and the word-by-word chips, scaled to fill the space.
/// It measures the content at a scale and keeps the largest scale that fits, so a
/// short proverb gets large type and a long one shrinks. The scale is cached per
/// proverb and size, so dragging the card does not re-measure every frame.
class _FittedProverbFace extends StatelessWidget {
  const _FittedProverbFace({required this.proverb});
  final Proverb proverb;

  static const _minScale = .6, _maxScale = 1.7;
  static const _shadow = [Shadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 2))];
  static const _chipSpacing = 6.0, _chipPadV = 4.0, _chipBorder = 1.0;
  static final _cache = <String, double>{};

  /// Long word lists start from smaller chips, so the proverb keeps the most room.
  double get _chipBase {
    final chars = proverb.wordByWord.fold<int>(0, (sum, e) => sum + e.word.length + e.translation.length + 2);
    return chars > 220 ? 11.0 : chars > 150 ? 12.0 : 13.0;
  }

  double get _chipPadH => _chipBase < 13 ? 6.0 : 8.0;

  TextStyle _title(BuildContext context, double s) => (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
      .copyWith(fontSize: 27 * s, height: 1.3, color: Colors.white, shadows: _shadow);
  TextStyle _meaning(double s) => TextStyle(
      fontSize: 15.5 * math.min(s, 1.3), height: 1.45, color: Colors.white.withValues(alpha: .92), shadows: _shadow);
  TextStyle _label() => TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .6, color: Colors.white.withValues(alpha: .75));
  TextStyle _chip(double s) => TextStyle(fontSize: _chipBase * s, height: 1.3);
  TextSpan _chipSpan(WordByWordEntry e) => TextSpan(children: [
        TextSpan(text: e.word, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        TextSpan(text: '  ${e.translation}', style: TextStyle(color: Colors.white.withValues(alpha: .85))),
      ]);

  double _measure(BuildContext context, double s, double width) {
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    double paint(InlineSpan span, double maxWidth, [List<double>? widthOut]) {
      final tp = TextPainter(text: span, textDirection: TextDirection.ltr, textScaler: scaler)..layout(maxWidth: maxWidth);
      widthOut?.add(tp.width);
      final h = tp.height;
      tp.dispose();
      return h;
    }
    var h = paint(TextSpan(text: proverb.kikuyu, style: base.merge(_title(context, s))), width)
        + 10 + paint(TextSpan(text: proverb.meaning, style: base.merge(_meaning(s))), width);
    if (proverb.wordByWord.isEmpty) return h;
    h += 18 + paint(TextSpan(text: 'WORD BY WORD', style: base.merge(_label())), width) + 8;
    // Lay the chips out the way Wrap does: left to right, a new row when one does not fit.
    final inner = width - 2 * (_chipPadH + _chipBorder);
    var x = 0.0, rowH = 0.0, total = 0.0, rows = 0;
    for (final e in proverb.wordByWord) {
      final w = <double>[];
      final textH = paint(TextSpan(style: base.merge(_chip(s)), children: [_chipSpan(e)]), inner, w);
      final cw = w.first + 2 * (_chipPadH + _chipBorder), ch = textH + 2 * (_chipPadV + _chipBorder);
      if (rows == 0 || x + cw > width + .5) {
        if (rows > 0) total += rowH + _chipSpacing;
        rows++; x = 0; rowH = 0;
      }
      x += cw + _chipSpacing;
      rowH = math.max(rowH, ch);
    }
    return h + total + rowH;
  }

  double _bestScale(BuildContext context, Size size) {
    final key = '${proverb.id}|${size.width.round()}|${size.height.round()}|${MediaQuery.textScalerOf(context).scale(100).round()}';
    final hit = _cache[key];
    if (hit != null) return hit;
    bool fits(double s) => _measure(context, s, size.width) <= size.height;
    var best = _minScale;
    if (fits(_maxScale)) {
      best = _maxScale;
    } else if (fits(_minScale)) {
      var lo = _minScale, hi = _maxScale;
      for (var i = 0; i < 9; i++) {
        final mid = (lo + hi) / 2;
        if (fits(mid)) { lo = mid; } else { hi = mid; }
      }
      best = lo;
    }
    if (_cache.length > 300) _cache.clear();
    return _cache[key] = best;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final s = _bestScale(context, c.biggest);
    return Align(
      alignment: Alignment.topLeft,
      // Safety net: below the smallest scale, shrink the whole block rather than clip it.
      child: FittedBox(
        fit: BoxFit.scaleDown, alignment: Alignment.topLeft,
        child: SizedBox(width: c.maxWidth, child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(proverb.kikuyu, style: _title(context, s)),
            const SizedBox(height: 10),
            Text(proverb.meaning, style: _meaning(s)),
            if (proverb.wordByWord.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('WORD BY WORD', style: _label()),
              const SizedBox(height: 8),
              Wrap(spacing: _chipSpacing, runSpacing: _chipSpacing, children: [
                for (final e in proverb.wordByWord)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: _chipPadH, vertical: _chipPadV),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(8 * math.min(s, 1.3)),
                      border: Border.all(color: Colors.white.withValues(alpha: .22), width: _chipBorder),
                    ),
                    child: Text.rich(_chipSpan(e), style: _chip(s)),
                  ),
              ]),
            ],
          ])),
      ),
    );
  });
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: Colors.white.withValues(alpha: .35)),
        ),
        child: child,
      );
}

/// A round frosted-glass icon button for the card's top row.
class _FrostedButton extends StatelessWidget {
  const _FrostedButton({required this.tooltip, required this.icon, required this.onPressed, this.selected = false});
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool selected;
  @override
  Widget build(BuildContext context) => ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Material(
            color: selected ? Colors.white.withValues(alpha: .95) : Colors.white.withValues(alpha: .16),
            shape: CircleBorder(side: BorderSide(color: Colors.white.withValues(alpha: .45))),
            child: IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, size: 21, color: selected ? AppColors.terracotta : Colors.white),
            ),
          ),
        ),
      );
}
