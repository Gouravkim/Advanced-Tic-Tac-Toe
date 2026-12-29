import 'dart:math';
import 'game_state.dart';

class AIPlayer {
  final Player aiPlayer;
  final Player humanPlayer;
  final Random _random = Random();

  AIPlayer(this.aiPlayer, this.humanPlayer);

  Move? getEasyMove(GameState state) {
    final validMoves = _getAllValidMoves(state);
    if (validMoves.isEmpty) return null;
    return validMoves[_random.nextInt(validMoves.length)];
  }

  Move? getHardMove(GameState state) {
    if (state.phase == GamePhase.placement) {
      return _getBestPlacementMove(state);
    } else {
      return _getBestMovementMove(state);
    }
  }

  Move? _getBestPlacementMove(GameState state) {
    int bestScore = -1000;
    Move? bestMove;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        if (state.board[row][col].isEmpty) {
          state.board[row][col].player = aiPlayer;
          int score = _minimax(state, 0, false, -1000, 1000);
          state.board[row][col].player = null;

          if (score > bestScore) {
            bestScore = score;
            bestMove = Move(row, col);
          }
        }
      }
    }
    return bestMove;
  }

  Move? _getBestMovementMove(GameState state) {
    int bestScore = -1000;
    Move? bestMove;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        if (state.board[row][col].player == aiPlayer) {
          for (int toRow = 0; toRow < 3; toRow++) {
            for (int toCol = 0; toCol < 3; toCol++) {
              if (_isValidMove(row, col, toRow, toCol, state)) {
                state.board[toRow][toCol].player = aiPlayer;
                state.board[row][col].player = null;
                
                int score = _minimax(state, 0, false, -1000, 1000);
                
                state.board[row][col].player = aiPlayer;
                state.board[toRow][toCol].player = null;

                if (score > bestScore) {
                  bestScore = score;
                  bestMove = Move(toRow, toCol, fromRow: row, fromCol: col);
                }
              }
            }
          }
        }
      }
    }
    return bestMove;
  }

  int _minimax(GameState state, int depth, bool isMaximizing, int alpha, int beta) {
    if (state.checkWin()) {
      return isMaximizing ? -100 + depth : 100 - depth;
    }
    if (depth >= 6) return 0; 

    if (isMaximizing) {
      int maxScore = -1000;
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          if (state.board[row][col].isEmpty) {
            state.board[row][col].player = aiPlayer;
            int score = _minimax(state, depth + 1, false, alpha, beta);
            state.board[row][col].player = null;
            maxScore = max(maxScore, score);
            alpha = max(alpha, score);
            if (beta <= alpha) break;
          }
        }
      }
      return maxScore;
    } else {
      int minScore = 1000;
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          if (state.board[row][col].isEmpty) {
            state.board[row][col].player = humanPlayer;
            int score = _minimax(state, depth + 1, true, alpha, beta);
            state.board[row][col].player = null;
            minScore = min(minScore, score);
            beta = min(beta, score);
            if (beta <= alpha) break;
          }
        }
      }
      return minScore;
    }
  }

  bool _isValidMove(int fromRow, int fromCol, int toRow, int toCol, GameState state) {
    int rowDiff = (toRow - fromRow).abs();
    int colDiff = (toCol - fromCol).abs();
    return rowDiff <= 1 && colDiff <= 1 && 
           !(rowDiff == 0 && colDiff == 0) && 
           state.board[toRow][toCol].isEmpty;
  }

  List<Move> _getAllValidMoves(GameState state) {
    List<Move> moves = [];
    if (state.phase == GamePhase.placement) {
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          if (state.board[row][col].isEmpty) {
            moves.add(Move(row, col));
          }
        }
      }
    } else {
      for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 3; col++) {
          if (state.board[row][col].player == aiPlayer) {
            for (int toRow = 0; toRow < 3; toRow++) {
              for (int toCol = 0; toCol < 3; toCol++) {
                if (_isValidMove(row, col, toRow, toCol, state)) {
                  moves.add(Move(toRow, toCol, fromRow: row, fromCol: col));
                }
              }
            }
          }
        }
      }
    }
    return moves;
  }
}

class Move {
  final int row;
  final int col;
  final int? fromRow;
  final int? fromCol;

  Move(this.row, this.col, {this.fromRow, this.fromCol});
}