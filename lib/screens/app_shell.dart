import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../learning/learning_navigation.dart';
import '../learning/learning_providers.dart';
import '../lessons/reading_position.dart';
import '../knowledge/personal_library.dart';
import '../games/game_progress.dart';
import '../theme/app_theme.dart';
import '../widgets/cultural_icons.dart';
import '../widgets/nav_blob.dart';
import 'home_screen.dart';
import 'lessons_screen.dart';
import 'games_screen.dart';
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
      GamesScreen(),
      const ProgressScreen(),
      const TutorScreen(),
    ];
    const items = [
      (Icon(LucideIcons.house), 'Home'),
      (Icon(LucideIcons.bookOpen), 'Lessons'),
      (Icon(LucideIcons.gamepad2), 'Play'),
      (Icon(LucideIcons.chartNoAxesColumn), 'Progress'),
      (MugumoIcon(), 'AI Tutor'),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _showExitConfirmation(context);
        }
      },
      child: Scaffold(
        // Pages scroll under the floating bar; each tab pads its end by
        // MediaQuery.paddingOf(context).bottom so its last item clears the bar.
        extendBody: true,
        body: SafeArea(bottom: false, child: IndexedStack(index: i, children: pages)),
        bottomNavigationBar: FloatingNavBar(selectedIndex: i, onSelected: go, items: items),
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

/// Floating pill nav bar in the home banner's green. The selected tab sits in a
/// white circle that moves between tabs (see [NavMotion]); the others are white
/// icons. The screen switches on tap while the circle is still moving. Labels are
/// read out and shown as tooltips.
class FloatingNavBar extends StatefulWidget {
  const FloatingNavBar({super.key, required this.selectedIndex, required this.onSelected, required this.items});
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  /// Each tab's icon (coloured by the bar) and label.
  final List<(Widget, String)> items;

  @override
  State<FloatingNavBar> createState() => _FloatingNavBarState();
}

class _FloatingNavBarState extends State<FloatingNavBar> with SingleTickerProviderStateMixin {
  static const _radius = 25.0;
  late final AnimationController _c;
  NavMotion? _motion;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this)
      ..addListener(() => setState(() {}))
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) HapticFeedback.selectionClick(); // it has landed
      });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FloatingNavBar old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex == widget.selectedIndex) return;
    // No travel with reduce motion or a screen reader: the circle is simply there.
    final calm = MediaQuery.disableAnimationsOf(context) || MediaQuery.accessibleNavigationOf(context);
    if (calm) {
      _c.stop();
      _motion = null;
      return;
    }
    // Continue from wherever the circle is, so a second tap mid-move never jumps.
    final from = _c.isAnimating && _motion != null ? _motion!.positionAt(_c.value) : old.selectedIndex.toDouble();
    _motion = NavMotion.between(from, widget.selectedIndex);
    _c.duration = _motion!.duration;
    _c.forward(from: 0);
  }

  List<NavBlob> get _blobs => _motion != null && _c.isAnimating
      ? _motion!.blobsAt(_c.value)
      : [NavBlob(widget.selectedIndex.toDouble(), 1, 1)];

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.adapt(context, AppColors.bg);
    final blobs = _blobs;
    final idle = Colors.white.withValues(alpha: .85);
    // See-through strip: content shows behind the bar and fades out near the bottom edge.
    return DecoratedBox(
      decoration: BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [bg.withValues(alpha: 0), bg.withValues(alpha: .55), bg.withValues(alpha: .8)],
        stops: const [0, .55, 1],
      )),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.green,
              borderRadius: BorderRadius.circular(33),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 6))],
            ),
            child: LayoutBuilder(builder: (context, c) {
              final tabWidth = c.maxWidth / widget.items.length;
              return Stack(children: [
                Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: NavBlobPainter(
                  blobs: blobs, tabWidth: tabWidth, radius: _radius, color: Colors.white)))),
                Row(children: [
                  for (var n = 0; n < widget.items.length; n++)
                    Expanded(child: _NavItem(
                      icon: widget.items[n].$1, label: widget.items[n].$2, selected: n == widget.selectedIndex,
                      iconColor: Color.lerp(idle, AppColors.green, navCoverage(blobs, n))!,
                      onTap: () {
                        if (n != widget.selectedIndex) HapticFeedback.selectionClick();
                        widget.onSelected(n); // switch the screen now; the circle catches up
                      },
                    )),
                ]),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.iconColor, required this.onTap});
  final Widget icon;
  final String label;
  final bool selected;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true, selected: selected, label: label, excludeSemantics: true,
        child: Tooltip(
          message: label,
          child: InkResponse(
            onTap: onTap,
            radius: 30,
            highlightColor: Colors.transparent,
            splashColor: Colors.white24,
            child: Center(child: IconTheme(data: IconThemeData(size: 22, color: iconColor), child: icon)),
          ),
        ),
      );
}
