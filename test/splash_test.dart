import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/splash.dart';

Duration _ms(num v) => Duration(microseconds: (v * 1000).round());

SplashRingPainter _painter(WidgetTester tester) =>
  tester.widget<CustomPaint>(find.byKey(const ValueKey('splash_ring'))).painter! as SplashRingPainter;

void main() {
  final turn = kSplashTurn.inMilliseconds, drift = kSplashDrift.inMilliseconds;

  test('ring revolves once, slows into a drift, then repeats', () {
    expect(splashRingAngle(Duration.zero), 0);
    expect(splashRingAngle(kSplashTurn), closeTo(2 * pi, 1e-9));
    expect(splashRingAngle(kSplashTurn + kSplashDrift), closeTo(2 * pi + kSplashDriftAngle, 1e-9));
    expect(splashRingAngle((kSplashTurn + kSplashDrift) * 2), closeTo(2 * (2 * pi + kSplashDriftAngle), 1e-9));
    // Always forward, never a jump.
    var last = -1.0;
    for (var t = 0; t <= (turn + drift) * 3; t += 10) {
      final a = splashRingAngle(_ms(t));
      expect(a, greaterThanOrEqualTo(last));
      expect(a - max(last, 0), lessThan(.2));
      last = a;
    }
    // The drift is much slower than the middle of the turn.
    final turnSpeed = splashRingAngle(_ms(turn / 2 + 20)) - splashRingAngle(_ms(turn / 2));
    final driftSpeed = splashRingAngle(_ms(turn + drift / 2 + 20)) - splashRingAngle(_ms(turn + drift / 2));
    expect(driftSpeed, lessThan(turnSpeed / 5));
  });

  testWidgets('splash fades off the app as soon as startup is done', (tester) async {
    final startup = Completer<Widget>();
    await tester.pumpWidget(StartupGate(startup: startup.future));
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_painter(tester).angle.value, greaterThan(0));
    startup.complete(const MaterialApp(home: Text('home', key: ValueKey('home'))));
    await tester.pump();
    // The ready app is already underneath while the splash fades on top.
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    await tester.pump(kSplashFadeOut ~/ 2);
    final fading = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(fading.opacity, 0);
    await tester.pump(kSplashFadeOut);
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
  });

  testWidgets('a failed startup shows a message instead of hanging', (tester) async {
    await tester.pumpWidget(StartupGate(startup: Future<Widget>.delayed(const Duration(milliseconds: 10), () => throw StateError('boom'))));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.pump(kSplashFadeOut * 2);
    expect(find.textContaining('could not start'), findsOneWidget);
  });

  testWidgets('reduce motion keeps the ring still', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: const MediaQuery(
      data: MediaQueryData(disableAnimations: true), child: SplashScreen())));
    await tester.pump(const Duration(seconds: 1));
    expect(_painter(tester).angle.value, 0);
    expect(find.bySemanticsLabel('Learn Gĩkũyũ is starting'), findsOneWidget);
  });
}
