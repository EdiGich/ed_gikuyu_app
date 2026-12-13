import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';

void main() {
  test('historical proverb sharing is unchanged', () {
    final p = Proverb.fromJson({'id': 1, 'kikuyu': 'Example', 'meaning': 'Meaning'});
    expect(p.copyText, 'Example\nMeaning');
    expect(p.whenToUse, isNull);
  });
  test('context requires both approval flags', () {
    final data = <String, dynamic>{'id': 101, 'kikuyu': 'Example', 'meaning': 'Meaning',
      'whenToUse': 'Context', 'example': 'Illustration', 'sourceUrl': 'https://example.org',
      'community': 'Agĩkũyũ', 'linguisticReview': 'approved', 'rightsReview': 'pending'};
    expect(Proverb.fromJson(data).whenToUse, isNull);
    data['rightsReview'] = 'approved';
    final p = Proverb.fromJson(data);
    expect(p.whenToUse, 'Context');
    expect(p.copyText, contains('Illustrative example: Illustration'));
    expect(p.copyText, contains('Research source: https://example.org'));
  });
}
