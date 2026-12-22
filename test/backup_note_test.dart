import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gikuyu_app/screens/backup_screen.dart';
import 'package:gikuyu_app/screens/settings_screen.dart';
import 'package:gikuyu_app/services/backup_file.dart';
import 'package:gikuyu_app/theme/app_theme.dart';

final _now = DateTime(2026, 12, 22, 10);

Future<void> _pump(WidgetTester tester, Widget home, List<Override> overrides) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(overrides: overrides, child: MaterialApp(theme: AppTheme.light(), home: home)));
  await tester.pumpAndSettle();
}

void main() {
  group('backup reminder wording', () {
    test('asks for a first backup', () {
      expect(backupReminder(null, _now), contains('No backup saved yet'));
    });
    test('stays quiet within a week', () {
      expect(backupReminder(_now.subtract(const Duration(days: 6, hours: 23)), _now), isNull);
    });
    test('mentions the age once a week has passed', () {
      expect(backupReminder(_now.subtract(const Duration(days: 9)), _now), 'Last backup 9 days ago. Worth saving a fresh copy.');
    });
  });

  testWidgets('Settings shows the quiet note when a backup is due, and it opens the backup page', (tester) async {
    await _pump(tester, const SettingsScreen(), [lastBackupProvider.overrideWith((_) async => _now.subtract(const Duration(days: 30)))]);
    final note = find.byKey(const Key('settings_backup_note'));
    expect(note, findsOneWidget);
    expect(find.textContaining('Worth saving a fresh copy'), findsOneWidget);
    // Small, not shouting: muted and under the normal body size.
    final text = tester.widget<Text>(find.descendant(of: note, matching: find.byType(Text)));
    expect(text.style!.fontSize, lessThan(14));
    await tester.tap(note);
    await tester.pumpAndSettle();
    expect(find.byType(BackupScreen), findsOneWidget);
  });

  testWidgets('Settings shows no note after a recent backup', (tester) async {
    await _pump(tester, const SettingsScreen(), [lastBackupProvider.overrideWith((_) async => DateTime.now().subtract(const Duration(days: 1)))]);
    expect(find.byKey(const Key('settings_backup_note')), findsNothing);
  });

  testWidgets('Choosing a file fills the restore and asks before replacing', (tester) async {
    const channel = MethodChannel('learn_gikuyu/backup_file');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async => call.method == 'pick' ? '{"not":"a backup"}' : null);
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await _pump(tester, const BackupScreen(), const []);
    await tester.scrollUntilVisible(find.text('Choose backup file'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Choose backup file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose backup file'));
    await tester.pumpAndSettle();
    expect(find.text('Replace local learning records?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('{"not":"a backup"}'), findsOneWidget);
  });

  testWidgets('Without a file chooser the page says to paste instead', (tester) async {
    const channel = MethodChannel('learn_gikuyu/backup_file');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (_) async => throw PlatformException(code: 'unavailable'));
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    await _pump(tester, const BackupScreen(), const []);
    await tester.scrollUntilVisible(find.text('Choose backup file'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Choose backup file'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose backup file'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Paste the backup instead'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Paste the backup instead'), findsOneWidget);
  });
}
