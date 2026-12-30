import 'package:advanced_tic_tac_toe/game/game_state.dart';
import 'package:advanced_tic_tac_toe/models/game_mode.dart';
import 'package:flutter_test/flutter_test.dart';

// Movement phase with X's piece at (0,0) selected.
GameState setUpState() {
  final s = GameState(gameMode: GameMode.twoPlayer);
  s.phase = GamePhase.movement;
  s.board[0][0].player = Player.x;
  s.selectPiece(0, 0);
  return s;
}

void main() {
  test('adjacent moves are allowed, including diagonal', () {
    for (final to in [[0, 1], [1, 0], [1, 1]]) {
      final s = setUpState();
      expect(s.movePiece(to[0], to[1]), isTrue);
      expect(s.board[to[0]][to[1]].player, Player.x);
      expect(s.board[0][0].isEmpty, isTrue);
      expect(s.currentPlayer, Player.o);
    }
  });

  test('moves two cells away are rejected', () {
    for (final to in [[0, 2], [2, 0], [1, 2], [2, 1], [2, 2]]) {
      final s = setUpState();
      expect(s.movePiece(to[0], to[1]), isFalse);
      expect(s.board[0][0].player, Player.x);
      expect(s.board[to[0]][to[1]].isEmpty, isTrue);
      expect(s.currentPlayer, Player.x);
    }
  });

  test('occupied cells are rejected', () {
    final s = setUpState();
    s.board[1][1].player = Player.o;
    expect(s.movePiece(1, 1), isFalse);
    expect(s.board[1][1].player, Player.o);
  });
}
