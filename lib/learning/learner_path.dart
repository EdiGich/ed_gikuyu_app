import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One thing to learn: a word, phrase or sentence with its English meaning.
/// [status] is `source` (from the grammar unchanged), `adapted` (from the
/// grammar with spelling or English cleaned up), `drafted` (written for
/// this curriculum) or `asb` (from an African Storybook book; the lesson
/// carries its [LessonCredit]). [source] is the grammar card key, e.g. `4.4:6#0`.
class LearnerItem {
  const LearnerItem({required this.kikuyu, required this.english, this.note, this.source, this.status = 'source'});
  final String kikuyu, english, status;
  final String? note, source;

  /// Grammar section of the source card, e.g. `4.4`.
  String? get section => source?.split(':').first;

  /// Grammar slide key (`lessonId:slideIndex`, 0-based), if any.
  String? get slideRef => source?.split('#').first;

  factory LearnerItem.fromJson(Map<String, dynamic> j) => LearnerItem(
        kikuyu: j['k'] as String,
        english: j['e'] as String,
        note: j['note'] as String?,
        source: j['src'] as String?,
        status: j['status'] as String? ?? 'source',
      );
}

/// Attribution for a lesson taken from an openly licensed book.
class LessonCredit {
  const LessonCredit({required this.title, required this.author, required this.translators,
    required this.publisher, required this.copyright, required this.licence, required this.licenceUrl,
    required this.url, required this.changes, this.englishTitle, this.englishUrl});
  final String title, author, publisher, copyright, licence, licenceUrl, url, changes;
  final List<String> translators;
  final String? englishTitle, englishUrl;

  /// One line, e.g. "Nĩ nyendete by Patience M, translated by …".
  String get line {
    final by = translators.isEmpty ? '' : ', translated by ${translators.join(' and ')}';
    return '“$title” by $author$by. $copyright, $licence. $publisher.';
  }

  factory LessonCredit.fromJson(Map<String, dynamic> j) => LessonCredit(
        title: j['title'] as String,
        author: j['author'] as String,
        translators: [for (final t in j['translators'] as List? ?? const []) t as String],
        publisher: j['publisher'] as String,
        copyright: j['copyright'] as String,
        licence: j['licence'] as String,
        licenceUrl: j['licenceUrl'] as String,
        url: j['url'] as String,
        changes: j['changes'] as String,
        englishTitle: j['englishTitle'] as String?,
        englishUrl: j['englishUrl'] as String?,
      );
}

class LearnerLesson {
  const LearnerLesson({required this.id, required this.title, required this.objective,
    required this.tip, required this.items, this.sources = const [], this.credit});
  final String id, title, objective, tip;
  final List<LearnerItem> items;

  /// Set when the lesson's text comes from an openly licensed book.
  final LessonCredit? credit;

  /// Grammar sections this lesson draws on; used to find related practice.
  final List<String> sources;

  /// Intro, one page per item, quick check and completion.
  int get pageCount => items.length + 3;

  factory LearnerLesson.fromJson(Map<String, dynamic> j) => LearnerLesson(
        id: j['id'] as String,
        title: j['title'] as String,
        objective: j['objective'] as String,
        tip: j['tip'] as String,
        items: [for (final i in j['items'] as List) LearnerItem.fromJson(i as Map<String, dynamic>)],
        sources: [for (final s in j['sources'] as List? ?? const []) s as String],
        credit: j['credit'] == null ? null : LessonCredit.fromJson(j['credit'] as Map<String, dynamic>),
      );
}

class LearnerUnit {
  const LearnerUnit({required this.id, required this.number, required this.title,
    required this.titleKikuyu, required this.level, required this.icon, required this.blurb, required this.lessons});
  final String id, title, titleKikuyu, level, icon, blurb;
  final int number;
  final List<LearnerLesson> lessons;

  /// Grammar sections used by any lesson in this unit.
  Set<String> get sources => {for (final l in lessons) ...l.sources};

  factory LearnerUnit.fromJson(Map<String, dynamic> j) => LearnerUnit(
        id: j['id'] as String,
        number: j['number'] as int,
        title: j['title'] as String,
        titleKikuyu: j['titleKikuyu'] as String? ?? '',
        level: j['level'] as String,
        icon: j['icon'] as String,
        blurb: j['blurb'] as String,
        lessons: [for (final l in j['lessons'] as List) LearnerLesson.fromJson(l as Map<String, dynamic>)],
      );
}

/// The learner-facing curriculum, ordered by everyday usefulness.
/// Built by `tools/build_learner_path.py`.
class LearnerPath {
  LearnerPath(this.units) {
    for (final unit in units) {
      for (final lesson in unit.lessons) {
        _lessons[lesson.id] = lesson;
        _unitOf[lesson.id] = unit;
        for (final item in lesson.items) {
          final ref = item.slideRef;
          if (ref != null) _bySlide.putIfAbsent(ref, () => lesson.id);
        }
        for (final section in lesson.sources) {
          _bySection.putIfAbsent(section, () => lesson.id);
        }
      }
    }
  }
  final List<LearnerUnit> units;
  final _lessons = <String, LearnerLesson>{};
  final _unitOf = <String, LearnerUnit>{};
  final _bySlide = <String, String>{};
  final _bySection = <String, String>{};

  factory LearnerPath.fromJson(Map<String, dynamic> j) =>
      LearnerPath([for (final u in j['units'] as List) LearnerUnit.fromJson(u as Map<String, dynamic>)]);

  List<LearnerLesson> get lessons => [for (final u in units) ...u.lessons];
  LearnerLesson? lesson(String id) => _lessons[id];
  LearnerUnit? unitOf(String lessonId) => _unitOf[lessonId];

  /// The lesson that teaches a grammar slide or section, if there is one.
  /// Old practice questions, bookmarks and tutor citations use grammar IDs.
  String? lessonForSource(String grammarLessonId, [int? slideIndex]) {
    if (slideIndex != null) {
      final exact = _bySlide['$grammarLessonId:$slideIndex'];
      if (exact != null) return exact;
    }
    final direct = _bySection[grammarLessonId];
    if (direct != null) return direct;
    // A subsection (4.7.3) falls back to its parent section (4.7), and vice versa.
    for (final entry in _bySection.entries) {
      if (grammarLessonId.startsWith('${entry.key}.') || entry.key.startsWith('$grammarLessonId.')) return entry.value;
    }
    return null;
  }
}

final learnerPathProvider = FutureProvider<LearnerPath>((ref) async {
  final raw = await rootBundle.loadString('assets/curriculum/learner_path.json');
  return LearnerPath.fromJson(jsonDecode(raw) as Map<String, dynamic>);
});
