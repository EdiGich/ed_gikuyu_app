import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/games/game_content.dart';
import 'package:gikuyu_app/screens/games_screen.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

Future<void> _pump(WidgetTester tester, GameMode mode, List<GameRound> rounds, {double width = 390, double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = Size(width, 760);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(child: MaterialApp(
    theme: dark ? AppTheme.dark() : AppTheme.light(),
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, 760), textScaler: TextScaler.linear(scale)),
      child: gamePlayForTest(mode, rounds),
    ),
  )));
  await tester.pump();
}

void main() {
  const proverb = GameRound(
    'What does this proverb mean?\nMũthĩni ndakinyagĩrwo nĩ mũkũthi',
    'A poor person catches up with the hasty one.',
    ['A poor person catches up with the hasty one.', 'Respect is given to those who show respect.',
     'Trying is succeeding.', 'Household disputes are no reason to cut kin.'],
  );

  testWidgets('proverb challenge shows the saying to identify', (tester) async {
    await _pump(tester, GameMode.proverbs, const [proverb]);
    expect(find.byKey(const ValueKey('game_proverb')), findsOneWidget);
    expect(find.text('Mũthĩni ndakinyagĩrwo nĩ mũkũthi'), findsOneWidget);
    expect(find.text('WHAT DOES THIS PROVERB MEAN?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('proverb challenge fits at 320 px with 2x text in dark mode', (tester) async {
    await _pump(tester, GameMode.proverbs, const [proverb], width: 320, scale: 2, dark: true);
    expect(find.text('Mũthĩni ndakinyagĩrwo nĩ mũkũthi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('other games show their round question again', (tester) async {
    await _pump(tester, GameMode.scramble, const [
      GameRound('Build the word for \u201cwater\u201d.', 'mai', ['a', 'm', 'i']),
    ]);
    expect(find.byKey(const ValueKey('game_prompt')), findsOneWidget);
    expect(find.text('Build the word for \u201cwater\u201d.'), findsOneWidget);
  });
}
