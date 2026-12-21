import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tutor_content.dart';
import '../grammar_path/grammar_path_data.dart';
import '../lessons/lesson_data.dart';
import '../lessons/reading_position.dart';
import '../lessons/study_content.dart';
import '../providers.dart';
import '../services/practice_service.dart';
import 'learner_path.dart';
import 'learning_summary.dart';

final learningSourceIndexProvider = FutureProvider<LearningSourceIndex>((ref) async {
  final bundle = ref.watch(lessonBundleProvider.future);
  final study = ref.watch(studyContentProvider.future);
  return LearningSourceIndex(await study, await bundle);
});

/// Recompute on local record changes, tab activation, app resume or manual refresh.
/// No network, model, or key provider is used to build this dashboard.
final learningSummaryProvider = FutureProvider<LearningSummary>((ref) async {
  ref.watch(practiceSessionRowsProvider);
  ref.watch(practiceQuestionRowsProvider);
  ref.watch(savedNotesProvider);
  ref.watch(readingSnapshotProvider);
  ref.watch(tutorTurnsProvider);
  ref.watch(grammarProgressProvider);
  final progress = ref.watch(grammarProgressProvider.notifier);
  final chapters = ref.watch(grammarPathProvider.future);
  final path = ref.watch(learnerPathProvider.future);
  final bundle = ref.watch(lessonBundleProvider.future);
  final study = ref.watch(studyContentProvider.future);
  final practice = ref.watch(practiceServiceProvider.future);
  final sessionRows = ref.watch(practiceSessionRowsProvider.future);
  final questionRows = ref.watch(practiceQuestionRowsProvider.future);
  final notes = ref.watch(savedNotesProvider.future);
  final reading = ref.watch(readingSnapshotProvider.future);
  final turns = ref.watch(tutorTurnsProvider.future);
  final db = ref.watch(dbProvider);
  // Attach error handlers to optional stores before awaiting other futures.
  final warnings = <String>[];
  final readingSafe = reading.catchError((Object _) { warnings.add('Reading history could not be loaded.'); return const ReadingSnapshot({}); });
  final turnsSafe = turns.catchError((Object _) { warnings.add('Tutor history could not be loaded.'); return <TutorTurn>[]; });
  await progress.ready;
  if (progress.persistenceWarning != null) warnings.add(progress.persistenceWarning!);
  await sessionRows;
  await questionRows;
  final sessions = await db.getAllPracticeSessions();
  final loadedChapters = await chapters;
  final loadedBundle = await bundle;
  final loadedStudy = await study;
  final loadedReading = await readingSafe;
  final loadedTurns = await turnsSafe;
  final due = await (await practice).dueCount();
  final savedNotes = (await notes).length;
  return LearningSummary.build(chapters:loadedChapters,learned:progress.completedIds,bundle:loadedBundle,
    study:loadedStudy,reading:loadedReading,sessions:sessions,turns:loadedTurns,due:due,savedNotes:savedNotes,
    now:DateTime.now(),warnings:warnings,path:await path);
});
