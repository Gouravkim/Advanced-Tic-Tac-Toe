import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_state.dart';
import '../models/game_mode.dart';
import 'ai_player.dart' show AIPlayer, Move;
import '../components/board_component.dart';
import '../components/piece_component.dart';
import '../components/container_component.dart';
import '../components/background_component.dart';
import '../components/star_component.dart';

class AdvancedTicTacToeGame extends FlameGame {
  final GameState gameState;
  final GameMode gameMode;

  AdvancedTicTacToeGame({
    this.gameMode = GameMode.twoPlayer,
  }) : gameState = GameState(gameMode: gameMode) {
    gameState.addListener(_onStateChanged);
  }

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    _buildUI();
  }

       void _buildUI() {
    final screenSize = size;

    // Board setup
    final boardWidth = screenSize.x * 1.10;
    final boardHeight = boardWidth * 1.25;
    final boardCenterY = screenSize.y * 0.46; // Moved UP from 0.49

    final board = BoardComponent(this)
      ..position = Vector2(screenSize.x / 2, boardCenterY)
      ..size = Vector2(boardWidth, boardHeight);
    add(board);

    // Container setup
    final containerSize = boardWidth * 0.22;
    final containerSpacing = boardWidth * 0.30;
    final startX = (screenSize.x / 2) - containerSpacing;

    // O containers - moved UP closer to board
    final oContainerY = boardCenterY + (boardHeight / 2) + 40; // Reduced from 75
    for (int i = 0; i < 3; i++) {
      add(ContainerComponent(Player.o, i, this)
        ..position = Vector2(startX + (i * containerSpacing), oContainerY)
        ..size = Vector2.all(containerSize));
    }

    // X containers - moved UP closer to O
    final xContainerY = oContainerY + 75; // Reduced from 100
    for (int i = 0; i < 3; i++) {
      add(ContainerComponent(Player.x, i, this)
        ..position = Vector2(startX + (i * containerSpacing), xContainerY)
        ..size = Vector2.all(containerSize));
    }
  }

      void _onStateChanged() {
    // Clear ALL pieces and stars
    children.whereType<PieceComponent>().toList().forEach((c) => c.removeFromParent());
    children.whereType<StarComponent>().toList().forEach((c) => c.removeFromParent());

    // Handle game reset
    if (gameState.placedPieces == 0 &&
        children.whereType<ContainerComponent>().any((c) => c.isDisappearing)) {
      children.whereType<ContainerComponent>().toList().forEach((c) => c.removeFromParent());
      _buildUI();
      return;
    }

    final boardList = children.whereType<BoardComponent>().toList();
    if (boardList.isEmpty) return;
    final board = boardList.first;

    // Calculate board's top-left in world coordinates
    final boardTopLeft = board.position - board.size / 2;

    // Render ONLY pieces that are actually on the board
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (!gameState.board[r][c].isEmpty) {
          final cellCenter = board.getCellCenter(r, c);
          final worldPosition = boardTopLeft + cellCenter;

          final piece = PieceComponent(gameState.board[r][c].player!)
            ..position = worldPosition
            ..size = Vector2.all(board.cellSize * 0.95)
            ..isOnBoard = true;

          if (gameState.phase == GamePhase.movement &&
              gameState.selectedPieceRow == r &&
              gameState.selectedPieceCol == c) {
            piece.isSelected = true;
          }
          add(piece);
        }
      }
    }

    // Show valid moves
    if (gameState.phase == GamePhase.movement &&
        gameState.selectedPieceRow != null) {
      _showValidMoves(board, boardTopLeft);
    }

    // Handle container disappearance
    for (final container in children.whereType<ContainerComponent>()) {
      final state = container.player == Player.x
          ? gameState.xContainers[container.index]
          : gameState.oContainers[container.index];

      if (state.isUsed && !container.isDisappearing) {
        container.disappear();
      }
    }

    // AI turn
    if (gameState.phase != GamePhase.gameOver && gameState.isAiTurn) {
      _makeAiMove();
    }

    // Win effect
    if (gameState.phase == GamePhase.gameOver &&
        gameState.currentWinner != null) {
      _showWinEffect();
    }
  }
  
  void _showValidMoves(BoardComponent board, Vector2 boardTopLeft) {
    final selectedRow = gameState.selectedPieceRow!;
    final selectedCol = gameState.selectedPieceCol!;

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;

        final newRow = selectedRow + dr;
        final newCol = selectedCol + dc;

        if (newRow >= 0 && newRow < 3 && newCol >= 0 && newCol < 3) {
          if (gameState.board[newRow][newCol].isEmpty) {
            final cellCenter = board.getCellCenter(newRow, newCol);
            final worldPosition = boardTopLeft + cellCenter;

            final star = StarComponent()
              ..position = worldPosition
              ..size = Vector2.all(board.cellSize * 0.5);
            add(star);
          }
        }
      }
    }
  }

  void _showWinEffect() {
    HapticFeedback.heavyImpact();
  }

  void _makeAiMove() {
    Future.delayed(const Duration(milliseconds: 600), () {
      if (gameState.phase == GamePhase.gameOver || !gameState.isAiTurn) return;

      Move? aiMove;
      if (gameState.gameMode == GameMode.aiEasy) {
        aiMove = gameState.aiPlayer!.getEasyMove(gameState);
      } else if (gameState.gameMode == GameMode.aiHard) {
        aiMove = gameState.aiPlayer!.getHardMove(gameState);
      }

      if (aiMove != null) {
        if (gameState.phase == GamePhase.placement) {
          int containerIndex =
              gameState.oContainers.indexWhere((c) => !c.isUsed);
          if (containerIndex != -1) {
            gameState.selectContainer(containerIndex);
            Future.delayed(const Duration(milliseconds: 400), () {
              if (gameState.phase != GamePhase.gameOver && gameState.isAiTurn) {
                gameState.placePiece(aiMove!.row, aiMove!.col);
              }
            });
          }
        } else if (gameState.phase == GamePhase.movement) {
          if (aiMove.fromRow != null && aiMove.fromCol != null) {
            gameState.selectPiece(aiMove.fromRow!, aiMove.fromCol!);
            Future.delayed(const Duration(milliseconds: 400), () {
              if (gameState.phase != GamePhase.gameOver && gameState.isAiTurn) {
                gameState.movePiece(aiMove!.row, aiMove!.col);
              }
            });
          }
        }
      }
    });
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    children.whereType<BoardComponent>().toList().forEach((c) => c.removeFromParent());
    children.whereType<ContainerComponent>().toList().forEach((c) => c.removeFromParent());
    children.whereType<PieceComponent>().toList().forEach((c) => c.removeFromParent());
    children.whereType<StarComponent>().toList().forEach((c) => c.removeFromParent());
    _buildUI();
    _onStateChanged();
  }
}