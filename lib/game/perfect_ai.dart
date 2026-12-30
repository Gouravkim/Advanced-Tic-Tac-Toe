import 'dart:math';

import 'ai_player.dart';

/// Perfect play for the whole game, both placing and moving.
///
/// There are only a few thousand positions, so every one is solved once:
/// it is a win, a loss or a draw for the player whose turn it is.
/// A position is a list of 9 cells (0 empty, 1 X, 2 O) plus that player.
class PerfectAi {
  PerfectAi._() {
    _solve();
  }

  static PerfectAi? _instance;
  static PerfectAi get instance => _instance ??= PerfectAi._();

  static const _lines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6],
    [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6],
  ];

  final Map<int, List<int>> _next = {}; // position -> positions one move later
  final Map<int, int> _result = {}; // +1 win, -1 loss; missing means draw
  final Map<int, int> _plies = {}; // moves until that win or loss

  static int _key(List<int> cells, int turn) {
    var key = turn - 1;
    for (final c in cells) {
      key = key * 3 + c;
    }
    return key;
  }

  static List<int> _cellsOf(int key) {
    final cells = List.filled(9, 0);
    for (var i = 8; i >= 0; i--) {
      cells[i] = key % 3;
      key ~/= 3;
    }
    return cells;
  }

  static int _turnOf(int key) => key ~/ 19683 + 1;

  static bool _hasLine(List<int> cells, int player) =>
      _lines.any((l) => l.every((i) => cells[i] == player));

  static List<Move> _movesFor(List<int> cells, int turn) {
    final moves = <Move>[];
    final placing = cells.where((c) => c == turn).length < 3;
    for (var from = 0; from < 9; from++) {
      if (placing) {
        if (cells[from] == 0) moves.add(Move(from ~/ 3, from % 3));
        continue;
      }
      if (cells[from] != turn) continue;
      for (var to = 0; to < 9; to++) {
        if (cells[to] == 0 &&
            (to ~/ 3 - from ~/ 3).abs() <= 1 &&
            (to % 3 - from % 3).abs() <= 1) {
          moves.add(
              Move(to ~/ 3, to % 3, fromRow: from ~/ 3, fromCol: from % 3));
        }
      }
    }
    return moves;
  }

  static int _apply(List<int> cells, int turn, Move move) {
    final after = List<int>.of(cells);
    if (move.fromRow != null) after[move.fromRow! * 3 + move.fromCol!] = 0;
    after[move.row * 3 + move.col] = turn;
    return _key(after, 3 - turn);
  }

  void _solve() {
    final queue = [_key(List.filled(9, 0), 1)];
    final seen = {queue.first};
    for (var i = 0; i < queue.length; i++) {
      final key = queue[i];
      final cells = _cellsOf(key);
      final turn = _turnOf(key);
      if (_hasLine(cells, 3 - turn)) {
        // the previous player has just won
        _result[key] = -1;
        _plies[key] = 0;
        continue;
      }
      final next = [
        for (final m in _movesFor(cells, turn)) _apply(cells, turn, m)
      ];
      _next[key] = next;
      for (final n in next) {
        if (seen.add(n)) queue.add(n);
      }
    }

    // Work outwards from finished games, shortest first.
    var changed = true;
    for (var depth = 1; changed || depth < 3; depth++) {
      changed = false;
      for (final entry in _next.entries) {
        if (_result.containsKey(entry.key) || entry.value.isEmpty) continue;
        final canWin = entry.value
            .any((n) => _result[n] == -1 && _plies[n] == depth - 1);
        final mustLose = entry.value
            .every((n) => _result[n] == 1 && _plies[n]! < depth);
        if (canWin || mustLose) {
          _result[entry.key] = canWin ? 1 : -1;
          _plies[entry.key] = depth;
          changed = true;
        }
      }
    }
  }

  /// +1 if [turn] can force a win, -1 if they will lose, 0 for a draw.
  int resultFor(List<int> cells, int turn) => _result[_key(cells, turn)] ?? 0;

  /// The best move: win as fast as possible, otherwise hold the draw
  /// (preferring replies where the opponent can go wrong), otherwise
  /// lose as slowly as possible.
  Move? bestMove(List<int> cells, int turn, [Random? random]) {
    final rng = random ?? Random();
    Move? best;
    var bestScore = double.negativeInfinity;
    for (final move in _movesFor(cells, turn)) {
      final after = _apply(cells, turn, move);
      final result = _result[after] ?? 0;
      double score;
      if (result == -1) {
        score = 1000.0 - _plies[after]!;
      } else if (result == 1) {
        score = -1000.0 + _plies[after]!;
      } else {
        final replies = _next[after] ?? const <int>[];
        final mistakes = replies.where((n) => _result[n] == 1).length;
        score = replies.isEmpty ? 0 : mistakes / replies.length * 10;
      }
      score += rng.nextDouble() * 0.01; // vary between equal moves
      if (score > bestScore) {
        bestScore = score;
        best = move;
      }
    }
    return best;
  }
}
