import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('proverbs.json has 100 unique, non-empty proverbs', () {
    final list = jsonDecode(File('assets/proverbs/proverbs.json').readAsStringSync()) as List;
    expect(list.length, 100);
    expect(list.map((e) => e['id']).toSet().length, 100);
    for (final e in list) {
      expect((e['kikuyu'] as String).trim(), isNotEmpty);
      expect((e['meaning'] as String).trim(), isNotEmpty);
    }
  });
}
