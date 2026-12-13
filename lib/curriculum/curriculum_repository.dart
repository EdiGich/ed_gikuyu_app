import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'curriculum_models.dart';

class CurriculumRepository {
  Curriculum? _cache;

  Future<Curriculum> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/curriculum/curriculum.json');
    return _cache = Curriculum.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Grammar excerpts for a lesson (made by tools/extract_excerpts.py).
  /// Returns '' when none are bundled; the generator then marks every card "draft".
  Future<String> excerptFor(LessonSpec lesson) async {
    final parts = <String>[];
    for (final s in lesson.sourceSections) {
      try {
        parts.add('--- Grammar section $s ---\n${await rootBundle.loadString('assets/grammar/excerpts/$s.txt')}');
      } catch (_) {/* excerpt not bundled */}
    }
    return parts.join('\n\n');
  }
}