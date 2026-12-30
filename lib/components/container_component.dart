import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../game/game_state.dart';
import '../game/game.dart';
import '../services/sound_manager.dart';

class ContainerComponent extends PositionComponent with TapCallbacks {
  final Player player;
  final int index;
  final AdvancedTicTacToeGame gameRef;
  bool isDisappearing = false;
  Sprite? _sprite;
  bool _loaded = false;

  ContainerComponent(this.player, this.index, this.gameRef);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    anchor = Anchor.center;
    try {
      final imagePath = player == Player.x ? 'game/piece_x.png' : 'game/piece_o.png';
      _sprite = await Sprite.load(imagePath);
    } catch (e) {
      print('Container piece image not found: $e');
    }
    _loaded = true;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (isDisappearing) return;
    
    final state = player == Player.x ? gameRef.gameState.xContainers[index] : gameRef.gameState.oContainers[index];
    if (state.isUsed) return;

    if (state.isSelected) {
      final glowPaint = Paint()
        ..color = const Color(0xFFFFEF9F).withOpacity(0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x / 1.4, glowPaint);
    }

    if (_loaded && _sprite != null) {
      _sprite!.render(canvas, size: size);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameRef.gameState.isAiTurn) return; // the AI is playing
    final state = player == Player.x ? gameRef.gameState.xContainers[index] : gameRef.gameState.oContainers[index];
    
    if (!state.isUsed && gameRef.gameState.currentPlayer == player) {
      SoundManager.instance.playPieceSelection(player == Player.x);
      
      final containers = player == Player.x ? gameRef.gameState.xContainers : gameRef.gameState.oContainers;
      containers.forEach((c) => c.isSelected = false);
      
      gameRef.gameState.selectContainer(index);
    }
  }

  void disappear() {
    if (isDisappearing) return;
    isDisappearing = true;
    add(SequenceEffect([
      ScaleEffect.to(Vector2.all(0.0), EffectController(duration: 0.4, curve: Curves.easeIn)),
      RemoveEffect(),
    ]));
  }
}