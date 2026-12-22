import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/secure_storage.dart';
import 'services/learning_backup.dart';
import 'data/app_database.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';
import 'onboarding/welcome.dart';
import 'screens/app_shell.dart';
import 'widgets/splash.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(StartupGate(startup: _startup()));
}

/// Startup work, run while the splash shows. Returns the app to show next.
Future<Widget> _startup() async {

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
    return const MaterialApp(home: Scaffold(body: SafeArea(child: Padding(
      padding: EdgeInsets.all(24), child: Center(child: Text('Local restore or storage could not be opened. Your pending restore is retained if one exists. Free device storage if needed, then fully close and reopen the app to retry.'))))));
  }
  final appearance = await AppearanceStore.load();
  final welcomeSeen = await WelcomeStore.load();
  return ProviderScope(overrides:[
    appearanceProvider.overrideWith((_) => appearance),
    welcomeSeenProvider.overrideWith((_) => welcomeSeen),
  ], child: const GikuyuApp());
}

class GikuyuApp extends ConsumerWidget {
  const GikuyuApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        title: 'Learn Gĩkũyũ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ref.watch(appearanceProvider),
        home: ref.watch(welcomeSeenProvider) ? const AppShell() : WelcomeScreen(onDone: () {
          ref.read(welcomeSeenProvider.notifier).state = true;
          WelcomeStore.save();
        }),
      );
}
