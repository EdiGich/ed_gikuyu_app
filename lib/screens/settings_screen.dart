import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/tutor_engine.dart';
import '../providers.dart';
import '../services/secure_storage.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'about_sources_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tutor Settings'),
        backgroundColor: AppColors.adapt(context, AppColors.bg),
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
                      fillColor: AppColors.adapt(context, AppColors.surface),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: AppColors.adapt(context, AppColors.muted)),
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
                            side:  BorderSide(color: AppColors.foreground(context, AppColors.terracotta)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: _testing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              :  Text('Test Connection', style: TextStyle(color: AppColors.foreground(context, AppColors.terracotta))),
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
                      color: _noKey ? AppColors.adapt(context, AppColors.muted) : AppColors.foreground(context, AppColors.green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _noKey
                            ? 'No API key configured. Lessons and offline practice still work.'
                            : 'Personal API key configured. Test the connection to verify access.',
                        style: TextStyle(
                          color: _noKey ? AppColors.adapt(context, AppColors.muted) : AppColors.foreground(context, AppColors.green),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          SurfaceCard(padding: const EdgeInsets.all(16),child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[
            Text('OpenAI API Key',style:Theme.of(context).textTheme.titleMedium),
            const SizedBox(height:8),
            const Text('Optional personal-use provider. Select OpenAI in Mũrutani after saving. API usage and connection tests may incur charges. Auto mode still uses Gemini or offline grammar. Lesson generation and AI practice still use Gemini.'),
            const SizedBox(height:12),
            TextField(controller:_openAIController,enabled:_openAILoaded && !_openAIBusy,obscureText:true,autocorrect:false,enableSuggestions:false,decoration:const InputDecoration(labelText:'OpenAI API key')),
            Wrap(spacing:8,children:[
              FilledButton(onPressed:_openAIBusy || !_openAILoaded ? null : ()=>_openAIAction('save'),child:const Text('Save')),
              OutlinedButton(onPressed:_openAIBusy || !_openAILoaded ? null : ()=>_openAIAction('test'),child:const Text('Test connection')),
              if(_openAIConfigured) TextButton(onPressed:_openAIBusy ? null : ()=>_openAIAction('clear'),child:const Text('Clear key')),
            ]),
            if(_openAIBusy) const LinearProgressIndicator(),
            Text(_openAIConfigured ? 'Personal OpenAI key configured' : 'No OpenAI key configured'),
            const SizedBox(height:8),
            const Text('Keys are stored in device secure storage. Direct mobile API access is for personal testing only; a secure backend is recommended for distribution. Your question, recent dialogue and selected local grammar passages are sent to OpenAI when selected.'),
          ])),
          const SizedBox(height: 24),
          SurfaceCard(onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AboutSourcesScreen())), child: const ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.info_outline), title: Text('About & sources'), subtitle: Text('Project GitHub and learning material credits'), trailing: Icon(Icons.chevron_right))),
          const SizedBox(height: 16),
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
                   Text(
                    'Your API key is stored securely in the device keystore/keychain. '
                    'It is used to authenticate requests to Gemini and is not included in backups. '
                    'The tutor uses gemini-3.8-flash. Quotas and billing depend on your Gemini project. A connection test consumes one request. Only your question, recent dialogue and selected grammar passages are sent to Gemini.',
                    style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 13, height: 1.5),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}