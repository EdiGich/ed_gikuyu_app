import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/app_database.dart';
import 'domain/tutor_engine.dart';
import 'lessons/lesson_data.dart';
import 'services/tutor_history.dart';
import 'curriculum/lesson_service.dart';
import 'curriculum/lesson_generator.dart';
import 'curriculum/curriculum_repository.dart';
import 'services/secure_storage.dart';

final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final unitsProvider = StreamProvider<List<Unit>>((ref) => ref.watch(dbProvider).watchUnits());
final dueCardsProvider = StreamProvider<List<Flashcard>>((ref) => ref.watch(dbProvider).watchDue());

// Curriculum generation system
final curriculumRepoProvider = Provider((_) => CurriculumRepository());

final lessonApiKeyProvider = FutureProvider<String>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return await storage.getGeminiApiKeyOrDefault();
});

final lessonGeneratorProvider = FutureProvider<LessonGenerator?>((ref) async {
  final key = await ref.watch(lessonApiKeyProvider.future);
  if (key.isEmpty) return null;
  return LessonGenerator.withKey(key);
});

final lessonServiceProvider = Provider<LessonService>((ref) {
  return LessonService(
    ref.watch(dbProvider),
    ref.watch(curriculumRepoProvider),
    null,
    // Reads the personal Settings key every time a lesson is generated.
    generatorResolver: () async {
      final key = await ref.read(secureStorageProvider).getGeminiApiKeyOrDefault();
      return key.isEmpty ? null : LessonGenerator.withKey(key);
    },
  );
});

final curriculumSyncProvider = FutureProvider<void>((ref) async {
  await ref.read(lessonServiceProvider).syncCurriculum();
});

enum EngineMode { auto, cloud, offline }

final engineModeProvider = StateProvider<EngineMode>((_) => EngineMode.auto);

final onlineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool ok(List<ConnectivityResult> r) => r.any((e) => e != ConnectivityResult.none);
  yield ok(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(ok);
});

final modelManagerProvider = Provider((_) => GemmaModelManager());
final modelInstalledProvider = FutureProvider<bool>((ref) => ref.watch(modelManagerProvider).isInstalled());
/// null = idle, 0..1 = downloading
final modelProgressProvider = StateProvider<double?>((_) => null);

final secureStorageProvider = Provider((_) => SecureStorage());

/// Offline mode is reference retrieval, not unimplemented Gemma inference.
final usingLocalProvider = Provider<bool>((ref) {
  final mode = ref.watch(engineModeProvider);
  final online = ref.watch(onlineProvider).value ?? true;
  return mode == EngineMode.offline || (mode == EngineMode.auto && !online);
});

final grammarRetrieverProvider = FutureProvider<GrammarRetriever>((ref) async {
  return GrammarRetriever(await ref.watch(lessonBundleProvider.future));
});
final tutorHistoryProvider = Provider((_) => TutorHistory());

// Initialize default Gemini key on app startup
final _defaultKeyInitProvider = FutureProvider<void>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  await storage.initializeDefaultKeyIfNeeded();
});

// Ensure default key is initialized before creating tutor engine
final _initAndGetKeyProvider = FutureProvider<String>((ref) async {
  await ref.watch(_defaultKeyInitProvider.future);
  final storage = ref.watch(secureStorageProvider);
  return await storage.getGeminiApiKeyOrDefault();
});

final tutorEngineProvider = FutureProvider<KikuyuTutorEngine>((ref) async {
  final mode = ref.watch(engineModeProvider);
  final useLocal = ref.watch(usingLocalProvider);
  final retriever = await ref.watch(grammarRetrieverProvider.future);
  if (useLocal) return OfflineGrammarTutorEngine(retriever);
  final apiKey = await ref.watch(_initAndGetKeyProvider.future);
  if (apiKey.trim().isEmpty) {
    if (mode == EngineMode.auto) return OfflineGrammarTutorEngine(retriever,
      notice: 'No personal Gemini key configured. Add one in Settings to use AI.');
    throw const TutorFailure('Add your personal Gemini API key in Settings.');
  }
  return GeminiTutorEngine(apiKey: apiKey, retriever: retriever);
});

class DueItem {
  final String id;
  final String type; // 'flashcard'
  final Flashcard item;
  final DateTime? nextReview;

  const DueItem._({required this.id, required this.type, required this.item, this.nextReview});

  factory DueItem.flashcard(Flashcard f) => DueItem._(
        id: 'fc_${f.id}',
        type: 'flashcard',
        item: f,
        nextReview: f.nextReviewAt,
      );
}
/// Live local records shared by Home, Progress and practice history.
final practiceSessionRowsProvider = StreamProvider<List<PracticeSessionRow>>((ref) {
  final db = ref.watch(dbProvider);
  return db.select(db.practiceSessions).watch();
});
final practiceQuestionRowsProvider = StreamProvider<List<PracticeQuestionRow>>((ref) {
  final db = ref.watch(dbProvider);
  return db.select(db.practiceQuestions).watch();
});
final savedNotesProvider = StreamProvider<List<SavedTutorNote>>((ref) => ref.watch(dbProvider).watchNotes());
final tutorTurnsProvider = FutureProvider<List<TutorTurn>>((ref) => ref.watch(tutorHistoryProvider).load());
