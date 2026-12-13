import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tutor_engine.dart';
import '../providers.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _testing = false;
  bool _noKey = true;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final storage = ref.read(secureStorageProvider);
    final userKey = await storage.getGeminiApiKey();
    final hasUserKey = await storage.hasUserConfiguredKey();
    
    if (!mounted) return;
    setState(() {
      if (hasUserKey && userKey != null) _controller.text = userKey;
      _noKey = !hasUserKey;
    });
  }

  Future<void> _saveKey() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;
    final storage = ref.read(secureStorageProvider);
    await storage.setGeminiApiKey(key);
    if (!mounted) return;
    ref.invalidate(lessonApiKeyProvider);
    ref.invalidate(tutorEngineProvider);
    setState(() {
      _noKey = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key saved')),
      );
    }
  }

  Future<void> _clearKey() async {
    final storage = ref.read(secureStorageProvider);
    await storage.deleteGeminiApiKey();
    if (!mounted) return;
    ref.invalidate(lessonApiKeyProvider);
    ref.invalidate(tutorEngineProvider);
    _controller.clear();
    setState(() {
      _noKey = true;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API key cleared. Offline learning remains available.')),
      );
    }
  }

  Future<void> _testConnection() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your Gemini API key first.')));
      return;
    }

    setState(() => _testing = true);

    try {
      final retriever = await ref.read(grammarRetrieverProvider.future);
      final engine = GeminiTutorEngine(apiKey: key, retriever: retriever);
      await engine.sendMessage(
        userMessage: 'Wĩ mwega?',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection successful!'), backgroundColor: AppColors.green),
        );
      }
    } on TutorFailure catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not complete the connection test. Check the grammar assets and network.')));
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tutor Settings'),
        backgroundColor: AppColors.bg,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            const ScreenHeader(
              eyebrow: 'Configuration',
              title: 'Gemini API Key',
              subtitle: 'Required for Gemini responses. Auto mode can fall back to offline grammar. Stored securely on device.',
            ),
            const SizedBox(height: 24),
            SurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'API Key',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    obscureText: _obscure,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      hintText: 'Enter your Gemini API key',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppColors.muted),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          'Save',
                          onTap: _saveKey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _testing ? null : _testConnection,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: AppColors.terracotta),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _testing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Test Connection', style: TextStyle(color: AppColors.terracotta)),
                        ),
                      ),
                    ],
                  ),
                  if (!_noKey) ...[
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _clearKey,
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                      label: const Text('Clear Key', style: TextStyle(color: Colors.red)),
                      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 8)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            SurfaceCard(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      _noKey ? Icons.info_outline : Icons.check_circle,
                      color: _noKey ? AppColors.muted : AppColors.green,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _noKey
                            ? 'No API key configured. Lessons and offline practice still work.'
                            : 'Personal API key configured. Test the connection to verify access.',
                        style: TextStyle(
                          color: _noKey ? AppColors.muted : AppColors.green,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          SurfaceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                  const Text(
                    'Your API key is stored securely in the device keystore/keychain. '
                    'It is used to authenticate requests to Gemini and is not included in backups. '
                    'The tutor uses gemini-3.8-flash. Quotas and billing depend on your Gemini project. A connection test consumes one request. Only your question, recent dialogue and selected grammar passages are sent to Gemini.',
                    style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}