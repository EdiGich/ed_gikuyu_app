import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/appearance.dart';

class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});
  @override ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}
class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  bool _busy = false;
  Future<void> _change(ThemeMode mode) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await AppearanceStore.save(mode);
      if (mounted) ref.read(appearanceProvider.notifier).state = mode;
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save appearance. Try again.')));
    } finally { if (mounted) setState(() => _busy = false); }
  }
  @override Widget build(BuildContext context) {
    final mode = ref.watch(appearanceProvider);
    return Scaffold(appBar:AppBar(title:const Text('Appearance')),body:ListView(padding:const EdgeInsets.all(20),children:[
      const Text('Choose a light, dark or system appearance. Your device’s text-size and accessibility settings still apply.'),
      const SizedBox(height:16),
      for(final choice in ThemeMode.values) RadioListTile<ThemeMode>(value:choice,groupValue:mode,onChanged:_busy?null:(value){if(value!=null)_change(value);},title:Text(switch(choice){ThemeMode.system=>'Follow device',ThemeMode.light=>'Light',ThemeMode.dark=>'Dark'})),
      if(_busy)const LinearProgressIndicator(),
    ]));
  }
}
