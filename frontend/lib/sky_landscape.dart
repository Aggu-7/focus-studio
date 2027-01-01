import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A static, resolution-independent illustration for the focus space.
class SkyLandscape extends StatelessWidget {
  final Widget child;
  const SkyLandscape({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: Stack(children: [
      const Positioned.fill(child: IgnorePointer(
        child: CustomPaint(painter: LandscapePainter()),
      )),
      Padding(padding: const EdgeInsets.fromLTRB(16, 24, 16, 64), child: child),
    ]),
  );
}

class LandscapePainter extends CustomPainter {
  const LandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint()..shader = const LinearGradient(
      begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [Color(0xff9ccdea), Color(0xffd4eaf5), Color(0xfff0f5e9)],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, p);
    final scale = math.min(1.0, w / 720);

    final sun = Offset(w * .83, h * .19);
    final glow = Paint()..shader = RadialGradient(
      colors: [const Color(0xfffff6cd), const Color(0x00fff6cd)],
    ).createShader(Rect.fromCircle(center: sun, radius: 75 * scale));
    canvas.drawCircle(sun, 75 * scale, glow);
    canvas.drawCircle(sun, 18 * scale, Paint()..color = const Color(0xffffedb1));

    void cloud(double x, double y, double s) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(s);
      final shape = Path()..moveTo(-52, 12)
        ..cubicTo(-66, 7, -54, -12, -36, -10)
        ..cubicTo(-30, -33, -1, -39, 13, -17)
        ..cubicTo(32, -28, 48, -12, 48, -3)
        ..cubicTo(70, -1, 68, 14, 47, 15)
        ..quadraticBezierTo(0, 20, -52, 12)..close();
      final paint = Paint()..shader = const LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [Color(0xffffffff), Color(0xffe2eef5)],
      ).createShader(const Rect.fromLTWH(-65, -40, 135, 65));
      canvas.drawPath(shape, paint);
      canvas.restore();
    }
    cloud(w * .12, h * .19, .95 * scale);
    cloud(w * .29, h * .09, .48 * scale);
    cloud(w * .95, h * .39, .65 * scale);

    // Distant ridges and overlapping meadow slopes.
    void ridge(double base, double amplitude, double phase, Color color) {
      final path = Path()..moveTo(0, h);
      for (int i = 0; i <= 80; i++) {
        final t = i / 80;
        final y = h * base + h * amplitude *
            (math.sin(t * math.pi * 3 + phase) + .35 * math.sin(t * math.pi * 7 + phase));
        path.lineTo(w * t, y);
      }
      path..lineTo(w, h)..close();
      canvas.drawPath(path, Paint()..color = color);
    }
    ridge(.76, .07, 1.5, const Color(0xffaacbd0));
    ridge(.84, .065, 3.8, const Color(0xff98bfa7));

    void tree(double x, double y, double s) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(s);
      canvas.drawOval(const Rect.fromLTWH(-19, -4, 39, 8),
        Paint()..color = const Color(0x33466c53));
      canvas.drawRRect(RRect.fromRectAndRadius(
        const Rect.fromLTWH(-3, -35, 6, 35), const Radius.circular(3)),
        Paint()..color = const Color(0xff987552));
      final crown = Paint()..shader = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xffbad79a), Color(0xff639878)],
      ).createShader(const Rect.fromLTWH(-23, -65, 46, 42));
      canvas.drawCircle(const Offset(-11, -35), 13, crown);
      canvas.drawCircle(const Offset(10, -38), 15, crown);
      canvas.drawCircle(const Offset(-1, -49), 16, crown);
      canvas.restore();
    }

    if (w > 650) {
      void island(double x, double y, double s) {
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(s);
        final rock = Path()..moveTo(-49, 0)
          ..quadraticBezierTo(-37, 22, -9, 39)
          ..quadraticBezierTo(8, 47, 23, 24)
          ..quadraticBezierTo(43, 16, 49, 0)..close();
        canvas.drawPath(rock, Paint()..shader = const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xffb4a991), Color(0xff81959b)],
        ).createShader(const Rect.fromLTWH(-49, 0, 98, 45)));
        canvas.drawOval(const Rect.fromLTWH(-49, -11, 98, 22),
          Paint()..color = const Color(0xff9dbd86));
        canvas.drawOval(const Rect.fromLTWH(-43, -11, 80, 14),
          Paint()..color = const Color(0xffbbd397));
        tree(-13, -4, .46);
        tree(15, -3, .33);
        canvas.restore();
      }
      island(w * .16, h * .49, .85);
      island(w * .86, h * .54, .62);
    }
    tree(w * .08, h * .82, .95 * scale);
    tree(w * .13, h * .84, .65 * scale);
    tree(w * .90, h * .82, 1.05 * scale);
    tree(w * .95, h * .84, .70 * scale);
    ridge(.94, .055, 1.1, const Color(0xff83b28a));
    ridge(1.01, .035, 4.0, const Color(0xff72a580));

    // Small meadow accents stay at the edges, away from controls.
    final random = math.Random(42);
    for (int i = 0; i < 45; i++) {
      final side = random.nextBool();
      final x = w * (side ? random.nextDouble() * .22 : .78 + random.nextDouble() * .22);
      final y = h * (.94 + random.nextDouble() * .055);
      canvas.drawCircle(Offset(x, y), 1.2 * scale,
        Paint()..color = i.isEven ? const Color(0xfff5d27c) : const Color(0xffdce9c8));
    }
  }

  @override
  bool shouldRepaint(covariant LandscapePainter oldDelegate) => false;
}
