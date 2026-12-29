import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/game_state.dart';
import '../game/game.dart';

class CellComponent extends PositionComponent with TapCallbacks {
  final int row;
  final int col;
  final AdvancedTicTacToeGame gameRef;

  CellComponent(this.row, this.col, this.gameRef);

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(16));
    
    // 1. 3D Base (Deep Space Blue - darker shadow)
    final baseRect = Rect.fromLTWH(0, 8, size.x, size.y);
    final baseRrect = RRect.fromRectAndRadius(baseRect, const Radius.circular(16));
    canvas.drawRRect(baseRrect, Paint()..color = const Color(0xFF062233)); 

    // 2. Top Face (Pale Sky - your board color)
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFFBFD7EA)); 

    // 3. Inner Border (Subtle white highlight)
    canvas.drawRRect(
      rrect.deflate(2),
      Paint()
        ..color = Colors.white.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    // 4. Outer Border (Deep space blue outline)
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFF0B3954)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    // Valid Move Highlight (Vibrant Coral star on pale sky)
    if (gameRef.gameState.phase == GamePhase.movement &&
        gameRef.gameState.selectedPieceRow != null &&
        gameRef.gameState.board[row][col].isEmpty) {
      
      int rDiff = (row - gameRef.gameState.selectedPieceRow!).abs();
      int cDiff = (col - gameRef.gameState.selectedPieceCol!).abs();
      
      if (rDiff <= 1 && cDiff <= 1) {
        canvas.drawRRect(
          rrect,
          Paint()..color = const Color(0xFFFF6663).withOpacity(0.25),
        );
        
        final textPainter = TextPainter(
          text: const TextSpan(
            text: '⭐', 
            style: TextStyle(fontSize: 32, color: Color(0xFFFF6663)),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(size.x/2 - textPainter.width/2, size.y/2 - textPainter.height/2));
      }
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    HapticFeedback.lightImpact(); 
    
    if (gameRef.gameState.phase == GamePhase.placement) {
      gameRef.gameState.placePiece(row, col);
    } else if (gameRef.gameState.phase == GamePhase.movement) {
      if (gameRef.gameState.board[row][col].isEmpty) {
        gameRef.gameState.movePiece(row, col);
      } else {
        gameRef.gameState.selectPiece(row, col);
      }
    }
  }
}