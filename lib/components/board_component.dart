import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../game/game.dart';
import '../game/game_state.dart';
import '../services/sound_manager.dart';

class BoardComponent extends PositionComponent with TapCallbacks {
  final AdvancedTicTacToeGame gameRef;
  Sprite? _boardSprite;
  bool _loaded = false;

  late double _cellSize;
  late double _gridStartX;
  late double _gridStartY;

  BoardComponent(this.gameRef);

  @override
  Future<void> onLoad() async {
    super.onLoad();
    anchor = Anchor.center;
    try {
      _boardSprite = await Sprite.load('game/game_board.png');
    } catch (e) {
      print('Board image not found.');
    }
    _loaded = true;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    final targetWidth = size.x * 1.10;
    double aspectRatio = 1.25;
    if (_boardSprite != null) {
      try { aspectRatio = _boardSprite!.image.height / _boardSprite!.image.width; } catch (e) {}
    }
    final targetHeight = targetWidth * aspectRatio;
    this.size = Vector2(targetWidth, targetHeight);
    position = Vector2(size.x / 2, size.y * 0.46);

    _cellSize = targetWidth * 0.163;
    _gridStartX = targetWidth * 0.250;
    _gridStartY = targetHeight * 0.098;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_loaded && _boardSprite != null) {
      _boardSprite!.render(canvas, size: size);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (gameRef.gameState.isAiTurn) return; // the AI is playing
    final touchPos = event.localPosition;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final cellX = _gridStartX + (c * _cellSize);
        final cellY = _gridStartY + (r * _cellSize);
        final cellRect = Rect.fromLTWH(cellX, cellY, _cellSize, _cellSize);
        if (cellRect.contains(Offset(touchPos.x, touchPos.y))) {
          _handleCellTap(r, c);
          return;
        }
      }
    }
  }

  void _handleCellTap(int row, int col) {
    if (gameRef.gameState.phase == GamePhase.placement) {
      final currentPlayer = gameRef.gameState.currentPlayer;
      final containers = currentPlayer == Player.x ? gameRef.gameState.xContainers : gameRef.gameState.oContainers;
      final hasSelectedContainer = containers.any((c) => c.isSelected);
      
      if (hasSelectedContainer) {
        SoundManager.instance.playPiecePlacement(currentPlayer == Player.x);
        gameRef.gameState.placePiece(row, col);
      } else {
        SoundManager.instance.playInvalidMove();
      }
    } else if (gameRef.gameState.phase == GamePhase.movement) {
      if (gameRef.gameState.board[row][col].isEmpty) {
        if (!gameRef.gameState.movePiece(row, col)) {
          SoundManager.instance.playInvalidMove();
        }
      } else {
        gameRef.gameState.selectPiece(row, col);
      }
    }
  }

  Vector2 getCellCenter(int row, int col) {
    final x = _gridStartX + (col * _cellSize) + (_cellSize / 2);
    final y = _gridStartY + (row * _cellSize) + (_cellSize / 2);
    return Vector2(x, y);
  }

  double get cellSize => _cellSize;
}