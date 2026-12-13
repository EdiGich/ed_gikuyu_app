import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'lessons_screen.dart';
import 'practice_screen.dart';
import 'progress_screen.dart';
import 'tutor_screen.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});
  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> with WidgetsBindingObserver {
  DateTime? _lastBackPress;
  @override void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) { ref.invalidate(learningSummaryProvider); }
  }
  void go(int i) => ref.read(activeLearningTabProvider.notifier).state = i;

  bool _onWillPop(BuildContext context) {
    final now = DateTime.now();
    if (_lastBackPress == null || now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
      _lastBackPress = now;
      if (mounted) {
        // Show snackbar immediately - synchronous, no async gap
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Press back again to exit'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false; // Don't pop
    }
    return true; // Allow pop (exit app)
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final shouldPop = _onWillPop(context);
        if (shouldPop && mounted) {
          Navigator.of(context).pop();
        }
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    ref.listen(activeLearningTabProvider, (previous, next) {
      if (next == 0 || next == 3) { ref.invalidate(learningSummaryProvider); }
    });
    final _i = ref.watch(activeLearningTabProvider);
    final pages = [
      HomeScreen(onGoTo: go),
      const LessonsScreen(),
      const PracticeScreen(),
      const ProgressScreen(),
      const TutorScreen(),
    ];
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.menu_book_outlined, 'Lessons'),
      (Icons.bolt_outlined, 'Practice'),
      (Icons.bar_chart_rounded, 'Progress'),
      (Icons.auto_awesome_outlined, 'AI Tutor'),
    ];
    return Scaffold(
      body: SafeArea(bottom: false, child: IndexedStack(index: _i, children: pages)),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.line))),
        child: SafeArea(
          child: Row(children: [
            for (var k = 0; k < items.length; k++)
              Expanded(
                child: InkWell(
                  onTap: () => go(k),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(items[k].$1, color: _i == k ? AppColors.terracotta : AppColors.muted),
                      const SizedBox(height: 4),
                      Text(items[k].$2,
                          style: TextStyle(
                              fontSize: 12, fontWeight: _i == k ? FontWeight.w700 : FontWeight.w500,
                              color: _i == k ? AppColors.terracotta : AppColors.muted)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}