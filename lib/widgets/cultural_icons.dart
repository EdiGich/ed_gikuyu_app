import 'package:flutter/material.dart';

// Icons drawn for the app where Lucide has nothing that fits: the spear head
// for going back, and the mũgumo for the AI tutor. Both take their colour and
// size from the surrounding IconTheme, so they sit beside Lucide icons.

/// A spear head pointing back, for every back button in the app: a
/// diamond-shaped blade, like the diamonds of the card texture, with a
/// midrib and a short bound shaft. Takes its colour from the icon theme, so it
/// follows app bars, light and dark.
class SpearBackIcon extends StatelessWidget {
  const SpearBackIcon({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final side = size ?? icons.size ?? 24;
    final color = icons.color ?? Theme.of(context).colorScheme.onSurface;
    return ExcludeSemantics(child: SizedBox.square(
      dimension: side,
      child: CustomPaint(painter: SpearPainter(color: color, rib: Theme.of(context).scaffoldBackgroundColor)),
    ));
  }
}

class SpearPainter extends CustomPainter {
  const SpearPainter({required this.color, required this.rib});
  final Color color, rib;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final fill = Paint()..color = color..isAntiAlias = true;
    // Blade: tip at the left, widest a third of the way back, then tapering to the socket.
    final blade = Path()
      ..moveTo(1, 12)
      ..quadraticBezierTo(4.6, 6.4, 8.4, 5.2)
      ..quadraticBezierTo(12.6, 9.2, 15.4, 10.9)
      ..lineTo(15.4, 13.1)
      ..quadraticBezierTo(12.6, 14.8, 8.4, 18.8)
      ..quadraticBezierTo(4.6, 17.6, 1, 12)
      ..close();
    canvas.drawPath(blade, fill);
    // Midrib, cut in the page colour.
    canvas.drawLine(const Offset(3.6, 12), const Offset(12.4, 12),
      Paint()..color = rib.withValues(alpha: .9)..strokeWidth = 1..strokeCap = StrokeCap.round);
    // Socket binding and shaft.
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(15.4, 10.2, 18.2, 13.8), const Radius.circular(.9)), fill);
    canvas.drawLine(const Offset(18, 12), const Offset(22.8, 12),
      Paint()..color = color..strokeWidth = 2.4..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(SpearPainter old) => old.color != color || old.rib != rib;
}

/// The mũgumo, the sacred fig the elders gathered and taught under: a wide
/// crown of leafy lobes, a thick trunk and buttress roots. The icon of
/// Mũrutani, the AI tutor.
class MugumoIcon extends StatelessWidget {
  const MugumoIcon({super.key, this.size});
  final double? size;

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final side = size ?? icons.size ?? 24;
    return ExcludeSemantics(child: SizedBox.square(
      dimension: side,
      child: CustomPaint(painter: MugumoPainter(color: icons.color ?? Theme.of(context).colorScheme.onSurface)),
    ));
  }
}

class MugumoPainter extends CustomPainter {
  const MugumoPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    // Stroke weight matches Lucide icons, so it sits evenly in the nav bar.
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // A crown broader than it is tall, the way a mũgumo spreads.
    final crown = Path()
      ..moveTo(4.5, 13)
      ..cubicTo(1.2, 13, 0.8, 8.4, 4.4, 8)
      ..cubicTo(4.6, 4.8, 8.6, 3.6, 10.4, 5.4)
      ..cubicTo(12, 2.6, 16.6, 3, 17.2, 6.2)
      ..cubicTo(21, 5.8, 23.4, 10.4, 20.4, 12.4)
      ..cubicTo(20, 13, 19.6, 13, 19.2, 13)
      ..close();
    canvas.drawPath(crown, stroke);
    // Thick trunk splitting into buttress roots on the ground.
    canvas.drawPath(Path()..moveTo(10.6, 13.4)..lineTo(10.2, 18.4)..quadraticBezierTo(9.4, 20, 6.8, 20.8), stroke);
    canvas.drawPath(Path()..moveTo(13.4, 13.4)..lineTo(13.8, 18.4)..quadraticBezierTo(14.6, 20, 17.2, 20.8), stroke);
    canvas.drawLine(const Offset(12, 18.6), const Offset(12, 20.8), stroke);
  }

  @override
  bool shouldRepaint(MugumoPainter old) => old.color != color;
}
