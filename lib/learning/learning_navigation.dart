import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tutor_content.dart';
import '../models/practice.dart';
import 'learning_summary.dart';

final activeLearningTabProvider = StateProvider<int>((_) => 0);

/// A draft is deliberately not a send instruction. Only the tutor send button calls Gemini.
class TutorDraft {
  const TutorDraft(this.question, {this.mode = TutorMode.teaching});
  final String question;
  final TutorMode mode;
}
final tutorDraftProvider = StateProvider<TutorDraft?>((_) => null);

void askTutor(BuildContext context, WidgetRef ref, String question, {TutorMode mode = TutorMode.teaching}) {
  ref.read(tutorDraftProvider.notifier).state = TutorDraft(boundedText(question, 1200), mode: mode);
  ref.read(activeLearningTabProvider.notifier).state = 4;
  Navigator.of(context).popUntil((route) => route.isFirst);
}

String grammarReference(String lessonId, int slideIndex) => 'Grammar reference: $lessonId:${slideIndex + 1}';

String mistakeTutorQuestion(PracticeQuestion q, LearningSource source) {
  final answer = q.correctIndex >= 0 && q.correctIndex < q.options.length ? q.options[q.correctIndex] : '';
  final selected = q.userAnswer;
  final chosen = selected != null && selected >= 0 && selected < q.options.length ? q.options[selected] : '';
  return '${grammarReference(source.lessonId, source.slideIndex)}. Explain the grammar behind this practice question: ${boundedText(q.prompt,350)}. My answer: ${boundedText(chosen,150)}. Expected answer: ${boundedText(answer,150)}. Help me understand the difference.';
}
