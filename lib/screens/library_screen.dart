import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../knowledge/knowledge_index.dart';
import '../knowledge/personal_library.dart';
import '../learning/learning_links.dart';
import '../learning/learning_summary.dart';
import '../lessons/lesson_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
import 'vocabulary_review_screen.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});
  @override ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  static const _tabs = ['Words', 'Examples', 'Saved', 'Review', 'Bookmarks'];
  String _query = '';
  int _tab = 0;
  bool _busy = false;
  final _revealed = <String>{};

  Future<void> _write(Future<void> Function(LibraryStore) action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action(ref.read(libraryStoreProvider));
      if (mounted) ref.invalidate(personalLibraryProvider);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save your library. Try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final knowledge = ref.watch(knowledgeProvider);
    final personal = ref.watch(personalLibraryProvider);
    final muted = AppColors.adapt(context, AppColors.muted);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: ScreenHeader(eyebrow: 'Offline language library', title: 'Dictionary & saved words.'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              prefixIcon: Icon(LucideIcons.search, color: muted, size: 20),
              hintText: 'Search Gĩkũyũ or English',
              filled: true,
              fillColor: AppColors.adapt(context, AppColors.surface),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(99), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            for (var i = 0; i < _tabs.length; i++) Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _TabPill(label: _tabs[i], selected: _tab == i, onTap: () => setState(() { _tab = i; _revealed.clear(); })),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(child: knowledge.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(child: TextButton(onPressed: () => ref.invalidate(knowledgeProvider), child: const Text('Could not load language data. Retry'))),
          data: (index) => personal.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Center(child: TextButton(onPressed: () => ref.invalidate(personalLibraryProvider), child: const Text('Could not open saved library. Retry'))),
            data: (library) => _body(index, library),
          ),
        )),
      ]),
    );
  }

  Widget _body(KnowledgeIndex index, PersonalLibrary library) {
    if (_tab == 4) return _bookmarks(library);
    final now = DateTime.now();
    final query = searchKey(_query);
    final found = _tab < 2
        ? index.search(_query, examples: _tab == 1)
        : index.entries.where((e) => library.words.containsKey(e.id)
            && (_tab != 3 || library.words[e.id]!.isDue(now))
            && (query.isEmpty || searchKey(e.card.form).contains(query) || searchKey(e.card.meaning).contains(query))).toList();
    if (_tab == 3) found.sort((a, b) => library.words[a.id]!.due.compareTo(library.words[b.id]!.due));
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        child: Text(_tab == 3 ? '${found.length} due · Recall the meaning, then reveal it.'
            : '${found.length} results · Source-recorded forms; not a complete dictionary.',
          style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13)),
      ),
      if (_tab == 3 && found.isNotEmpty) Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: ArrowPillButton(label: 'Start guided review',
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const VocabularyReviewScreen()))),
      ),
      Expanded(child: found.isEmpty
          ? _emptyState(_tab == 3 ? 'No saved vocabulary due. Save words to start reviewing.'
              : _tab == 2 ? 'Save a word or phrase using the bookmark icon.' : 'No matching entries. Try another spelling.')
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(20, 0, 20, bottom),
              itemCount: found.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _entry(found[i], library))),
    ]);
  }

  Widget _emptyState(String text) => Center(child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const IconBubble(LucideIcons.bookA, color: AppColors.green, size: 56),
          const SizedBox(height: 14),
          Text(text, textAlign: TextAlign.center, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), height: 1.4)),
        ]),
      ));

  Widget _entry(KnowledgeEntry e, PersonalLibrary library) {
    final saved = library.words.containsKey(e.id);
    final reveal = _tab != 3 || _revealed.contains(e.id);
    final green = AppColors.foreground(context, AppColors.green);
    return RaisedTile(accent: AppColors.green, textured: false, padding: const EdgeInsets.fromLTRB(16, 14, 10, 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Eyebrow(e.label, color: AppColors.green),
          const SizedBox(height: 6),
          Text(e.card.form, style: Theme.of(context).textTheme.titleLarge),
        ])),
        IconButton(
          tooltip: saved ? 'Remove from saved words' : 'Save for review',
          onPressed: _busy ? null : () => _write((s) => s.toggleWord(e.id)),
          style: IconButton.styleFrom(backgroundColor: saved ? green.withValues(alpha: .14) : Colors.transparent),
          icon: Icon(saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmark, color: green, size: 20),
        ),
      ]),
      if (reveal) ...[
        Text(e.card.meaning),
        if (e.card.prefix != null) Text('Prefix: ${e.card.prefix}', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        const SizedBox(height: 6),
      ],
      if (_tab == 3) ...[
        if (!reveal) Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: OutlinedButton(onPressed: () => setState(() => _revealed.add(e.id)), child: const Text('Reveal meaning')),
        ) else Wrap(spacing: 8, children: [
          OutlinedButton(onPressed: _busy ? null : () => _write((s) => s.grade(e.id, false)), child: const Text('Again tomorrow')),
          FilledButton(onPressed: _busy ? null : () => _write((s) => s.grade(e.id, true)), child: const Text('Remembered')),
        ]),
      ] else Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => openLearningSource(context, ref, LearningSource(e.lessonId, e.slideIndex)),
          icon: const Icon(LucideIcons.bookOpen, size: 18),
          label: const Text('Open lesson'),
        ),
      ),
    ]));
  }

  Widget _bookmarks(PersonalLibrary library) {
    final bundle = ref.watch(lessonBundleProvider).valueOrNull;
    final items = <({String id, Lesson lesson, int slide})>[];
    for (final id in library.bookmarks) {
      final colon = id.lastIndexOf(':');
      if (colon < 0) continue;
      final l = bundle?.lesson(id.substring(0, colon));
      final slide = int.tryParse(id.substring(colon + 1));
      if (l != null && slide != null && slide >= 0 && slide < l.slides.length && searchKey(l.title).contains(searchKey(_query))) {
        items.add((id: id, lesson: l, slide: slide));
      }
    }
    if (items.isEmpty) return _emptyState('No matching bookmarks. Bookmark a learning card to return to it.');
    return ListView(padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + MediaQuery.paddingOf(context).bottom), children: [
      GroupedCard(children: [
        for (final item in items) GroupedRow(
          icon: LucideIcons.bookmark, accent: AppColors.green, title: item.lesson.title, subtitle: 'Saved learning card',
          onTap: () => openLearningSource(context, ref, LearningSource(item.lesson.id, item.slide)),
          trailing: IconButton(tooltip: 'Remove bookmark', onPressed: _busy ? null : () => _write((s) => s.toggleBookmark(item.id)),
            icon: Icon(LucideIcons.trash2, size: 20, color: AppColors.adapt(context, AppColors.muted))),
        ),
      ]),
    ]);
  }
}

/// A tab as a pill: green when selected.
class _TabPill extends StatelessWidget {
  const _TabPill({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true, selected: selected, label: label, excludeSemantics: true,
        child: Material(
          color: selected ? AppColors.green : AppColors.adapt(context, AppColors.surface),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Text(label, style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.adapt(context, AppColors.ink))),
            ),
          ),
        ),
      );
}
