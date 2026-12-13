import 'lesson_data.dart';

/// Display-only cleanup. Never rewrite evidence or canonical slide IDs.
final _author = RegExp(r'^(?:\d+\s+)?(?:Anaí Navarro|Jessica Li|Jonas Wittke|Lisa Jeon|Samantha Mauney|Robert Englebretson)(?:\s*&\s*(?:Jessica Li|Jonas Wittke|Lisa Jeon|Robert Englebretson|Samantha Mauney|Anaí Navarro))?$', caseSensitive: false);
final _authorTail = RegExp(r'\s{5,}(?:Anaí Navarro|Jessica Li|Jonas Wittke|Lisa Jeon|Samantha Mauney|Robert Englebretson)(?:\s*&\s*(?:Jessica Li|Jonas Wittke|Lisa Jeon|Robert Englebretson|Samantha Mauney|Anaí Navarro))?\s*$', caseSensitive: false);
String learnerText(String raw, {String title = ''}) {
  // Chapter cover pages consist only of the chapter number, title and byline.
  final rawLines = raw.trim().split('\n').where((l) => l.trim().isNotEmpty).toList();
  if (rawLines.length <= 2 && rawLines.isNotEmpty && RegExp(r'^Chapter \d+$', caseSensitive: false).hasMatch(rawLines.first.trim())) return '';
  final lines = <String>[];
  for (final original in raw.split('\n')) {
    var line = original.replaceAll(_authorTail, '').trim();
    if (_author.hasMatch(line) || (rawLines.length == 1 && RegExp(r'^(?:[ivxlcdm]{1,6}|\d{1,3})$', caseSensitive: false).hasMatch(line)) ||
        RegExp(r'^\s*(?:Table of Contents|Contents|List of (?:Tables|Figures))\s*$', caseSensitive: false).hasMatch(line) ||
        RegExp(r'\.{5,}\s*\d+\s*$').hasMatch(line) ||
        RegExp(r'^(?:Table|Figure)\s+\d+\s*:', caseSensitive: false).hasMatch(line) ||
        RegExp(r'^(?:Chapter\s+\d+|Appendix\s+[A-G]|Appendices: Glossed Sample Texts)$', caseSensitive: false).hasMatch(line) ||
        RegExp(r'^(?:Some examples are given below|Following are some examples(?: of dependent pronouns)?|Some examples of possessives are as follows):$', caseSensitive: false).hasMatch(line)) continue;
    final heading = line.replaceFirst(RegExp(r'^\d+(?:\.\d+)+\s+'), '').trim();
    if (title.isNotEmpty && heading.toLowerCase() == title.toLowerCase()) continue;
    if (line.startsWith('MP3 audio available at http')) continue;
    lines.add(line);
  }
  return lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

bool isPublicationMatter(String id) => const {'reference-front','reference-preface','reference-bibliography'}.contains(id);

List<int> learnerSlideIndexes(Lesson lesson) => [
  for (var i = 0; i < lesson.slides.length; i++)
    if (learnerText(lesson.slides[i].body, title: lesson.title).isNotEmpty) i,
];

/// Old reading positions are canonical 1-based slide numbers. Hidden slides
/// resolve to the next available slide, or the last visible slide.
int learnerPageFor(List<int> indexes, int? canonicalIndex) {
  if (canonicalIndex == null || indexes.isEmpty) return 0;
  final next = indexes.indexWhere((i) => i >= canonicalIndex);
  return next < 0 ? indexes.length : next + 1;
}

/// Local explanations include repeated answers and raw evidence. Keep stored
/// data intact for source attribution and show only distinct teaching feedback.
String learnerFeedback(String explanation) {
  if (explanation.startsWith('Source answer:')) {
    // Concept questions sometimes contain an actual explanatory paragraph.
    // Translation evidence usually contains an example number, quotation or gloss.
    final parts = explanation.split('\n\n');
    if (parts.length >= 3) {
      final detail = parts[1].trim();
      if (detail.length <= 450 && !RegExp(r'(^\(\d+\)|[‘’]|\n|\b(?:NC|SC|FOC|FV)\d*[-. ])').hasMatch(detail) && detail.endsWith('.')) return learnerText(detail);
    }
    return '';
  }
  return explanation.split(RegExp(r'\n\nSource excerpt:|\nGrammar [A-Za-z0-9_.-]+:\d+|\nGrammar §')).first.trim();
}

/// The book's numbered table is not the learner's interface. Keep the stored
/// question identity and evidence unchanged; only remove a leading reference.
String learnerQuestionPrompt(String prompt) {
  final clean=prompt.replaceFirst(RegExp(r'^In Table \d+,\s*',caseSensitive:false),'');
  return clean==prompt?prompt:clean.replaceFirstMapped(RegExp(r'^[a-z]'),(m)=>m[0]!.toUpperCase());
}
