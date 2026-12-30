import 'dart:math';

import 'package:flutter/material.dart';

/// Drawn castle courtyard, used until assets/images/home/bg.png is added.
class CastlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF101A45), Color(0xFF4A3F78), Color(0xFFB5785A)],
          stops: [0, 0.3, 0.48],
        ).createShader(Offset.zero & size),
    );
    final random = Random(3);
    for (int i = 0; i < 50; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h * 0.25),
        random.nextDouble() * 1.4,
        Paint()..color = Colors.white70,
      );
    }

    void block(double x, double y, double bw, double bh, Color color) {
      canvas.drawRect(Rect.fromLTWH(x, y, bw, bh), Paint()..color = color);
      final tooth = bw / 7;
      for (int i = 0; i < 4; i++) {
        canvas.drawRect(
            Rect.fromLTWH(x + i * tooth * 2, y - tooth, tooth, tooth),
            Paint()..color = color);
      }
    }

    void window(double x, double y) => canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w * 0.03, h * 0.028), const Radius.circular(8)),
          Paint()..color = const Color(0xFFFFC76B),
        );

    const far = Color(0xFF454A6B);
    const near = Color(0xFF545B73);
    block(w * 0.18, h * 0.27, w * 0.64, h * 0.2, far);
    block(w * 0.03, h * 0.19, w * 0.18, h * 0.3, near);
    block(w * 0.79, h * 0.19, w * 0.18, h * 0.3, near);
    block(w * 0.36, h * 0.24, w * 0.28, h * 0.2, far);
    for (final x in [0.105, 0.865]) {
      window(w * x, h * 0.23);
      window(w * x, h * 0.31);
    }
    window(w * 0.45, h * 0.29);
    window(w * 0.52, h * 0.29);
    block(-5, h * 0.42, w + 10, h * 0.09, const Color(0xFF666D80));

    // courtyard floor
    canvas.drawRect(Rect.fromLTWH(0, h * 0.5, w, h * 0.5),
        Paint()..color = const Color(0xFF3D414F));
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFF575C6C);
    for (double r = 0.3; r <= 1.2; r += 0.18) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(w / 2, h * 0.64), width: w * r * 1.3, height: h * r * 0.28),
          ring);
    }
  }

  @override
  bool shouldRepaint(CastlePainter oldDelegate) => false;
}

/// Floating blue and gold sparks.
class SparkPainter extends CustomPainter {
  SparkPainter(this.anim) : super(repaint: anim);

  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(11);
    for (int i = 0; i < 26; i++) {
      final x = random.nextDouble() * size.width;
      final speed = 1 + random.nextInt(2); // whole number, so the loop is smooth
      final rise = (random.nextDouble() + anim.value * speed) % 1.0;
      final alpha = (sin(rise * pi) * 200).round();
      canvas.drawCircle(
        Offset(x + sin((rise + i) * 2 * pi) * 6, size.height * (1 - rise)),
        1.2 + random.nextDouble() * 1.6,
        Paint()
          ..color = (i.isEven ? const Color(0xFF5CD0FF) : const Color(0xFFFFD36B))
              .withAlpha(alpha),
      );
    }
  }

  @override
  bool shouldRepaint(SparkPainter oldDelegate) => false;
}
