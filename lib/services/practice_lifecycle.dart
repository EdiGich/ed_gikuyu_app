import '../models/practice.dart';

/// Pure state transitions. The database commits each transition before UI changes.
class PracticeLifecycle {
  static PracticeSession answer(PracticeSession session, int choice, DateTime now) {
    if (session.isCompleted || session.questions.isEmpty) throw StateError('Session has ended');
    final question = session.currentQuestion;
    if (question.isAnswered) throw StateError('Question already answered');
    if (choice < 0 || choice >= question.options.length) throw RangeError.index(choice, question.options);
    final questions = [...session.questions];
    questions[session.currentIndex] = question.copyWith(isAnswered: true, userAnswer: choice, answeredAt: now);
    return session.copyWith(questions: questions);
  }
  static PracticeSession advance(PracticeSession session, DateTime now) {
    if (session.isCompleted || session.questions.isEmpty || !session.currentQuestion.isAnswered) {
      throw StateError('Answer the current question first');
    }
    if (session.currentIndex == session.questions.length - 1) {
      return session.copyWith(isCompleted: true, completedAt: now, score: session.correctCount);
    }
    return session.copyWith(currentIndex: session.currentIndex + 1);
  }
}
