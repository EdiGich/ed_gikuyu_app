import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/app_theme.dart';

/// Logo diameter. The Android launch screens draw the logo at this size too,
/// so the hand-over from the system splash is invisible.
const double kSplashLogoSize = 112;

/// One fast revolution of the ring.
const Duration kSplashTurn = Duration(milliseconds: 1300);

/// The slow drift after each revolution, before the next one.
const Duration kSplashDrift = Duration(milliseconds: 1100);

/// How far the ring creeps during the drift.
const double kSplashDriftAngle = pi / 5;

/// How long the splash takes to fade off the ready app.
const Duration kSplashFadeOut = Duration(milliseconds: 350);

/// The ring angle after [elapsed]: one full turn that speeds up and eases
/// off, then a slow drift, then again. Always moves forward, so the coloured
/// dashes never jump.
double splashRingAngle(Duration elapsed) {
  final turn = kSplashTurn.inMicroseconds, drift = kSplashDrift.inMicroseconds;
  final cycle = turn + drift;
  final us = elapsed.inMicroseconds;
  final done = us ~/ cycle, within = us % cycle;
  final base = done * (2 * pi + kSplashDriftAngle);
  if (within < turn) return base + 2 * pi * Curves.easeInOutCubic.transform(within / turn);
  return base + 2 * pi + kSplashDriftAngle * Curves.easeInOut.transform((within - turn) / drift);
}

/// The kente-coloured dotted ring around the logo.
class SplashRingPainter extends CustomPainter {
  SplashRingPainter({required this.angle, required this.green, required this.ink}) : super(repaint: angle);
  final ValueListenable<double> angle;
  final Color green, ink;

  static const dashes = 36;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [AppColors.terracotta, AppColors.gold, green, ink];
    final center = size.center(Offset.zero);
    final radius = kSplashLogoSize / 2 + 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const step = 2 * pi / dashes;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < dashes; i++) {
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, angle.value - pi / 2 + i * step, step * .42, false, paint);
    }
  }

  @override
  bool shouldRepaint(SplashRingPainter old) => old.angle != angle || old.green != green || old.ink != ink;
}

/// The round logo with the revolving dotted ring. With reduced motion the
/// ring holds still.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  final _angle = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((elapsed) => _angle.value = splashRingAngle(elapsed));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.disableAnimationsOf(context);
    if (calm && _ticker.isActive) {
      _ticker.stop();
    } else if (!calm && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const box = kSplashLogoSize + 40;
    return Scaffold(
      backgroundColor: AppColors.adapt(context, AppColors.bg),
      body: Center(
        child: Semantics(
          label: 'Learn Gĩkũyũ is starting',
          child: SizedBox(
            width: box, height: box,
            child: CustomPaint(
              key: const ValueKey('splash_ring'),
              painter: SplashRingPainter(angle: _angle,
                green: AppColors.foreground(context, AppColors.green), ink: AppColors.adapt(context, AppColors.ink)),
              child: Center(
                child: ClipOval(
                  child: Image.asset('assets/branding/logo_round.png',
                    width: kSplashLogoSize, height: kSplashLogoSize, fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium, excludeFromSemantics: true),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [SplashScreen] while [startup] runs. The moment the app it
/// returns is ready, the app is laid underneath and the splash fades out on
/// top of it, revealing it. No minimum time: a fast start stays fast.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key, required this.startup});
  final Future<Widget> startup;
  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  Widget? _app;
  bool _splashGone = false;

  @override
  void initState() {
    super.initState();
    widget.startup.catchError((Object e) => _failure(e)).then((app) {
      if (!mounted) return;
      final calm = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
      setState(() { _app = app; _splashGone = calm; });
    });
  }

  static Widget _failure(Object e) {
    debugPrint('Startup failed: $e');
    return const MaterialApp(home: Scaffold(body: SafeArea(child: Padding(padding: EdgeInsets.all(24),
      child: Center(child: Text('The app could not start. Fully close and reopen it to try again.'))))));
  }

  @override
  Widget build(BuildContext context) => Stack(
    textDirection: TextDirection.ltr,
    fit: StackFit.expand,
    children: [
      if (_app != null) KeyedSubtree(key: const ValueKey('app'), child: _app!),
      if (!_splashGone) IgnorePointer(
        ignoring: _app != null,
        child: AnimatedOpacity(
          opacity: _app == null ? 1 : 0,
          duration: kSplashFadeOut,
          curve: Curves.easeOut,
          onEnd: () { if (mounted) setState(() => _splashGone = true); },
          child: MaterialApp(
            key: const ValueKey('splash'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(), darkTheme: AppTheme.dark(),
            home: const SplashScreen(),
          ),
        ),
      ),
    ],
  );
}
