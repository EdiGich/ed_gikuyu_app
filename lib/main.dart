import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/secure_storage.dart';
import 'services/learning_backup.dart';
import 'data/app_database.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';
import 'screens/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const defineKey = String.fromEnvironment('GEMINI_API_KEY');
  if (SecureStorage.usableKey(defineKey) != null) {
    try {
    final storage = SecureStorage();
    final migrated = await storage.getMigrated();
    if (!migrated) {
      if (!await storage.hasUserConfiguredKey()) await storage.setGeminiApiKey(defineKey);
      await storage.setMigrated();
    }
    } catch (_) { /* offline learning must remain available */ }
  }

  try {
    final backup=await LearningBackup.open();
    if(await backup.pending.exists()) {
      final db=AppDatabase();
      try { await backup.applyPending(db); } finally { await db.close(); }
    }
  } catch (_) {
    runApp(const MaterialApp(home: Scaffold(body: SafeArea(child: Padding(
      padding: EdgeInsets.all(24), child: Center(child: Text('Local restore or storage could not be opened. Your pending restore is retained if one exists. Free device storage if needed, then fully close and reopen the app to retry.')))))));
    return;
  }
  final appearance = await AppearanceStore.load();
  runApp(ProviderScope(overrides:[appearanceProvider.overrideWith((_) => appearance)], child: const GikuyuApp()));
}

class GikuyuApp extends ConsumerWidget {
  const GikuyuApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Gĩkũyũ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ref.watch(appearanceProvider),
        home: const AppShell(),
      );
}
