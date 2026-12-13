import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class VocabularyReview {
  const VocabularyReview(this.repetitions,this.due);
  final int repetitions;
  final DateTime due;
  VocabularyReview grade(bool remembered, DateTime now) {
    final reps=remembered?repetitions+1:0;
    final days= remembered ? [1,3,7,14,30][(reps-1).clamp(0,4).toInt()] : 1;
    return VocabularyReview(reps,now.add(Duration(days:days)));
  }
  bool isDue(DateTime now)=>!due.isAfter(now);
}
class PersonalLibrary {
  const PersonalLibrary(this.words,this.bookmarks);
  final Map<String,VocabularyReview> words;
  final Set<String> bookmarks;
  int dueCount(DateTime now)=>words.values.where((r)=>r.isDue(now)).length;
  factory PersonalLibrary.fromJson(Map<String,dynamic> j) {
    if(j['version']!=1) throw const FormatException('Unsupported library file');
    return PersonalLibrary((j['words'] as Map<String,dynamic>).map((id,v)=>MapEntry(id,VocabularyReview(v['repetitions'] as int,DateTime.parse(v['due'] as String)))),(j['bookmarks'] as List).cast<String>().toSet());
  }
  Map<String,dynamic> toJson()=>{'version':1,'words':words.map((id,r)=>MapEntry(id,{'repetitions':r.repetitions,'due':r.due.toIso8601String()})),'bookmarks':bookmarks.toList()..sort()};
}
class LibraryStore {
  LibraryStore({Future<File> Function()? file, DateTime Function()? clock}):_file=file??_defaultFile,_clock=clock??DateTime.now;
  final Future<File> Function() _file;
  final DateTime Function() _clock;
  Future<void> _pending=Future.value();
  static Future<File> _defaultFile() async=>File(p.join((await getApplicationDocumentsDirectory()).path,'personal_library_v1.json'));
  Future<PersonalLibrary> _read(File f) async=>await f.exists()?PersonalLibrary.fromJson(jsonDecode(await f.readAsString()) as Map<String,dynamic>):const PersonalLibrary({},{});
  Future<PersonalLibrary> snapshot() async {await _pending;return _read(await _file());}
  Future<void> _update(PersonalLibrary Function(PersonalLibrary) change) {
    final task=_pending.then((_) async {
      final f=await _file(); final next=change(await _read(f));
      await f.parent.create(recursive:true);
      final tmp=File('${f.path}.tmp');await tmp.writeAsString(jsonEncode(next.toJson()),flush:true);await tmp.rename(f.path);
    });
    _pending=task.catchError((Object _){});return task;
  }
  Future<void> toggleWord(String id)=>_update((s){final words={...s.words};if(words.containsKey(id)){words.remove(id);}else{words[id]=VocabularyReview(0,_clock());}return PersonalLibrary(words,s.bookmarks);});
  Future<void> toggleBookmark(String id)=>_update((s){final bookmarks={...s.bookmarks};if(!bookmarks.add(id))bookmarks.remove(id);return PersonalLibrary(s.words,bookmarks);});
  Future<void> grade(String id,bool remembered)=>_update((s){final old=s.words[id];if(old==null||!old.isDue(_clock()))return s;return PersonalLibrary({...s.words,id:old.grade(remembered,_clock())},s.bookmarks);});
}
final libraryStoreProvider=Provider((_)=>LibraryStore());
final personalLibraryProvider=FutureProvider<PersonalLibrary>((ref)=>ref.watch(libraryStoreProvider).snapshot());
