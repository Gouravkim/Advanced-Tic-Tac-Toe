import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:ui';

class StarComponent extends PositionComponent {
  Sprite? _sprite;
  bool _loaded = false;
  bool _useFallback = false;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    anchor = Anchor.center;
    try {
      _sprite = await Sprite.load('game/star.png');
      _loaded = true;
    } catch (e) {
      print('Star image not found, using fallback: $e');
      _useFallback = true;
      _loaded = true;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    if (_useFallback) {
      // Draw a golden star as fallback
      final paint = Paint()
        ..color = const Color(0xFFFFD700)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      
      _drawStar(canvas, size.x / 2, size.y / 2, size.x / 2.2);
    } else if (_loaded && _sprite != null) {
      // Render the star image
      _sprite!.render(canvas, size: size);
    }
  }

  void _drawStar(Canvas canvas, double cx, double cy, double radius) {
    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * 3.14159 / 5) - 3.14159 / 2;
      final x = cx + radius * _cos(angle);
      final y = cy + radius * _sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  double _cos(double angle) {
    return angle == 0 ? 1 : (angle == 3.14159 ? -1 : 0);
  }

  double _sin(double angle) {
    return angle == 0 ? 0 : (angle == 3.14159 / 2 ? 1 : (angle == -3.14159 / 2 ? -1 : 0));
  }
}