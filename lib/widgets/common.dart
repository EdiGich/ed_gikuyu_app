import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Kente-style dashed divider seen under every screen title.
class KenteStripe extends StatelessWidget {
  const KenteStripe({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 5, width: double.infinity, child: CustomPaint(painter: _KentePainter()));
}

class _KentePainter extends CustomPainter {
  const _KentePainter();
  static const _colors = [AppColors.terracotta, AppColors.ink, AppColors.gold, AppColors.terracotta, AppColors.ink];
  @override
  void paint(Canvas canvas, Size size) {
    const w = 10.0, gap = 5.0;
    var x = 0.0, i = 0;
    while (x < size.width) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(w, size.width - x), size.height),
          Paint()..color = _colors[i % _colors.length]);
      x += w + gap;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = AppColors.terracotta});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: .6, color: color));
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key, required this.child, this.color = AppColors.surface,
    this.border, this.padding = const EdgeInsets.all(18), this.onTap, this.radius = 20,
  });
  final Widget child;
  final Color color;
  final Color? border;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: border == null ? BorderSide(color: AppColors.line.withValues(alpha: .6)) : BorderSide(color: border!, width: 1.6),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      );
}

class PillTag extends StatelessWidget {
  const PillTag(this.text, {super.key, this.bg = AppColors.greenTint, this.fg = AppColors.green, this.dot = false});
  final String text;
  final Color bg, fg;
  final bool dot;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot) ...[Container(width: 7, height: 7, decoration: BoxDecoration(color: fg, shape: BoxShape.circle)), const SizedBox(width: 6)],
          Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg)),
        ]),
      );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onTap, this.inverted = false, this.icon = Icons.arrow_forward});
  final String label;
  final VoidCallback? onTap;
  final bool inverted;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final bg = inverted ? Colors.white : AppColors.terracotta;
    final fg = inverted ? AppColors.terracotta : Colors.white;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(children: [
            Expanded(child: Text(label, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600))),
            Icon(icon, color: fg, size: 20),
          ]),
        ),
      ),
    );
  }
}

/// Standard screen header: eyebrow, big title, subtitle, kente stripe.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.eyebrow, required this.title, this.subtitle, this.trailing});
  final String eyebrow, title;
  final String? subtitle;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Eyebrow(eyebrow), if (trailing != null) trailing!]),
        const SizedBox(height: 10),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: const TextStyle(color: AppColors.muted, fontSize: 14.5)),
        ],
        const SizedBox(height: 18),
        const KenteStripe(),
        const SizedBox(height: 20),
      ]);
}

class AppProgressBar extends StatelessWidget {
  const AppProgressBar(this.value, {super.key, this.color = AppColors.terracotta, this.track, this.height = 6});
  final double value;
  final Color color;
  final Color? track;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
          value: value, minHeight: height, color: color,
          backgroundColor: track ?? AppColors.line,
        ),
      );
}

/// [ ĩ ] [ ũ ] [ Ĩ ] [ Ũ ] – inserts at the cursor, not at the end.
class DiacriticBar extends StatelessWidget {
  const DiacriticBar({super.key, required this.controller});
  final TextEditingController controller;
  static const chars = ['ĩ', 'ũ', 'Ĩ', 'Ũ'];

  void _insert(String ch) {
    final t = controller.text, s = controller.selection;
    final start = s.isValid ? s.start : t.length;
    final end = s.isValid ? s.end : t.length;
    controller.value = TextEditingValue(
      text: t.replaceRange(start, end, ch),
      selection: TextSelection.collapsed(offset: start + ch.length),
    );
  }

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final c in chars)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _insert(c),
                child: Container(
                  width: 44, height: 38, alignment: Alignment.center,
                  child: Text(c, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.35)),
                ),
              ),
            ),
          ),
      ]);
}

/// Circular goal ring (Progress screen).
class RingProgress extends StatelessWidget {
  const RingProgress({super.key, required this.value, required this.child, this.size = 96});
  final double value, size;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: size, height: size,
        child: CustomPaint(painter: _RingPainter(value), child: Center(child: child)),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v);
  final double v;
  @override
  void paint(Canvas c, Size s) {
    const stroke = 9.0;
    final rect = Offset(stroke / 2, stroke / 2) & Size(s.width - stroke, s.height - stroke);
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round;
    c.drawArc(rect, 0, math.pi * 2, false, p..color = AppColors.line);
    c.drawArc(rect, -math.pi / 2, math.pi * 2 * v, false, p..color = AppColors.terracotta);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v;
}

/// Animated Games Button with neon green color and spinning 3-ball animation.
class GamesButton extends StatefulWidget {
  final VoidCallback onTap;
  const GamesButton({super.key, required this.onTap});

  @override
  State<GamesButton> createState() => _GamesButtonState();
}

class _GamesButtonState extends State<GamesButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
    _rotation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      onTap: widget.onTap,
      color: AppColors.neonGreen.withValues(alpha: 0.15),
      border: AppColors.neonGreen,
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        // Animated 3-ball spinning animation
        SizedBox(
          width: 48,
          height: 48,
          child: AnimatedBuilder(
            animation: _rotation,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: List.generate(3, (index) {
                  final angle = _rotation.value + (index * 2 * math.pi / 3);
                  final radius = 18.0;
                  return Transform.translate(
                    offset: Offset(
                      math.cos(angle) * radius,
                      math.sin(angle) * radius,
                    ),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.neonGreen,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.neonGreen.withValues(alpha: 0.6),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Play offline learning games',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.foreground(context, AppColors.neonGreen),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Bubble pop, matching, spelling & more',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.foreground(context, AppColors.muted),
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: AppColors.neonGreen),
      ]),
    );
  }
}
