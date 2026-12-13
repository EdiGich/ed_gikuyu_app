import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show rootBundle;
import '../data/app_database.dart';
import '../models/curriculum.dart' as curriculum_model;

class CurriculumLoader {
  static const _assetPath = 'assets/curriculum/v1/curriculum.json';

  static Future<curriculum_model.CurriculumModel> loadFromAssets() async {
    final jsonStr = await rootBundle.loadString(_assetPath);
    return curriculum_model.CurriculumModel.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  static Future<void> seedDatabase(AppDatabase db, curriculum_model.CurriculumModel curriculum) async {
    await db.transaction(() async {
      // 1. Insert modules (as Units)
      for (final module in curriculum.modules) {
        final unitId = int.parse(module.id); // module.id is like "1", "2", etc.
        await db.into(db.units).insert(UnitsCompanion(
              id: Value(unitId),
              titleKikuyu: Value(module.titleKikuyu),
              titleSwahili: Value(module.titleSw),
              description: Value(module.titleEn),
              totalLessons: Value(module.lessons.length),
              isDownloaded: Value(module.order == 1), // first module unlocked
            ));

        // 2. Insert lessons
        for (final lesson in module.lessons) {
          await db.into(db.lessons).insert(LessonsCompanion(
                id: Value(lesson.id),
                unitId: Value(unitId),
                position: Value(lesson.order),
                title: Value(lesson.titleEn),
              ));

          // 3. Insert cards as Flashcards
          for (final card in lesson.cards) {
            // Map card front/back to Flashcards columns
            final frontJson = jsonEncode(card.front.toJson());
            final backJson = jsonEncode(card.back.toJson());
            await db.into(db.flashcards).insert(FlashcardsCompanion(
                  lessonId: Value(lesson.id),
                  cardType: Value(card.type.name),
                  status: Value('pending'),
                  frontJson: Value(frontJson),
                  backJson: Value(backJson),
                ));
          }
        }
      }
    });
  }

  static Future<void> ensureSeeded(AppDatabase db) async {
    // Check if curriculum is seeded by checking if units exist
    final units = await db.select(db.units).get();
    if (units.isEmpty) {
      final curriculum = await loadFromAssets();
      await seedDatabase(db, curriculum);
    }
  }
}