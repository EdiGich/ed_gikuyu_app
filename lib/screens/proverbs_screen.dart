import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../proverbs/proverbs_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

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
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ScreenHeader(
                eyebrow: 'Thimo · Proverbs',
                title: 'Words of the elders.',
                subtitle: 'Swipe right to keep one. Swipe left for the next.',
              ),
              if(ref.read(proverbFavoritesProvider.notifier).persistenceWarning!=null)
                Text(ref.read(proverbFavoritesProvider.notifier).persistenceWarning!,style: TextStyle(color:AppColors.foreground(context, AppColors.terracotta))),
              Wrap(spacing:8,runSpacing:4,children: [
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
              Expanded(child: _deck.isEmpty ? _empty() : _deckView(all.length)),
              if (_deck.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(children: [
                  IconButton(tooltip: 'Previous proverb', onPressed: _busy ? null : () { _anim.stop(); setState(() { _drag = Offset.zero; _index = (_index - 1 + _deck.length) % _deck.length; }); }, icon: const Icon(Icons.skip_previous)),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : () => _swipe(false),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.adapt(context, AppColors.ink), minimumSize: const Size.fromHeight(48),
                          side:  BorderSide(color: AppColors.adapt(context, AppColors.line))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : () => _swipe(true),
                      icon: const Icon(Icons.favorite),
                      label: const Text('Favourite'),
                      iconAlignment: IconAlignment.end,
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48)),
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
           Icon(Icons.favorite_border, size: 40, color: AppColors.adapt(context, AppColors.muted)),
          const SizedBox(height: 12),
           Text('No favourites yet.\nSwipe a proverb right, or tap its heart.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), height: 1.4)),
          const SizedBox(height: 16),
          TextButton(onPressed: () => _setFilter(false), child: const Text('Browse all proverbs')),
        ]),
      );

  Widget _deckView(int total) => LayoutBuilder(builder: (context, c) {
    final w = c.maxWidth;
    return ClipRRect(borderRadius: BorderRadius.circular(24), child: Stack(fit: StackFit.expand, children: [
      Container(decoration: BoxDecoration(color: AppColors.adapt(context, AppColors.greenTint), borderRadius: BorderRadius.circular(24))),
      GestureDetector(
        onHorizontalDragStart: (_) { if (!_busy) _anim.stop(); },
        onHorizontalDragUpdate: (d) { if (!_busy) setState(() => _drag = Offset((_drag.dx + d.delta.dx).clamp(-w, w).toDouble(), 0)); },
        onHorizontalDragEnd: _onPanEnd,
        onHorizontalDragCancel: () { if (!_busy) _animateTo(Offset.zero, () {}); },
        child: Transform.translate(offset: _drag, child: _ProverbCard(key: ValueKey(_deck[_index].id), proverb: _deck[_index], total: total, interactive: !_busy)),
      ),
    ]));
  });
}

class _ProverbCard extends ConsumerWidget {
  const _ProverbCard({super.key, required this.proverb, required this.total, required this.interactive});
  final Proverb proverb;
  final int total;
  final bool interactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(proverbFavoritesProvider).contains(proverb.id);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.adapt(context, AppColors.bg),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.foreground(context, AppColors.green), width: 3),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFA6B89F))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Eyebrow('Thimo · ${proverb.id} of $total')),
          IconButton(tooltip: 'Share proverb', onPressed: interactive ? () => Share.share(proverb.copyText) : null, icon:  Icon(Icons.share_outlined, size: 20, color: AppColors.foreground(context, AppColors.green))),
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
            icon:  Icon(Icons.copy_rounded, size: 20, color: AppColors.adapt(context, AppColors.muted)),
          ),
          IconButton(
            tooltip: isFav ? 'Remove from favourites' : 'Add to favourites',
            onPressed: !interactive ? null : () => ref.read(proverbFavoritesProvider.notifier).toggle(proverb.id),
            style: IconButton.styleFrom(backgroundColor: isFav ? AppColors.adapt(context, AppColors.roseTint) : Colors.transparent),
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? AppColors.foreground(context, AppColors.terracotta) : AppColors.adapt(context, AppColors.muted)),
          ),
        ]),
        const SizedBox(height: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(proverb.kikuyu, style: t.headlineSmall?.copyWith(fontSize: 25, height: 1.4, color: AppColors.foreground(context, AppColors.green))),
          const SizedBox(height: 20),
          const KenteStripe(),
          const SizedBox(height: 18),
          const Eyebrow('Meaning', color: AppColors.muted),
          const SizedBox(height: 8),
          Text(proverb.meaning, style:  TextStyle(fontSize: 16.5, height: 1.5, color: AppColors.adapt(context, AppColors.ink))),
          if (proverb.wordByWord.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Eyebrow('Word by word', color: AppColors.muted),
            const SizedBox(height: 8),
            _buildWordByWordChips(context),
          ],
          if (proverb.whenToUse != null) ...[
            const SizedBox(height: 16),
            const Eyebrow('When to use it', color: AppColors.muted),
            const SizedBox(height: 8), Text(proverb.whenToUse!),
          ],
          if (proverb.example != null) ...[
            const SizedBox(height: 16),
            const Eyebrow('Illustrative example', color: AppColors.muted),
            const SizedBox(height: 8), Text(proverb.example!),
          ],
          if (proverb.community != null) ...[
            const SizedBox(height: 16), Text('Traditional knowledge: ${proverb.community}'),
          ],
          if (proverb.sourceUrl != null) ...[
            const SizedBox(height: 8), SelectableText(proverb.sourceUrl!),
          ],
        ]),
      ])),
    );
  }

  Widget _buildWordByWordChips(BuildContext context) {
    final entries = proverb.wordByWord;
    if (entries.isEmpty) return const SizedBox.shrink();

    final totalChars = entries.fold<int>(0, (sum, e) => sum + e.word.length + e.translation.length + 3);
    final fontSize = totalChars > 300 ? 8.0 : totalChars > 200 ? 9.0 : totalChars > 120 ? 10.0 : 11.0;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final entry in entries)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.adapt(context, AppColors.greenTint),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${entry.word} = ${entry.translation}',
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1.3,
                  color: AppColors.foreground(context, AppColors.green),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
