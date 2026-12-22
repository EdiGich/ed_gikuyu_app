import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Kente-style dashed divider seen under every screen title.
class KenteStripe extends StatelessWidget {
  const KenteStripe({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 5, width: double.infinity,
        // The dark segments turn cream in dark mode, so the stripe stays visible.
        child: CustomPaint(painter: _KentePainter(dark: Theme.of(context).brightness == Brightness.dark)));
}

class _KentePainter extends CustomPainter {
  const _KentePainter({required this.dark});
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = dark ? const Color(0xFFF1E9DF) : AppColors.ink;
    final colors = [AppColors.terracotta, ink, AppColors.gold, AppColors.terracotta, ink];
    const w = 10.0, gap = 5.0;
    var x = 0.0, i = 0;
    while (x < size.width) {
      canvas.drawRect(Rect.fromLTWH(x, 0, math.min(w, size.width - x), size.height),
          Paint()..color = colors[i % colors.length]);
      x += w + gap;
      i++;
    }
  }

  @override
  bool shouldRepaint(_KentePainter old) => old.dark != dark;
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = AppColors.terracotta});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: .6, color: AppColors.foreground(context, color)));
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
        color: AppColors.adapt(context, color),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: border == null ? BorderSide(color: AppColors.adapt(context, AppColors.line).withValues(alpha: .6)) : BorderSide(color: AppColors.foreground(context, border!), width: 1.6),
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
        decoration: BoxDecoration(color: AppColors.adapt(context, bg), borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot) ...[Container(width: 7, height: 7, decoration: BoxDecoration(color: AppColors.foreground(context, fg), shape: BoxShape.circle)), const SizedBox(width: 6)],
          Flexible(child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.foreground(context, fg)))),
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
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 8, children: [Eyebrow(eyebrow), if (trailing != null) trailing!]),
        const SizedBox(height: 10),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: TextStyle(color: AppColors.adapt(context, AppColors.muted), fontSize: 14.5)),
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
          backgroundColor: track ?? AppColors.adapt(context, AppColors.line),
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
  Widget build(BuildContext context) => Wrap(runSpacing: 6, children: [
        for (final c in chars)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: AppColors.adapt(context, AppColors.surface),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _insert(c),
                child: Container(
                  width: 48, height: 48, alignment: Alignment.center,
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
        child: CustomPaint(painter: _RingPainter(value, AppColors.adapt(context, AppColors.line)), child: Center(child: child)),
      );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.track);
  final double v;
  final Color track;
  @override
  void paint(Canvas c, Size s) {
    const stroke = 9.0;
    final rect = Offset(stroke / 2, stroke / 2) & Size(s.width - stroke, s.height - stroke);
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round;
    c.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    c.drawArc(rect, -math.pi / 2, math.pi * 2 * v, false, p..color = AppColors.terracotta);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.v != v || o.track != track;
}
