import 'dart:math' as math;
import 'dart:ui' show lerpDouble;
import 'package:flutter/animation.dart';
import 'package:flutter/rendering.dart';

/// One blob of the nav bar's moving circle. [x] is in tab units (0 = first tab's
/// centre, 1 = second's...). [rx] and [ry] are radii as a fraction of the full circle.
class NavBlob {
  const NavBlob(this.x, this.rx, this.ry);
  final double x, rx, ry;
}

/// How the selection circle moves from one tab to another.
///
/// Next tab over ([split]): the circle buds a second blob towards the new tab,
/// they stay joined by a narrowing neck that pinches and snaps, like a dividing
/// cell; the old blob shrinks away and the new one swells to full size.
/// Further away: one blob flows across the bar, stretched by its speed, passing
/// under the icons in between. Both end with a small squash as the circle settles.
class NavMotion {
  const NavMotion._(this.from, this.to, this.split, this.duration);
  final double from;
  final int to;
  final bool split;
  final Duration duration;

  static const splitDuration = Duration(milliseconds: 320);

  /// [from] may be fractional when a move is interrupted part-way.
  factory NavMotion.between(double from, int to) {
    final distance = (to - from).abs();
    final split = distance <= 1.05;
    final ms = split ? splitDuration.inMilliseconds : math.min(520, (280 + 60 * (distance - 1)).round());
    return NavMotion._(from, to, split, Duration(milliseconds: ms));
  }

  /// A small squash-and-recover in the last part of the move.
  static double _squash(double t) => t <= .82 ? 0 : math.sin(math.pi * (t - .82) / .18) * .07;

  List<NavBlob> blobsAt(double t) {
    if (t >= 1) return [NavBlob(to.toDouble(), 1, 1)];
    final sq = _squash(t);
    if (split) {
      final b = lerpDouble(from, to, Curves.easeInOutCubic.transform(t))!;
      final old = 1 - Curves.easeIn.transform(((t - .15) / .85).clamp(0.0, 1.0));
      final grow = lerpDouble(.6, 1, Curves.easeOut.transform(t))!;
      return [NavBlob(from, old, old), NavBlob(b, grow * (1 + sq), grow * (1 - sq))];
    }
    final x = lerpDouble(from, to, Curves.easeInOutCubic.transform(t))!;
    final speed = math.sin(math.pi * t);
    return [NavBlob(x, (1 + .45 * speed) * (1 + sq), (1 - .14 * speed) * (1 - sq))];
  }

  /// Where the circle is now, to continue from if the user taps again mid-move.
  double positionAt(double t) => blobsAt(t).last.x;
}

/// How much of tab [index]'s icon sits under the circle (0 to 1). The icon turns
/// from white to green by this much, so icons flicker green as the circle passes.
double navCoverage(List<NavBlob> blobs, int index) {
  var c = 0.0;
  for (final b in blobs) {
    c = math.max(c, (1 - (b.x - index).abs() * 1.6).clamp(0.0, 1.0) * b.ry.clamp(0.0, 1.0));
  }
  return c;
}

/// Paints the blobs, and while a cell divides, the neck joining them.
class NavBlobPainter extends CustomPainter {
  NavBlobPainter({required this.blobs, required this.tabWidth, required this.radius, required this.color});
  final List<NavBlob> blobs;
  final double tabWidth, radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..isAntiAlias = true;
    final cy = size.height / 2;
    Offset centre(NavBlob b) => Offset(tabWidth * (b.x + .5), cy);
    for (final b in blobs) {
      if (b.rx <= 0 || b.ry <= 0) continue;
      canvas.drawOval(Rect.fromCenter(center: centre(b), width: 2 * radius * b.rx, height: 2 * radius * b.ry), paint);
    }
    if (blobs.length == 2) {
      final neck = metaballBridge(centre(blobs[0]), radius * blobs[0].ry, centre(blobs[1]), radius * blobs[1].ry);
      if (neck != null) canvas.drawPath(neck, paint);
    }
  }

  @override
  bool shouldRepaint(NavBlobPainter old) => true;
}

/// The curved neck joining two circles, narrowing as they part and gone once
/// they are more than [breakAt] times their combined radii apart. After the
/// classic metaball construction (two tangent points on each circle joined by
/// cubic curves).
Path? metaballBridge(Offset c1, double r1, Offset c2, double r2, {double v = .5, double handle = 2.4, double breakAt = 1.25}) {
  final d = (c1 - c2).distance;
  if (r1 <= 0 || r2 <= 0 || d > (r1 + r2) * breakAt || d <= (r1 - r2).abs()) return null;
  double u1 = 0, u2 = 0;
  if (d < r1 + r2) {
    u1 = math.acos(((r1 * r1 + d * d - r2 * r2) / (2 * r1 * d)).clamp(-1.0, 1.0));
    u2 = math.acos(((r2 * r2 + d * d - r1 * r1) / (2 * r2 * d)).clamp(-1.0, 1.0));
  }
  final between = math.atan2(c2.dy - c1.dy, c2.dx - c1.dx);
  final spread = math.acos(((r1 - r2) / d).clamp(-1.0, 1.0));
  final a1 = between + u1 + (spread - u1) * v;
  final a2 = between - u1 - (spread - u1) * v;
  final a3 = between + math.pi - u2 - (math.pi - u2 - spread) * v;
  final a4 = between - math.pi + u2 + (math.pi - u2 - spread) * v;
  Offset polar(Offset c, double a, double r) => c + Offset(math.cos(a), math.sin(a)) * r;
  final p1 = polar(c1, a1, r1), p2 = polar(c1, a2, r1), p3 = polar(c2, a3, r2), p4 = polar(c2, a4, r2);
  final scale = math.min(v * handle, (p1 - p3).distance / (r1 + r2)) * math.min(1.0, d * 2 / (r1 + r2));
  final h1 = r1 * scale, h2 = r2 * scale;
  final h1a = polar(p1, a1 - math.pi / 2, h1), h2a = polar(p2, a2 + math.pi / 2, h1);
  final h3 = polar(p3, a3 + math.pi / 2, h2), h4 = polar(p4, a4 - math.pi / 2, h2);
  return Path()
    ..moveTo(p1.dx, p1.dy)
    ..cubicTo(h1a.dx, h1a.dy, h3.dx, h3.dy, p3.dx, p3.dy)
    ..lineTo(p4.dx, p4.dy)
    ..cubicTo(h4.dx, h4.dy, h2a.dx, h2a.dy, p2.dx, p2.dy)
    ..close();
}
