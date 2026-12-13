import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/secure_storage.dart';
import 'theme/app_theme.dart';
import 'screens/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const defineKey = String.fromEnvironment('GEMINI_API_KEY');
  if (defineKey.isNotEmpty) {
    final storage = SecureStorage();
    final migrated = await storage.getMigrated();
    if (!migrated) {
      await storage.setGeminiApiKey(defineKey);
      await storage.setMigrated();
    }
  }

  runApp(const ProviderScope(child: GikuyuApp()));
}

class GikuyuApp extends StatelessWidget {
  const GikuyuApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Gĩkũyũ',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AppShell(),
      );
}
