import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../game/ai_player.dart';
import '../game/game_state.dart';
import '../game/perfect_ai.dart';
import '../models/game_mode.dart';

const int kTurnSeconds = 25;

/// The Hard AI cannot be forced to lose, so a long game against it is a draw
/// after this many moves (both players together, counted after placing).
const int kHardDrawMoves = 30;

enum ArenaSound { select, place, invalid, win }

/// HUD-only data (score, timer, emote). It never decides what is on the board.
class HudState extends ChangeNotifier {
  int scoreX = 0;
  int scoreO = 0;
  int secondsLeft = kTurnSeconds;
  String? emote;
  int emoteCount = 0; // changes on every tap, so a repeat replays
  Timer? _emoteTimer;
  bool pickerOpen = false;

  void togglePicker() {
    pickerOpen = !pickerOpen;
    notifyListeners();
  }

  void resetClock() {
    secondsLeft = kTurnSeconds;
    notifyListeners();
  }

  void tick() {
    if (secondsLeft > 0) secondsLeft--;
    notifyListeners();
  }

  void addWin(Player winner) {
    winner == Player.x ? scoreX++ : scoreO++;
    notifyListeners();
  }

  void showEmote(String text, {Duration duration = const Duration(seconds: 2)}) {
    emote = text;
    emoteCount++;
    pickerOpen = false;
    _emoteTimer?.cancel();
    _emoteTimer = Timer(duration, () {
      emote = null;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _emoteTimer?.cancel();
    super.dispose();
  }
}

/// Connects the rules (GameState) with the turn clock and the AI.
class ArenaController {
  ArenaController(this.mode, {this.onSound, this.onRoundEnd})
      : board = GameState(gameMode: mode) {
    board.addListener(_onBoardChanged);
    _startTurn();
  }

  final GameMode mode;
  final GameState board;
  final HudState hud = HudState();
  final void Function(ArenaSound sound, Player player)? onSound;
  final void Function(Player? winner)? onRoundEnd; // null is a draw

  final Random _random = Random();
  Timer? _clock;
  Timer? _aiTimer;
  String _turnKey = '';
  bool _paused = false;
  bool _roundScored = false;
  int moves = 0; // movement-phase moves this round

  bool get isOver => board.phase == GamePhase.gameOver;
  bool get canHumanPlay => !isOver && !board.isAiTurn;

  List<ContainerState> _trayOf(Player p) =>
      p == Player.x ? board.xContainers : board.oContainers;

  int piecesLeft(Player p) => _trayOf(p).where((c) => !c.isUsed).length;

  bool get hasTraySelection =>
      _trayOf(board.currentPlayer).any((c) => c.isSelected);

  void tapTray(Player player, int index) {
    if (!canHumanPlay ||
        board.phase != GamePhase.placement ||
        player != board.currentPlayer ||
        _trayOf(player)[index].isUsed) {
      return;
    }
    onSound?.call(ArenaSound.select, player);
    board.selectContainer(index);
  }

  void tapCell(int row, int col) {
    if (!canHumanPlay) return;
    final player = board.currentPlayer;
    final cell = board.board[row][col];

    if (board.phase == GamePhase.placement) {
      if (!cell.isEmpty || !hasTraySelection) {
        onSound?.call(ArenaSound.invalid, player);
        return;
      }
      onSound?.call(ArenaSound.place, player);
      board.placePiece(row, col);
    } else if (cell.player == player) {
      onSound?.call(ArenaSound.select, player);
      board.selectPiece(row, col);
    } else if (board.canMoveTo(row, col)) {
      onSound?.call(ArenaSound.place, player);
      _move(row, col);
    } else {
      onSound?.call(ArenaSound.invalid, player);
    }
  }

  void rematch() {
    _roundScored = false;
    _turnKey = '';
    moves = 0;
    board.reset(); // notifies, which restarts the clock
  }

  void pause() {
    _paused = true;
    _clock?.cancel();
    _aiTimer?.cancel();
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    if (isOver) return;
    _runClock();
    if (board.isAiTurn) _scheduleAi();
  }

  void _onBoardChanged() {
    if (isOver) {
      _clock?.cancel();
      _aiTimer?.cancel();
      final winner = board.currentWinner;
      if (!_roundScored) {
        _roundScored = true;
        if (winner != null) {
          hud.addWin(winner);
          onSound?.call(ArenaSound.win, winner);
        }
        onRoundEnd?.call(winner);
      }
      return;
    }
    _startTurn();
  }

  /// Restarts the clock only when the turn really changes, not on selection.
  void _startTurn() {
    final cells =
        board.board.expand((r) => r).map((c) => c.player?.name ?? '-').join();
    final key = '${board.currentPlayer.name}:${board.phase.name}:$cells';
    if (key == _turnKey) return;
    _turnKey = key;
    _clock?.cancel();
    _aiTimer?.cancel();
    hud.resetClock();
    if (_paused) return;
    _runClock();
    if (board.isAiTurn) _scheduleAi();
  }

  void _runClock() {
    _clock?.cancel();
    _clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      hud.tick();
      if (hud.secondsLeft == 0) {
        timer.cancel();
        if (canHumanPlay) _playRandomMove();
      }
    });
  }

  void _scheduleAi() {
    _aiTimer?.cancel();
    _aiTimer = Timer(const Duration(milliseconds: 600), () {
      final ai = board.aiPlayer!;
      final move = mode == GameMode.aiHard
          ? PerfectAi.instance.bestMove(_cells(), 2, _random)
          : ai.getEasyMove(board);
      if (move == null) return;
      _select(move);
      _aiTimer =
          Timer(const Duration(milliseconds: 400), () => _finish(move));
    });
  }

  /// Time ran out: play a random legal move so the game keeps going.
  void _playRandomMove() {
    final moves = <Move>[];
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (board.phase == GamePhase.placement) {
          if (board.board[r][c].isEmpty) moves.add(Move(r, c));
        } else if (board.board[r][c].player == board.currentPlayer) {
          for (int tr = 0; tr < 3; tr++) {
            for (int tc = 0; tc < 3; tc++) {
              if (board.board[tr][tc].isEmpty &&
                  (tr - r).abs() <= 1 &&
                  (tc - c).abs() <= 1) {
                moves.add(Move(tr, tc, fromRow: r, fromCol: c));
              }
            }
          }
        }
      }
    }
    if (moves.isEmpty) return;
    final move = moves[_random.nextInt(moves.length)];
    _select(move);
    _finish(move);
  }

  void _select(Move move) {
    if (board.phase == GamePhase.placement) {
      board.selectContainer(
          _trayOf(board.currentPlayer).indexWhere((c) => !c.isUsed));
    } else {
      board.selectPiece(move.fromRow!, move.fromCol!);
    }
  }

  void _finish(Move move) {
    onSound?.call(ArenaSound.place, board.currentPlayer);
    board.phase == GamePhase.placement
        ? board.placePiece(move.row, move.col)
        : _move(move.row, move.col);
  }

  List<int> _cells() => [
        for (final row in board.board)
          for (final c in row)
            c.player == null ? 0 : (c.player == Player.x ? 1 : 2)
      ];

  void _move(int row, int col) {
    if (!board.movePiece(row, col)) return;
    moves++;
    if (!isOver && mode == GameMode.aiHard && moves >= kHardDrawMoves) {
      board.declareDraw();
    }
  }

  void dispose() {
    _clock?.cancel();
    _aiTimer?.cancel();
    board.removeListener(_onBoardChanged);
    board.dispose();
    hud.dispose();
  }
}
