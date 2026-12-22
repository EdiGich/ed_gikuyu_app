import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/lessons/lesson_data.dart';
import 'package:gikuyu_app/lessons/study_content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The home page's learning summary waits on these providers. If either throws,
  // the home page shows "Could not load learning progress."
  test('lesson bundle and study content load from the real assets', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final bundle = await container.read(lessonBundleProvider.future);
    expect(bundle.lessons, isNotEmpty);
    final study = await container.read(studyContentProvider.future);
    expect(study.slides, isNotEmpty);
  });
}
