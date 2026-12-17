import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../lessons/reading_position.dart';
import '../knowledge/personal_library.dart';
import '../games/game_progress.dart';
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
  @override void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) { ref.invalidate(readingSnapshotProvider); ref.invalidate(learningSummaryProvider); ref.invalidate(personalLibraryProvider); ref.invalidate(gameProgressProvider); }
  }
  void go(int i) => ref.read(activeLearningTabProvider.notifier).state = i;

  @override
  Widget build(BuildContext context) {
    ref.listen(activeLearningTabProvider, (previous,next) {
      if (next == 0 || next == 3) { ref.invalidate(readingSnapshotProvider); ref.invalidate(learningSummaryProvider); ref.invalidate(personalLibraryProvider); ref.invalidate(gameProgressProvider); }
    });
    final i = ref.watch(activeLearningTabProvider);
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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showExitConfirmation(context);
        }
      },
      child: Scaffold(
        body: SafeArea(bottom: false, child: IndexedStack(index: i, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: go,
          labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
          destinations: [for (final item in items) NavigationDestination(icon:Icon(item.$1),label:item.$2,tooltip:item.$2)],
        ),
      ),
    );
  }

  Future<void> _showExitConfirmation(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.adapt(context, AppColors.surface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Exit app?', style: TextStyle(color: AppColors.adapt(context, AppColors.ink))),
        content: Text('Are you sure you want to exit?', style: TextStyle(color: AppColors.adapt(context, AppColors.muted))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: AppColors.adapt(context, AppColors.terracotta))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Exit', style: TextStyle(color: AppColors.adapt(context, AppColors.terracotta), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (shouldExit == true && context.mounted) {
      SystemNavigator.pop();
    }
  }
}
