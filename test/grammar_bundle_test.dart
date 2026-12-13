import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/grammar_path/grammar_path_data.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every path topic resolves to a nonempty offline lesson', () async {
    final path = jsonDecode(await rootBundle.loadString('assets/curriculum/grammar_path.json')) as Map<String, dynamic>;
    final bundle = LessonBundle.fromJson(jsonDecode(await rootBundle.loadString('assets/lessons/lessons.json')) as Map<String, dynamic>);
    final chapters = (path['chapters'] as List).map((e) => PathChapter.fromJson(e as Map<String, dynamic>));
    final ids = chapters.expand((c) => flattenNodes(c.topics)).map((n) => n.id).toSet();
    expect(ids.length, 184);
    expect(bundle.lessons.length, 188);
    for (final id in ids) {
      expect(bundle.has(id), isTrue, reason: 'Missing lesson $id');
    }
    for (final id in 'ABCDEFG'.split('')) {
      expect(bundle.lesson(id)!.slides.map((s) => s.body).join('\n'), contains('Appendix $id'));
    }
    final phonology = bundle.lesson('1.1.1')!.slides.map((s) => s.body).join('\n');
    for (final word in ['tua', 'kua', 'mbũtũ', 'mbũkũ', 'mata', 'maka']) {
      expect(phonology, contains(word));
    }
    expect(bundle.lesson('8.4')!.slides.map((s) => s.body).join('\n'), isNot(contains('Appendix A')));
  });
}
