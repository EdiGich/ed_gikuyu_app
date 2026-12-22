import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../domain/tutor_engine.dart';
import '../providers.dart';
import '../services/backup_file.dart';
import '../services/secure_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/ui_kit.dart';
import 'about_sources_screen.dart';
import 'appearance_screen.dart';
import 'backup_screen.dart';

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
  final _openAIController = TextEditingController();
  bool _openAIBusy = false, _openAILoaded = false, _openAIConfigured = false;
  @override
  void initState() {
    super.initState();
    _loadKey();
    _loadOpenAIKey();
  }
  Future<void> _loadOpenAIKey() async {
    try {
      final key=await ref.read(secureStorageProvider).getOpenAIApiKey();
      if(mounted) setState(() { _openAIController.text=key??''; _openAIConfigured=key!=null; _openAILoaded=true; });
    } catch (_) { _notice('Could not read OpenAI key storage.'); }
  }
  Future<void> _openAIAction(String action) async {
    if(_openAIBusy || !_openAILoaded) return;
    final key=SecureStorage.usableKey(_openAIController.text);
    if(action!='clear' && key==null) { _notice('Enter your OpenAI API key.'); return; }
    setState(()=>_openAIBusy=true);
    try {
      final storage=ref.read(secureStorageProvider);
      if(action=='save') {
        await storage.setOpenAIApiKey(key!);
        if(mounted) { ref.invalidate(tutorEngineProvider); setState(()=>_openAIConfigured=true); _notice('OpenAI key saved. Select OpenAI in the tutor.'); }
      } else if(action=='clear') {
        await storage.deleteOpenAIApiKey();
        if(mounted) { ref.invalidate(tutorEngineProvider); _openAIController.clear(); setState(()=>_openAIConfigured=false); _notice('OpenAI key cleared.'); }
      } else {
        final retriever=await ref.read(grammarRetrieverProvider.future);
        await OpenAITutorEngine(apiKey:key!,retriever:retriever).sendMessage(userMessage:'Wĩ mwega?');
        _notice('OpenAI connection successful!');
      }
    } on TutorFailure catch(e) { _notice(e.message); }
      catch(_) { _notice('Could not complete the OpenAI operation.'); }
      finally { if(mounted) setState(()=>_openAIBusy=false); }
  }



  void _notice(String message) {
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  }
  Future<void> _loadKey() async {
    try {
      final userKey=await ref.read(secureStorageProvider).getGeminiApiKey();
      if(!mounted)return;
      setState((){_controller.text=userKey??'';_noKey=userKey==null;});
    } catch (_) { _notice('Secure key storage unavailable. Offline learning still works.'); }
  }
  Future<void> _saveKey() async {
    final key=SecureStorage.usableKey(_controller.text);
    if(key==null){_notice('Enter your personal Gemini API key.');return;}
    try {
      await ref.read(secureStorageProvider).setGeminiApiKey(key);
      if(!mounted)return;
      ref.invalidate(lessonApiKeyProvider);ref.invalidate(tutorEngineProvider);
      setState(()=>_noKey=false);_notice('API key saved');
    } catch (_) { _notice('Could not save the API key securely.'); }
  }
  Future<void> _clearKey() async {
    try {
      await ref.read(secureStorageProvider).deleteGeminiApiKey();
      if(!mounted)return;
      ref.invalidate(lessonApiKeyProvider);ref.invalidate(tutorEngineProvider);
      _controller.clear();setState(()=>_noKey=true);
      _notice('API key cleared. Offline learning remains available.');
    } catch (_) { _notice('Could not clear the API key securely.'); }
  }

  Future<void> _testConnection() async {
    final key = SecureStorage.usableKey(_controller.text);
    if (key == null) {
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
    _openAIController.dispose();
    super.dispose();
  }

  void _push(Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  InputDecoration _keyField(String hint, {Widget? suffix}) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.adapt(context, AppColors.bg),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        suffixIcon: suffix,
      );

  /// "Configured" or "Not set" next to a key's name.
  Widget _status(bool configured) {
    final color = configured ? AppColors.foreground(context, AppColors.green) : AppColors.adapt(context, AppColors.muted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(configured ? LucideIcons.shieldCheck : LucideIcons.circleAlert, size: 14, color: color),
        const SizedBox(width: 5),
        Flexible(child: Text(configured ? 'Configured' : 'Not set', style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _keyHeader(String title, bool configured, Color accent) => Row(children: [
        IconBubble(LucideIcons.keyRound, color: accent, size: 42),
        const SizedBox(width: 12),
        Expanded(child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          _status(configured),
        ])),
      ]);

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.adapt(context, AppColors.muted);
    final small = TextStyle(color: muted, fontSize: 13, height: 1.45);
    final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(99));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.adapt(context, AppColors.bg), elevation: 0, scrolledUnderElevation: 0,
        foregroundColor: AppColors.adapt(context, AppColors.ink),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.paddingOf(context).bottom),
        children: [
          const ScreenHeader(eyebrow: 'Settings', title: 'Make the app yours.',
            subtitle: 'Appearance, backups and the AI Tutor.'),
          const SizedBox(height: 8),
          GroupedCard(children: [
            GroupedRow(key: const Key('settings_appearance'), icon: LucideIcons.sunMoon, accent: AppColors.gold, title: 'Appearance',
              subtitle: 'Light, dark or device theme', onTap: () => _push(const AppearanceScreen())),
            GroupedRow(key: const Key('settings_backup'), icon: LucideIcons.archive, accent: AppColors.green, title: 'Learning backup & restore',
              subtitle: 'Save your local progress, vocabulary, games and notes.', onTap: () => _push(const BackupScreen())),
            GroupedRow(key: const Key('settings_about'), icon: LucideIcons.info, accent: AppColors.green, title: 'About & sources',
              subtitle: 'Project GitHub and learning material credits', onTap: () => _push(const AboutSourcesScreen())),
          ]),
          _BackupNote(onTap: () => _push(const BackupScreen())),
          const SizedBox(height: 28),
          const KenteHeading('AI Tutor'),
          const SizedBox(height: 6),
          Text('Required for Gemini responses. Auto mode can fall back to offline grammar. Keys are stored securely on this device. '
            'Lessons and offline practice work without a key.', style: small),
          const SizedBox(height: 14),
          RaisedTile(
            key: const Key('settings_gemini'),
            accent: AppColors.terracotta, padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _keyHeader('Gemini API key', !_noKey, AppColors.terracotta),
              const SizedBox(height: 14),
              TextField(
                controller: _controller,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                decoration: _keyField('Enter your Gemini API key', suffix: IconButton(
                  tooltip: _obscure ? 'Show key' : 'Hide key',
                  icon: Icon(_obscure ? LucideIcons.eyeOff : LucideIcons.eye, color: muted, size: 20),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )),
              ),
              const SizedBox(height: 14),
              Wrap(spacing: 10, runSpacing: 8, children: [
                FilledButton(onPressed: _saveKey, style: FilledButton.styleFrom(backgroundColor: AppColors.green, shape: pill), child: const Text('Save')),
                OutlinedButton(
                  onPressed: _testing ? null : _testConnection,
                  style: OutlinedButton.styleFrom(shape: pill, foregroundColor: AppColors.foreground(context, AppColors.terracotta),
                    side: BorderSide(color: AppColors.foreground(context, AppColors.terracotta))),
                  child: _testing
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Test Connection'),
                ),
                if (!_noKey) TextButton.icon(
                  onPressed: _clearKey,
                  icon: const Icon(LucideIcons.trash2, color: Colors.red, size: 18),
                  label: const Text('Clear Key', style: TextStyle(color: Colors.red)),
                ),
              ]),
              const SizedBox(height: 10),
              Text(_noKey
                  ? 'No API key configured. Lessons and offline practice still work.'
                  : 'Personal API key configured. Test the connection to verify access.', style: small),
            ]),
          ),
          const SizedBox(height: 14),
          RaisedTile(
            key: const Key('settings_openai'),
            accent: AppColors.green, padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _keyHeader('OpenAI API key', _openAIConfigured, AppColors.green),
              const SizedBox(height: 10),
              Text('Optional personal-use provider. Select OpenAI in Mũrutani after saving. API usage and connection tests may incur charges. '
                'Auto mode still uses Gemini or offline grammar. Lesson generation and AI practice still use Gemini.', style: small),
              const SizedBox(height: 12),
              TextField(controller: _openAIController, enabled: _openAILoaded && !_openAIBusy, obscureText: true,
                autocorrect: false, enableSuggestions: false, decoration: _keyField('OpenAI API key')),
              const SizedBox(height: 12),
              Wrap(spacing: 10, runSpacing: 8, children: [
                FilledButton(onPressed: _openAIBusy || !_openAILoaded ? null : () => _openAIAction('save'),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.green, shape: pill), child: const Text('Save')),
                OutlinedButton(onPressed: _openAIBusy || !_openAILoaded ? null : () => _openAIAction('test'),
                  style: OutlinedButton.styleFrom(shape: pill), child: const Text('Test connection')),
                if (_openAIConfigured) TextButton(onPressed: _openAIBusy ? null : () => _openAIAction('clear'), child: const Text('Clear key')),
              ]),
              if (_openAIBusy) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
              const SizedBox(height: 10),
              Text('Keys are stored in device secure storage. Direct mobile API access is for personal testing only; a secure backend is recommended for distribution. '
                'Your question, recent dialogue and selected local grammar passages are sent to OpenAI when selected.', style: small),
            ]),
          ),
          const SizedBox(height: 14),
          RaisedTile(
            accent: AppColors.gold, padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const IconBubble(LucideIcons.shieldCheck, color: AppColors.gold, size: 38),
              const SizedBox(width: 12),
              Expanded(child: Text(
                'Your API key is stored securely in the device keystore/keychain. '
                'It is used to authenticate requests to Gemini and is not included in backups. '
                'The tutor uses gemini-3.8-flash. Quotas and billing depend on your Gemini project. A connection test consumes one request. Only your question, recent dialogue and selected grammar passages are sent to Gemini.',
                style: small)),
            ]),
          ),
        ],
      ),
    );
  }
}

/// A quiet line under the settings rows when a backup is due. Shows nothing
/// while the last backup is recent, or while the date is still loading.
class _BackupNote extends ConsumerWidget {
  const _BackupNote({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastBackupProvider);
    if (!last.hasValue) return const SizedBox.shrink();
    final note = backupReminder(last.value, DateTime.now());
    if (note == null) return const SizedBox.shrink();
    final muted = AppColors.adapt(context, AppColors.muted);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        key: const Key('settings_backup_note'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(LucideIcons.clock, size: 14, color: muted)),
            const SizedBox(width: 8),
            Expanded(child: Text(note, style: TextStyle(color: muted, fontSize: 12.5, height: 1.4))),
          ]),
        ),
      ),
    );
  }
}
