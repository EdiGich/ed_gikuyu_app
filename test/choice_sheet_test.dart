import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:gikuyu_app/theme/app_theme.dart';
import 'package:gikuyu_app/widgets/ui_kit.dart';

void main() {
  for (final (width, scale, dark) in [(390.0, 1.0, false), (320.0, 2.0, true)]) {
    testWidgets('choice sheet has a drag handle, a suggested tag and returns the choice ($width, $scale, dark: $dark)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.reset);
      int? picked;
      await tester.pumpWidget(MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
        home: Builder(builder: (context) => Scaffold(body: Center(child: TextButton(
          onPressed: () async => picked = await showChoiceSheet<int>(context,
            title: 'Proverb challenge', description: 'Connect a Gĩkũyũ saying to its meaning.',
            prompt: 'Choose a session length', icon: LucideIcons.quote,
            options: const [
              ChoiceOption(value: 3, title: 'Quick', subtitle: 'Up to 3 rounds', icon: LucideIcons.zap),
              ChoiceOption(value: 5, title: 'Standard', subtitle: 'Up to 5 rounds', icon: LucideIcons.target, suggested: true),
              ChoiceOption(value: 10, title: 'Extended', subtitle: 'Up to 10 rounds', icon: LucideIcons.flame, enabled: false),
            ]),
          child: const Text('Open'),
        )))),
      ));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.widget<BottomSheet>(find.byType(BottomSheet)).showDragHandle, isTrue);
      expect(find.text('CHOOSE A SESSION LENGTH'), findsOneWidget);
      // With large text the sheet scrolls.
      await tester.scrollUntilVisible(find.text('Extended'), 120, scrollable: find.byType(Scrollable).last);
      expect(find.text('Suggested'), findsOneWidget);

      await tester.tap(find.text('Extended'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(picked, isNull, reason: 'a disabled option does nothing');
      expect(find.byType(BottomSheet), findsOneWidget);

      await tester.tap(find.text('Standard'));
      await tester.pumpAndSettle();
      expect(picked, 5);
      expect(find.byType(BottomSheet), findsNothing);
    });
  }
}
