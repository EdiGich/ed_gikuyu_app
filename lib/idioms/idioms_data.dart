import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A group of idioms, such as feelings or unity.
class IdiomTheme {
  const IdiomTheme({required this.id, required this.label, required this.kikuyu});
  final String id, label, kikuyu;
  factory IdiomTheme.fromJson(Map<String, dynamic> j) =>
      IdiomTheme(id: j['id'] as String, label: j['label'] as String, kikuyu: j['kikuyu'] as String);
}

/// One Gĩkũyũ idiom: what the words say, and what they mean.
class Idiom {
  const Idiom({required this.id, required this.theme, required this.kikuyu, required this.literal,
    required this.meaning, required this.note, this.example, this.exampleEnglish});
  final int id;
  final String theme, kikuyu, literal, meaning, note;
  final String? example, exampleEnglish;

  factory Idiom.fromJson(Map<String, dynamic> j) => Idiom(
        id: j['id'] as int, theme: j['theme'] as String, kikuyu: j['kikuyu'] as String,
        literal: j['literal'] as String, meaning: j['meaning'] as String, note: j['note'] as String,
        example: j['example'] as String?, exampleEnglish: j['exampleEnglish'] as String?,
      );
}

class IdiomBook {
  const IdiomBook({required this.source, required this.themes, required this.idioms});
  final String source;
  final List<IdiomTheme> themes;
  final List<Idiom> idioms;

  IdiomTheme themeOf(Idiom idiom) => themes.firstWhere((t) => t.id == idiom.theme);

  /// The same idiom all day, a different one tomorrow.
  Idiom ofTheDay(DateTime now) {
    final day = DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(2020)).inDays;
    return idioms[day % idioms.length];
  }
}

IdiomBook decodeIdioms(String raw) {
  final j = jsonDecode(raw) as Map<String, dynamic>;
  final themes = (j['themes'] as List).cast<Map<String, dynamic>>().map(IdiomTheme.fromJson).toList();
  final known = {for (final t in themes) t.id};
  return IdiomBook(
    source: j['source'] as String,
    themes: themes,
    idioms: (j['idioms'] as List).cast<Map<String, dynamic>>().map(Idiom.fromJson)
        .where((i) => known.contains(i.theme)).toList(),
  );
}

final idiomsProvider = FutureProvider<IdiomBook>((ref) async =>
    decodeIdioms(await rootBundle.loadString('assets/idioms/idioms.json')));
