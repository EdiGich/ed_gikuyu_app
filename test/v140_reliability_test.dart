import 'dart:convert';
import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/data/app_database.dart';
import 'package:gikuyu_app/knowledge/knowledge_index.dart';
import 'package:gikuyu_app/knowledge/personal_library.dart';
import 'package:gikuyu_app/knowledge/review_queue.dart';
import 'package:gikuyu_app/lessons/study_content.dart';
import 'package:gikuyu_app/proverbs/proverbs_data.dart';
import 'package:gikuyu_app/services/learning_backup.dart';
import 'package:gikuyu_app/services/secure_storage.dart';

void main() {
  test('Placeholder and empty keys cannot enable cloud mode', () {
    expect(SecureStorage.usableKey(' DEFAULT_API_KEY_PLACEHOLDER '),isNull);
    expect(SecureStorage.usableKey('  '),isNull);
    expect(SecureStorage.usableKey(null),isNull);
    expect(SecureStorage.usableKey(' personal-key '),'personal-key');
  });
  test('Queued favourite writes preserve newest state and corrupt file', () async {
    final dir=await Directory.systemTemp.createTemp('favourite_test');
    final file=File('${dir.path}/favourites.json');
    final favourites=ProverbFavorites(file:()async=>file);
    try {
      await favourites.ready;
      favourites.add(1);favourites.add(2);favourites.toggle(1);
      await favourites.flush();
      expect(jsonDecode(await file.readAsString()),[2]);
      final reopened=ProverbFavorites(file:()async=>file);
      await reopened.ready;reopened.add(3);await reopened.flush();reopened.dispose();
      expect(jsonDecode(await file.readAsString()),[2,3]);
      await file.writeAsString('invalid');
      final corrupt=ProverbFavorites(file:()async=>file);
      await corrupt.ready;corrupt.add(4);await corrupt.flush();
      expect(corrupt.persistenceWarning,isNotNull);
      expect(await file.readAsString(),'invalid');corrupt.dispose();
    } finally { favourites.dispose();await dir.delete(recursive:true); }
  });
  test('Full restore preserves all six stores, replaces records, and saves previous copy',()async{
    final dir=await Directory.systemTemp.createTemp('gikuyu_backup');
    final documents=Directory('${dir.path}/docs'), support=Directory('${dir.path}/support');
    await documents.create();await support.create();
    final backup=LearningBackup(documents,support);
    final db=AppDatabase.forTesting(NativeDatabase.memory());
    try {
      final fixtures=<String,Object>{
        'grammar_progress.json':['1.2'],
        'grammar_reading_v1.json':{'1.2':2,'_latest':'1.2','_days':['2026-12-12']},
        'proverb_favorites.json':[2],
        'games_v1.json':{'game1':{'day':'2026-12-12','xp':40,'perfect':false}},
        'personal_library_v1.json':{'version':1,'words':{'a':{'repetitions':1,'due':'2026-12-13T00:00:00'}},'bookmarks':['1.2:1']},
        'tutor_history_v1.json':{'version':1,'turns':[]},
      };
      for(final e in fixtures.entries){await File('${LearningBackup.stores[e.key]! ? support.path : documents.path}/${e.key}').writeAsString(jsonEncode(e.value));}
      await db.into(db.units).insert(UnitsCompanion.insert(titleKikuyu:'A',titleSwahili:'A',description:'A'));
      await db.into(db.lessons).insert(LessonsCompanion.insert(id:'lesson1',unitId:1,position:1,title:'One'));
      final text=await backup.capture(db);
      final root=LearningBackup.decode(text);
      expect((root['stores'] as Map).length,6);
      expect((root['database'] as Map)['lessons'],hasLength(1));
      final invalid=jsonDecode(text) as Map<String,dynamic>;
      (invalid['stores'] as Map)['../secret.json']={};
      await expectLater(backup.stage(jsonEncode(invalid)),throwsFormatException);
      expect(await backup.pending.exists(),isFalse);
      await db.delete(db.lessons).go();await db.delete(db.units).go();
      await File('${documents.path}/grammar_progress.json').writeAsString('["old"]');
      await backup.stage(text);expect(await backup.pending.exists(),isTrue);
      await backup.applyPending(db);
      expect(await backup.pending.exists(),isFalse);
      expect(await db.select(db.lessons).get(),hasLength(1));
      expect(jsonDecode(await File('${documents.path}/grammar_progress.json').readAsString()),['1.2']);
      expect((LearningBackup.decode(await backup.recovery.readAsString())['stores'] as Map)['grammar_progress.json'],['old']);
      for(final e in fixtures.entries){expect(jsonDecode(await File('${LearningBackup.stores[e.key]! ? support.path : documents.path}/${e.key}').readAsString()),e.value);}
      await backup.applyPending(db); // no-op on subsequent launches
    }finally{await db.close();await dir.delete(recursive:true);}
  });
  test('Guided review chooses known due entries oldest first and respects limit',(){
    final study=StudyContent.fromJson(jsonDecode(File('assets/lessons/study_content.json').readAsStringSync()) as Map<String,dynamic>);
    final index=KnowledgeIndex(study);
    final entries=index.entries.take(3).toList(), now=DateTime(2026,12,12);
    final library=PersonalLibrary({entries[0].id:VocabularyReview(0,now),entries[1].id:VocabularyReview(1,now.subtract(const Duration(days:2))),entries[2].id:VocabularyReview(1,now.add(const Duration(days:1))),'missing':VocabularyReview(0,now)},{});
    expect(dueVocabulary(index,library,now).map((e)=>e.id),[entries[1].id,entries[0].id]);
    expect(dueVocabulary(index,library,now,limit:1).single.id,entries[1].id);
  });
}
