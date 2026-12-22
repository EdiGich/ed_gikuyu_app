import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:gikuyu_app/screens/app_shell.dart';
import 'package:gikuyu_app/widgets/cultural_icons.dart';
import 'package:gikuyu_app/widgets/nav_blob.dart';

const _items = [
  (Icon(LucideIcons.house), 'Home'),
  (Icon(LucideIcons.bookOpen), 'Lessons'),
  (Icon(LucideIcons.gamepad2), 'Play'),
  (Icon(LucideIcons.chartNoAxesColumn), 'Progress'),
  (MugumoIcon(), 'AI Tutor'),
];

void main() {
  testWidgets('floating nav bar fits at 320 px with large text and switches tabs', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    var selected = 0;
    await tester.pumpWidget(StatefulBuilder(builder: (context, setState) => MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: child!),
      home: Scaffold(bottomNavigationBar: FloatingNavBar(
        selectedIndex: selected, items: _items, onSelected: (i) => setState(() => selected = i))),
    )));
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel('Home')).flagsCollection.isSelected, Tristate.isTrue);

    await tester.tap(find.byIcon(LucideIcons.gamepad2));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(tester.getSemantics(find.bySemanticsLabel('Play')).flagsCollection.isSelected, Tristate.isTrue);
    handle.dispose();
  });

  test('next tab over divides; further tabs flow, taking longer the further they go', () {
    final next = NavMotion.between(0, 1);
    expect(next.split, isTrue);
    expect(next.duration, NavMotion.splitDuration);
    final far = NavMotion.between(0, 4);
    expect(far.split, isFalse);
    expect(far.duration, const Duration(milliseconds: 460));
    expect(NavMotion.between(0, 2).duration < far.duration, isTrue);
    expect(NavMotion.between(0, 40).duration, const Duration(milliseconds: 520), reason: 'capped');

    // Dividing: two blobs joined by a neck part-way, one circle on landing.
    final mid = next.blobsAt(.5);
    expect(mid, hasLength(2));
    expect(metaballBridge(Offset(66.8 * (mid[0].x + .5), 33), 25 * mid[0].ry, Offset(66.8 * (mid[1].x + .5), 33), 25 * mid[1].ry), isNotNull,
      reason: 'still joined by a neck half-way');
    final late = next.blobsAt(.85);
    expect(metaballBridge(Offset(66.8 * (late[0].x + .5), 33), 25 * late[0].ry, Offset(66.8 * (late[1].x + .5), 33), 25 * late[1].ry), isNull,
      reason: 'the neck has snapped near the end');
    expect(next.blobsAt(1).single.x, 1);

    // Flowing: one stretched blob that passes over the tabs in between.
    final flowing = far.blobsAt(.5).single;
    expect(flowing.x, closeTo(2, .1));
    expect(flowing.rx, greaterThan(flowing.ry));
    expect(navCoverage(far.blobsAt(.5), 2), greaterThan(.6), reason: 'the icon under it turns green');
    expect(far.blobsAt(1).single.x, 4);
  });

  /// Where the circle is drawn: its blobs, from the bar's painter.
  List<NavBlob> blobs(WidgetTester tester) => (tester.widget<CustomPaint>(find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is NavBlobPainter)).painter! as NavBlobPainter).blobs;

  Future<void> pumpBar(WidgetTester tester, ValueNotifier<int> selected, {bool calm = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: calm), child: child!),
      home: ValueListenableBuilder<int>(valueListenable: selected, builder: (context, i, _) => Scaffold(
        bottomNavigationBar: FloatingNavBar(selectedIndex: i, items: _items, onSelected: (n) => selected.value = n))),
    ));
  }

  testWidgets('the screen switches on tap while the circle is still flowing', (tester) async {
    final selected = ValueNotifier(0);
    await pumpBar(tester, selected);
    await tester.tap(find.byType(MugumoIcon));
    await tester.pump();
    expect(selected.value, 4, reason: 'switched straight away');
    await tester.pump(const Duration(milliseconds: 200));
    final x = blobs(tester).last.x;
    expect(x, inExclusiveRange(0, 4), reason: 'the circle is still on its way');
    await tester.pump(const Duration(milliseconds: 300));
    expect(blobs(tester).single.x, 4, reason: 'landed within about half a second');
  });

  testWidgets('a second tap mid-move changes course and ends on the last tab', (tester) async {
    final selected = ValueNotifier(0);
    await pumpBar(tester, selected);
    await tester.tap(find.byType(MugumoIcon));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.tap(find.byIcon(LucideIcons.bookOpen));
    await tester.pumpAndSettle();
    expect(selected.value, 1);
    expect(blobs(tester).single.x, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduce motion the circle is simply there', (tester) async {
    final selected = ValueNotifier(0);
    await pumpBar(tester, selected, calm: true);
    await tester.tap(find.byType(MugumoIcon));
    await tester.pump();
    expect(selected.value, 4);
    expect(blobs(tester).single.x, 4, reason: 'no travel');
  });
}

