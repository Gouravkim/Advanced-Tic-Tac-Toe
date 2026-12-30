import 'dart:math';

import 'package:advanced_tic_tac_toe/game/perfect_ai.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the empty board is a draw with perfect play', () {
    expect(PerfectAi.instance.resultFor(List.filled(9, 0), 1), 0);
  });

  test('takes an immediate win', () {
    final move = PerfectAi.instance.bestMove([2, 2, 0, 1, 1, 0, 1, 0, 0], 2)!;
    expect([move.row, move.col], [0, 2]);
  });

  test('never loses to random play', () {
    final random = Random(1);
    for (var game = 0; game < 300; game++) {
      final cells = List.filled(9, 0);
      var turn = 1; // the random player starts, as in the app
      for (var ply = 0; ply < 36; ply++) {
        final move = turn == 2
            ? PerfectAi.instance.bestMove(cells, 2, random)!
            : _randomMove(cells, random);
        if (move.fromRow != null) {
          cells[move.fromRow! * 3 + move.fromCol!] = 0;
        }
        cells[move.row * 3 + move.col] = turn;
        const lines = [
          [0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6],
          [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6],
        ];
        if (lines.any((l) => l.every((i) => cells[i] == turn))) {
          expect(turn, 2, reason: 'the AI lost game $game');
          break;
        }
        turn = 3 - turn;
      }
    }
  });
}

dynamic _randomMove(List<int> cells, Random random) {
  final moves = [];
  final placing = cells.where((c) => c == 1).length < 3;
  for (var from = 0; from < 9; from++) {
    if (placing) {
      if (cells[from] == 0) moves.add(_M(from ~/ 3, from % 3));
    } else if (cells[from] == 1) {
      for (var to = 0; to < 9; to++) {
        if (cells[to] == 0 &&
            (to ~/ 3 - from ~/ 3).abs() <= 1 &&
            (to % 3 - from % 3).abs() <= 1) {
          moves.add(_M(to ~/ 3, to % 3, from ~/ 3, from % 3));
        }
      }
    }
  }
  return moves[random.nextInt(moves.length)];
}

class _M {
  _M(this.row, this.col, [this.fromRow, this.fromCol]);
  final int row;
  final int col;
  final int? fromRow;
  final int? fromCol;
}
