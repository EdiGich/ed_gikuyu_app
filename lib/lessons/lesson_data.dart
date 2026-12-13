import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../grammar_path/grammar_path_data.dart';

/// Canonical, source-linked slide. Layout is preserved rather than guessed.
class SourceSlide {
  const SourceSlide({required this.kind, required this.body,
    required this.startLine, required this.endLine, this.startPage, this.endPage});
  final String kind, body;
  final int startLine, endLine;
  final int? startPage, endPage;

  factory SourceSlide.fromJson(Map<String, dynamic> j) => SourceSlide(
    kind: j['kind'] as String, body: j['body'] as String,
    startLine: j['startLine'] as int, endLine: j['endLine'] as int,
    startPage: j['startPage'] as int?, endPage: j['endPage'] as int?,
  );

  String get sourceLabel {
    final pages = startPage == null ? '' : startPage == endPage
        ? 'PDF page $startPage · ' : 'PDF pages $startPage–$endPage · ';
    return '${pages}Markdown lines $startLine–$endLine';
  }
}

class Lesson {
  const Lesson({required this.id, required this.title, required this.slides,
    required this.referenceOnly});
  final String id, title;
  final List<SourceSlide> slides;
  final bool referenceOnly;
}

class GlossEntry {
  const GlossEntry(this.abbr, this.meaning);
  final String abbr, meaning;
}

class LessonBundle {
  const LessonBundle(this.lessons, this.glossary, {this.sourceSha256 = ''});
  final String sourceSha256;
  final Map<String, Lesson> lessons;
  final List<GlossEntry> glossary;
  bool has(String id) => lessons[id]?.slides.isNotEmpty ?? false;
  Lesson? lesson(String id) => lessons[id];

  factory LessonBundle.fromJson(Map<String, dynamic> j) {
    if (j['version'] != 2) throw const FormatException('Unsupported grammar bundle version');
    final lessons = <String, Lesson>{};
    (j['lessons'] as Map<String, dynamic>).forEach((id, value) {
      final m = value as Map<String, dynamic>;
      final slides = (m['slides'] as List).map((s) {
        final slide = s as Map<String, dynamic>;
        if (slide['t'] != 'source') throw const FormatException('Unknown grammar slide type');
        return SourceSlide.fromJson(slide);
      }).toList(growable: false);
      if (slides.isEmpty || slides.any((s) => s.body.trim().isEmpty)) {
        throw FormatException('Empty grammar lesson: $id');
      }
      lessons[id] = Lesson(id: id, title: m['title'] as String,
        referenceOnly: m['referenceOnly'] as bool, slides: slides);
    });
    final gloss = (j['glossary'] as List).map((e) =>
        GlossEntry((e as Map)['abbr'] as String, e['meaning'] as String)).toList();
    return LessonBundle(lessons, gloss, sourceSha256: j['sourceSha256'] as String);
  }
}

final lessonBundleProvider = FutureProvider<LessonBundle>((ref) async {
  final chaptersFuture = ref.watch(grammarPathProvider.future);
  final raw = await rootBundle.loadString('assets/lessons/lessons.json');
  final bundle = LessonBundle.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  final chapters = await chaptersFuture;
  for (final chapter in chapters) {
    for (final node in flattenNodes(chapter.topics)) {
      if (!bundle.has(node.id)) throw FormatException('Missing grammar lesson: ${node.id}');
    }
  }
  return bundle;
});

/// Depth-first, in book order.
List<PathNode> flattenNodes(Iterable<PathNode> nodes) =>
    [for (final n in nodes) ...[n, ...flattenNodes(n.children)]];
