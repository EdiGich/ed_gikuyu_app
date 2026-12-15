import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../lessons/learner_content.dart';
import '../theme/app_theme.dart';
import 'lesson_screen.dart';

/// Local, searchable reference to every section, including front matter.
class GrammarReferenceScreen extends ConsumerStatefulWidget {
  const GrammarReferenceScreen({super.key});
  @override
  ConsumerState<GrammarReferenceScreen> createState() => _GrammarReferenceScreenState();
}

class _GrammarReferenceScreenState extends ConsumerState<GrammarReferenceScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: const Text('Grammar reference')),
      body: ref.watch(lessonBundleProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: TextButton(onPressed: () => ref.invalidate(lessonBundleProvider), child: const Text('Could not load grammar. Retry'))),
        data: (bundle) {
          final q = _query.trim().toLowerCase();
          final matches = <({Lesson lesson, int? slide})>[];
          for (final lesson in bundle.lessons.values) {
            if (isPublicationMatter(lesson.id)) continue;
            if (q.isEmpty || '${lesson.id} ${lesson.title}'.toLowerCase().contains(q)) {
              matches.add((lesson: lesson, slide: null));
            } else {
              for (final index in learnerSlideIndexes(lesson)) {
                if (learnerText(lesson.slides[index].body, title: lesson.title).toLowerCase().contains(q)) {
                  matches.add((lesson: lesson, slide: index));
                }
              }
            }
          }
          return Column(children: [
             Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 8), child: Text(
              'A Basic Sketch Grammar of Gĩkũyũ (Englebretson, ed., 2015). CC BY-NC 3.0. Adapted for offline learning; some diagrams may be incomplete. Available entirely offline.',
              style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13))),
            Padding(padding: const EdgeInsets.all(16), child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search words, examples or sections'),
              onChanged: (value) => setState(() => _query = value),
            )),
            Expanded(child: matches.isEmpty ? const Center(child: Text('No matching sections.')) : ListView.builder(
              itemCount: matches.length,
              itemBuilder: (_, index) {
                final match = matches[index];
                final lesson = match.lesson;
                return ListTile(title: Text(lesson.title), subtitle: Text(match.slide == null ? '${learnerSlideIndexes(lesson).length} cards' : 'Matching learning card'),
                  trailing: const Icon(Icons.chevron_right), onTap: () {
                    final node = PathNode(id: lesson.id, title: lesson.title, children: const []);
                    final chapter = PathChapter(id: 'reference', number: 0, title: 'Grammar reference', friendlyTitle: 'Grammar reference', blurb: '', level: '', icon: 'menu_book', topics: [node]);
                    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonScreen(chapter: chapter, nodes: [node], index: 0, initialSlide: match.slide, referenceMode: true)));
                  });
              },
            )),
          ]);
        },
      ));
  }
}
