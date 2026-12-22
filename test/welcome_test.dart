import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/main.dart';
import 'package:gikuyu_app/onboarding/welcome.dart';
import 'package:gikuyu_app/screens/app_shell.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

Future<void> _pump(WidgetTester tester, VoidCallback onDone, {double width = 390, double scale = 1, bool dark = false}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 760);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: dark ? AppTheme.dark() : AppTheme.light(),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    home: WelcomeScreen(onDone: onDone)));
  await tester.pumpAndSettle();
}

void main() {
  test('the tour covers the main parts, proverbs and idioms included', () {
    final eyebrows = welcomePages.map((p) => p.eyebrow).join(' ');
    for (final part in ['Lessons', 'Play', 'Proverbs', 'Idioms', 'Progress', 'tutor']) {
      expect(eyebrows, contains(part));
    }
  });

  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
    testWidgets('Next walks every card, then Start learning finishes ($width, $scale)', (tester) async {
      var done = 0;
      await _pump(tester, () => done++, width: width, scale: scale, dark: dark);
      for (var i = 0; i < welcomePages.length - 1; i++) {
        expect(find.text(welcomePages[i].title), findsOneWidget);
        expect('${welcomePages[i].title} ${welcomePages[i].body}', isNot(contains('Wanjik')));
        expect(find.byKey(const Key('welcome_skip')), findsOneWidget);
        await tester.tap(find.byKey(const Key('welcome_next')));
        await tester.pumpAndSettle();
      }
      expect(find.text(welcomePages.last.title), findsOneWidget);
      expect(find.byKey(const Key('welcome_skip')), findsNothing);
      expect(find.bySemanticsLabel('Start learning'), findsOneWidget);
      expect(done, 0);
      await tester.tap(find.byKey(const Key('welcome_next')));
      expect(done, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Skip finishes at once, and swiping moves between cards', (tester) async {
    var done = 0;
    await _pump(tester, () => done++);
    await tester.fling(find.byKey(const Key('welcome_pages')), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(welcomePages[1].title), findsOneWidget);
    await tester.tap(find.byKey(const Key('welcome_skip')));
    expect(done, 1);
  });

  testWidgets('the app shows the tour only until it is finished', (tester) async {
    await tester.pumpWidget(ProviderScope(overrides: [welcomeSeenProvider.overrideWith((_) => false)], child: const GikuyuApp()));
    await tester.pump();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    final container = ProviderScope.containerOf(tester.element(find.byType(WelcomeScreen)));
    // Mark it seen directly; the file write is the store's job and is not run here.
    container.read(welcomeSeenProvider.notifier).state = true;
    await tester.pump();
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
  });
}
