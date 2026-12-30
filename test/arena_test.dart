import 'package:advanced_tic_tac_toe/arena/arena_controller.dart';
import 'package:advanced_tic_tac_toe/game/game_state.dart';
import 'package:advanced_tic_tac_toe/models/game_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void place(ArenaController g, int tray, int row, int col) {
  g.tapTray(g.board.currentPlayer, tray);
  g.tapCell(row, col);
}

void main() {
  testWidgets('tray count always matches the board', (tester) async {
    final g = ArenaController(GameMode.twoPlayer);
    expect(g.piecesLeft(Player.x), 3);
    place(g, 0, 0, 0);
    expect(g.piecesLeft(Player.x), 2);
    expect(g.piecesLeft(Player.o), 3);
    g.dispose();
  });

  testWidgets('a win scores once and rematch keeps the score', (tester) async {
    final g = ArenaController(GameMode.twoPlayer);
    place(g, 0, 0, 0);
    place(g, 0, 1, 0);
    place(g, 1, 0, 1);
    place(g, 1, 1, 1);
    place(g, 2, 0, 2);
    expect(g.isOver, isTrue);
    expect(g.hud.scoreX, 1);
    g.rematch();
    expect(g.isOver, isFalse);
    expect(g.hud.scoreX, 1);
    expect(g.piecesLeft(Player.x), 3);
    g.dispose();
  });

  testWidgets('time out plays one legal move', (tester) async {
    final g = ArenaController(GameMode.twoPlayer);
    await tester.pump(const Duration(seconds: kTurnSeconds));
    expect(g.piecesLeft(Player.x), 2);
    expect(g.board.currentPlayer, Player.o);
    expect(g.hud.secondsLeft, kTurnSeconds);
    g.dispose();
  });

  testWidgets('AI answers and input is blocked on its turn', (tester) async {
    final g = ArenaController(GameMode.aiEasy);
    place(g, 0, 0, 0);
    g.tapTray(Player.o, 0);
    g.tapCell(1, 1);
    expect(g.board.board[1][1].isEmpty, isTrue);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(g.piecesLeft(Player.o), 2);
    expect(g.board.currentPlayer, Player.x);
    g.dispose();
  });
}
