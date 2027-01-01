import 'dart:math';

import 'package:flutter/material.dart';

import '../models/seasons.dart';

/// The looping weather of a season.
class SeasonWeather extends StatefulWidget {
  const SeasonWeather({super.key, required this.season});

  final Season season;

  @override
  State<SeasonWeather> createState() => _SeasonWeatherState();
}

class _SeasonWeatherState extends State<SeasonWeather>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
              size: Size.infinite,
              painter: _WeatherPainter(_anim, widget.season)),
        ),
      );
}

class _WeatherPainter extends CustomPainter {
  _WeatherPainter(this.anim, this.season) : super(repaint: anim);

  final Animation<double> anim;
  final Season season;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(season.number);
    final paint = Paint();
    final fx = season.fx;
    for (var i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final start = random.nextDouble();
      final radius = 1.5 + random.nextDouble() * 3;
      // whole numbers, so the loop has no jump
      final speed = 1 + random.nextInt(2);
      final turn = anim.value * 2 * pi;
      final falling = fx == SeasonFx.snow || fx == SeasonFx.leaves;
      final move = fx == SeasonFx.stars ? 0.0 : anim.value * speed;
      final y = ((falling ? start + move : start - move) % 1) * size.height;
      final sway = fx == SeasonFx.stars ? 0.0 : sin(turn * 2 + i) * 14;
      final glow = fx == SeasonFx.stars
          ? 0.5 + 0.5 * sin(turn * (3 + i % 4) + i)
          : 0.75;
      paint.color = season.accent.withAlpha((glow * 220).round());

      canvas.save();
      canvas.translate(x + sway, y);
      switch (fx) {
        case SeasonFx.leaves:
          canvas.rotate(turn * speed + i);
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset.zero,
                  width: radius * 4,
                  height: radius * 1.8),
              paint);
        case SeasonFx.stars:
          final r = radius * (0.6 + glow);
          canvas.drawPath(
              Path()
                ..moveTo(0, -r * 2)
                ..quadraticBezierTo(0, 0, r * 2, 0)
                ..quadraticBezierTo(0, 0, 0, r * 2)
                ..quadraticBezierTo(0, 0, -r * 2, 0)
                ..quadraticBezierTo(0, 0, 0, -r * 2),
              paint);
        case SeasonFx.embers:
          canvas.drawOval(
              Rect.fromCenter(
                  center: Offset.zero, width: radius, height: radius * 3),
              paint);
        case SeasonFx.sparks || SeasonFx.snow:
          canvas.drawCircle(Offset.zero, radius, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_WeatherPainter oldDelegate) =>
      oldDelegate.season != season;
}
