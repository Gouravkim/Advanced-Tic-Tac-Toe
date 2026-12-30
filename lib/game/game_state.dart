import 'package:flutter/foundation.dart';
import '../models/game_mode.dart';
import 'ai_player.dart';

enum GamePhase { placement, movement, gameOver }

enum Player { x, o }

// Mutable Cell class with player setter
class Cell {
  Player? player;
  
  Cell(this.player);
  
  bool get isEmpty => player == null;
}

// Container state for piece holders
class ContainerState {
  bool isUsed = false;
  bool isSelected = false;
}

class GameState extends ChangeNotifier {
  final GameMode gameMode;
  final List<List<Cell>> board;
  Player currentPlayer;
  GamePhase phase;
  Player? currentWinner;
  final AIPlayer? aiPlayer;
  
  
  
  int placedPieces = 0;
  int? selectedPieceRow;
  int? selectedPieceCol;

  final List<ContainerState> xContainers;
  final List<ContainerState> oContainers;

  GameState({required this.gameMode})
      : board = List.generate(3, (_) => List.generate(3, (_) => Cell(null))),
        currentPlayer = Player.x,
        phase = GamePhase.placement,
        currentWinner = null,
        aiPlayer = (gameMode == GameMode.aiEasy || gameMode == GameMode.aiHard)
            ? AIPlayer(Player.o, Player.x)
            : null,
        xContainers = List.generate(3, (_) => ContainerState()),
        oContainers = List.generate(3, (_) => ContainerState());

  bool get isAiTurn => aiPlayer != null && currentPlayer == Player.o;

  void selectContainer(int index) {
    if (currentPlayer == Player.x) {
      if (index >= 0 && index < xContainers.length) {
        xContainers.forEach((c) => c.isSelected = false);
        xContainers[index].isSelected = true;
        notifyListeners();
      }
    } else {
      if (index >= 0 && index < oContainers.length) {
        oContainers.forEach((c) => c.isSelected = false);
        oContainers[index].isSelected = true;
        notifyListeners();
      }
    }
  }

    void placePiece(int row, int col) {
    if (board[row][col].isEmpty) {
      // CRITICAL: Verify a container is actually selected
      final containers = currentPlayer == Player.x ? xContainers : oContainers;
      final selectedContainer = containers.indexWhere((c) => c.isSelected);
      
      if (selectedContainer == -1) {
        // No container selected - reject placement
        return;
      }
      
      board[row][col].player = currentPlayer;
      placedPieces++;

      if (currentPlayer == Player.x) {
        final container = xContainers.firstWhere((c) => c.isSelected);
        container.isUsed = true;
        container.isSelected = false;
      } else {
        final container = oContainers.firstWhere((c) => c.isSelected);
        container.isUsed = true;
        container.isSelected = false;
      }

      if (checkWin()) {
        phase = GamePhase.gameOver;
        currentWinner = currentPlayer;
        notifyListeners();
        return;
      }

      if (placedPieces == 6) {
        phase = GamePhase.movement;
        currentPlayer = Player.x;
        notifyListeners();
        return;
      }

      currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
      notifyListeners();
    }
  }

  void selectPiece(int row, int col) {
    if (phase == GamePhase.movement && board[row][col].player == currentPlayer) {
      selectedPieceRow = row;
      selectedPieceCol = col;
      notifyListeners();
    }
  }

  // True only if the selected piece can step to (row, col):
  // an empty cell one step away, including diagonals.
  bool canMoveTo(int row, int col) {
    if (phase != GamePhase.movement ||
        selectedPieceRow == null ||
        selectedPieceCol == null ||
        !board[row][col].isEmpty) {
      return false;
    }
    return (row - selectedPieceRow!).abs() <= 1 &&
        (col - selectedPieceCol!).abs() <= 1;
  }

  // Returns false if the move is illegal (nothing changes).
  bool movePiece(int row, int col) {
    if (canMoveTo(row, col)) {
      board[row][col].player = board[selectedPieceRow!][selectedPieceCol!].player;
      board[selectedPieceRow!][selectedPieceCol!].player = null;

      if (checkWin()) {
        phase = GamePhase.gameOver;
        currentWinner = currentPlayer;
        notifyListeners();
        return true;
      }

      selectedPieceRow = null;
      selectedPieceCol = null;
      currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Ends the round with no winner.
  void declareDraw() {
    phase = GamePhase.gameOver;
    currentWinner = null;
    selectedPieceRow = null;
    selectedPieceCol = null;
    notifyListeners();
  }

  // Public checkWin method for AI
  bool checkWin() {
    for (int i = 0; i < 3; i++) {
      // Check rows
      if (board[i][0].player != null &&
          board[i][0].player == board[i][1].player &&
          board[i][0].player == board[i][2].player) {
        return true;
      }
      // Check columns
      if (board[0][i].player != null &&
          board[0][i].player == board[1][i].player &&
          board[0][i].player == board[2][i].player) {
        return true;
      }
    }

    // Check diagonals
    if (board[0][0].player != null &&
        board[0][0].player == board[1][1].player &&
        board[0][0].player == board[2][2].player) {
      return true;
    }

    if (board[0][2].player != null &&
        board[0][2].player == board[1][1].player &&
        board[0][2].player == board[2][0].player) {
      return true;
    }

    return false;
  }

  void reset() {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        board[i][j].player = null;
      }
    }

    currentPlayer = Player.x;
    phase = GamePhase.placement;
    currentWinner = null;
    placedPieces = 0;
    selectedPieceRow = null;
    selectedPieceCol = null;

    xContainers.forEach((c) {
      c.isUsed = false;
      c.isSelected = false;
    });
    oContainers.forEach((c) {
      c.isUsed = false;
      c.isSelected = false;
    });
    
    // Win counters persist - don't reset them
    
    notifyListeners();
  }
}