import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../game/game_state.dart';

class PieceComponent extends PositionComponent {
  final Player player;
  bool isSelected = false;
  bool isOnBoard = false;
  Sprite? _sprite;
  bool _loaded = false;

  PieceComponent(this.player);

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
    try {
      final imagePath = player == Player.x ? 'game/X_baord.png' : 'game/O_board.png';
      _sprite = await Sprite.load(imagePath);
    } catch (e) {
      print('Piece image not found.');
    }
    _loaded = true;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Glow effect when selected (on board or in container)
    if (isSelected) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFEF9F).withOpacity(0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      
      canvas.drawCircle(
        Offset(size.x / 2, size.y / 2),
        size.x / 1.4,
        glowPaint,
      );
    }
    
    if (_loaded && _sprite != null) {
      _sprite!.render(canvas, size: size);
    }
  }

  void animateTo(Vector2 newPosition) {
    add(MoveToEffect(newPosition, EffectController(duration: 0.3, curve: Curves.easeOut)));
  }
}