import 'knowledge_index.dart';
import 'personal_library.dart';

/// A deterministic session snapshot. Unknown IDs remain in storage but cannot
/// produce unsupported questions. Review order is oldest due first.
List<KnowledgeEntry> dueVocabulary(KnowledgeIndex index, PersonalLibrary library, DateTime now, {int? limit}) {
  final due=library.words.entries.where((e)=>e.value.isDue(now)&&index.byId(e.key)!=null).toList()
    ..sort((a,b){final c=a.value.due.compareTo(b.value.due);return c==0?a.key.compareTo(b.key):c;});
  return (limit==null?due:due.take(limit)).map((e)=>index.byId(e.key)!).toList(growable:false);
}
