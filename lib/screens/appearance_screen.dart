import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/appearance.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_kit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    return Scaffold(appBar: flatAppBar(context, title: const Text('Appearance')), body: ListView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 32 + MediaQuery.paddingOf(context).bottom), children: [
        const PageHero(
          key: ValueKey('appearance_hero'),
          colors: AppPalettes.ochre,
          icon: LucideIcons.palette,
          eyebrow: 'Appearance',
          title: 'Light, dark or follow your device',
          subtitle: 'Your device\u2019s text-size and accessibility settings still apply.',
        ),
        const SizedBox(height: 24),
        const KenteHeading('Theme'),
        const SizedBox(height: 12),
        GroupedCard(key: const ValueKey('appearance_choices'), children: [
          for (final choice in ThemeMode.values) SelectRow(
            icon: switch (choice) { ThemeMode.system => LucideIcons.smartphone, ThemeMode.light => LucideIcons.sun, ThemeMode.dark => LucideIcons.moon },
            accent: switch (choice) { ThemeMode.system => AppColors.green, ThemeMode.light => AppColors.gold, ThemeMode.dark => AppColors.terracotta },
            title: switch (choice) { ThemeMode.system => 'Follow device', ThemeMode.light => 'Light', ThemeMode.dark => 'Dark' },
            subtitle: switch (choice) { ThemeMode.system => 'Matches your phone\u2019s setting', ThemeMode.light => 'Cream pages, dark text', ThemeMode.dark => 'Dark pages, easy on the eyes at night' },
            selected: mode == choice,
            onTap: _busy ? null : () => _change(choice),
          ),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        const SizedBox(height: 24),
        const KenteHeading('Preview'),
        const SizedBox(height: 12),
        RaisedTile(key: const ValueKey('appearance_preview'), child: Row(children: [
          const IconBubble(LucideIcons.messageCircle, color: AppColors.green),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('W\u0129 mwega?', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text('How are you?', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
          ])),
        ])),
      ]));
  }
}
