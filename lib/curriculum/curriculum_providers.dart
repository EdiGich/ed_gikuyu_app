import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import 'curriculum_repository.dart';
import 'lesson_generator.dart';
import 'lesson_service.dart';

final curriculumRepoProvider = Provider((_) => CurriculumRepository());

/// Point this at your Settings / secure-storage key provider (user key, else the default key).
final lessonApiKeyProvider = FutureProvider<String>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  return await storage.getGeminiApiKeyOrDefault();
});

final lessonServiceProvider = Provider<LessonService>((ref) {
  // We need to handle the async key - LessonService will resolve it internally
  return LessonService(
    ref.watch(dbProvider),
    ref.watch(curriculumRepoProvider),
    null, // generator will be created lazily in ensureLesson
  );
});

// Provider that creates the generator with the current key
final lessonGeneratorProvider = FutureProvider<LessonGenerator?>((ref) async {
  final key = await ref.watch(lessonApiKeyProvider.future);
  if (key.isEmpty) return null;
  return LessonGenerator.withKey(key);
});