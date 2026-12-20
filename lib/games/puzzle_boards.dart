import 'dart:math';
import 'package:flutter/material.dart';
import 'game_content.dart';
import 'game_visuals.dart';

/// Cards remain face-down until selected. Mismatches stay visible until the
/// learner explicitly continues, avoiding timers and accidental selection.
class MemoryBoard extends StatefulWidget {
  const MemoryBoard({super.key, required this.round, required this.accent, required this.onResult});
  final GameRound round;
  final Color accent;
  final ValueChanged<bool> onResult;

  @override
  State<MemoryBoard> createState() => _MemoryBoardState();
}

class _MemoryBoardState extends State<MemoryBoard> {
  late final List<({String pair, String text, bool word})> _cards;
  final _matched = <int>{};
  int? _first, _second;
  int _misses = 0;
  int get _allowedMisses => widget.round.pairs.length;

  @override
  void initState() {
    super.initState();
    _cards = [for (final e in widget.round.pairs.entries) ...[
      (pair: e.key, text: e.key, word: true),
      (pair: e.key, text: e.value, word: false),
    ]]..shuffle(Random());
  }

  void _flip(int i) {
    if (_matched.contains(i) || _first == i || _second != null) return;
    if (_first == null) {
      setState(() => _first = i);
      return;
    }
    final first = _first!;
    final match = _cards[first].pair == _cards[i].pair && _cards[first].word != _cards[i].word;
    setState(() {
      if (match) {
        _matched.addAll([first, i]);
        _first = null;
      } else {
        _second = i;
        _misses++;
      }
    });
    if (_matched.length == _cards.length) widget.onResult(_misses <= _allowedMisses);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text('${_matched.length ~/ 2} of ${_cards.length ~/ 2} pairs found', textAlign: TextAlign.center),
    Text('Mismatches: $_misses \u00b7 target: $_allowedMisses or fewer', textAlign: TextAlign.center),
    const SizedBox(height: 12),
    LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth >= 620 ? 3 : 2;
      final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
      return Wrap(spacing: 10, runSpacing: 10, children: [
        for (var i = 0; i < _cards.length; i++) SizedBox(width: width, child: _tile(i)),
      ]);
    }),
    const SizedBox(height: 12),
    if (_second != null) ...[
      const Text('Those cards do not match. Remember them and try again.', textAlign: TextAlign.center),
      OutlinedButton(onPressed: () => setState(() { _first = null; _second = null; }), child: const Text('Turn cards back')),
    ] else if (_matched.length < _cards.length)
      Text(_first == null ? 'Turn over a card.' : 'Find its matching card.', textAlign: TextAlign.center),
  ]);

  Widget _tile(int i) {
    final matched = _matched.contains(i);
    final visible = matched || _first == i || _second == i;
    return Semantics(label: 'Card ${i + 1}', child: GameTile(
      label: visible ? '${_cards[i].word ? 'Gĩkũyũ' : 'English'}\n${_cards[i].text}' : 'Card ${i + 1}',
      accent: widget.accent, large: true, correct: matched,
      selected: visible && !matched, icon: visible ? null : Icons.help_outline,
      onTap: matched || _first == i || _second != null ? null : () => _flip(i),
    ));
  }
}

/// Tap two endpoints instead of requiring drag gestures. All eight straight
/// directions are supported, and accidental non-linear selections are ignored.
class WordSearchBoard extends StatefulWidget {
  const WordSearchBoard({super.key, required this.round, required this.accent, required this.onResult});
  final GameRound round;
  final Color accent;
  final ValueChanged<bool> onResult;
  @override
  State<WordSearchBoard> createState() => _WordSearchBoardState();
}

class _WordSearchBoardState extends State<WordSearchBoard> {
  int? _start;
  List<int> _line = const [];
  bool _finished = false;
  String? _notice;

  void _tap(int i) {
    if (_finished) return;
    if (_start == null || _start == i) {
      setState(() { _start = _start == i ? null : i; _notice = null; });
      return;
    }
    final line = wordGridLine(sqrt(widget.round.grid.length).round(), _start!, i);
    if (line.length != widget.round.answer.length) {
      setState(() { _start = i; _notice = 'Select a straight line of ${widget.round.answer.length} letters.'; });
      return;
    }
    setState(() { _line = line; _finished = true; });
    widget.onResult(wordGridMatches(widget.round.grid, line, widget.round.answer));
  }

  @override
  Widget build(BuildContext context) {
    final size = sqrt(widget.round.grid.length).round();
    final scheme = Theme.of(context).colorScheme;
    return Column(children: [
      Text('Find ${widget.round.answer.length} letters in a straight line. Tap the first and last letters.', textAlign: TextAlign.center),
      const SizedBox(height: 12),
      ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: LayoutBuilder(builder: (context, constraints) {
        final width = max(44.0, (constraints.maxWidth - 4 * (size - 1)) / size);
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: Column(children: [
          for (var row = 0; row < size; row++) Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var col = 0; col < size; col++) Padding(padding: EdgeInsets.only(right: col == size - 1 ? 0 : 4), child: Builder(builder: (context) {
              final i = row * size + col;
              final selected = _start == i || _line.contains(i);
              return Semantics(button: true, selected: selected, label: 'Row ${row + 1}, column ${col + 1}: ${widget.round.grid[i]}', excludeSemantics: true,
                child: Material(color: selected ? widget.accent : scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8), child: InkWell(
                  onTap: _finished ? null : () => _tap(i), borderRadius: BorderRadius.circular(8), child: SizedBox(width: width, height: 48, child: Center(child: Text(widget.round.grid[i], style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: selected ? Colors.white : scheme.onSurface)))),
                )));
            })),
          ])),
        ]));
      })),
      if (_notice != null) Text(_notice!, textAlign: TextAlign.center),
      if (_start != null && !_finished) TextButton(onPressed: () => setState(() { _start = null; _notice = null; }), child: const Text('Clear selection')),
    ]);
  }
}