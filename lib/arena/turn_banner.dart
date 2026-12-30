import 'package:flutter/material.dart';

import '../game/game_state.dart';
import 'arena_controller.dart';
import 'arena_style.dart';

/// Ribbon, avatar badges, score bar and turn timer. Size: 390 x 202.
class ArenaBanner extends StatelessWidget {
  const ArenaBanner({super.key, required this.game});

  final ArenaController game;

  @override
  Widget build(BuildContext context) {
    final board = game.board;
    final name = board.currentPlayer == Player.x ? 'X' : 'O';
    final moving = board.phase == GamePhase.movement;
    String top;
    if (board.aiPlayer == null) {
      top = moving ? 'MOVE A PIECE' : 'PLACE A PIECE';
    } else if (board.isAiTurn) {
      top = 'AI IS THINKING';
    } else {
      top = moving ? 'YOUR TURN - MOVE' : 'YOUR TURN';
    }
    String main = "PLAYER $name'S TURN";
    if (game.isOver) {
      top = 'ROUND OVER';
      main = switch (board.currentWinner) {
        Player.x => 'PLAYER X WINS!',
        Player.o => 'PLAYER O WINS!',
        null => 'DRAW!',
      };
    }
    final low = game.hud.secondsLeft <= 5 && !game.isOver;

    return SizedBox(
      width: 390,
      height: 202,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/game/turn_banner.png',
                fit: BoxFit.fill, cacheWidth: 1024),
          ),
          Positioned(
            left: 70,
            right: 70,
            top: 54,
            child: Column(
              children: [
                Text(top, style: arenaText(15, color: const Color(0xFFBFE6FF))),
                const SizedBox(height: 2),
                FittedBox(
                  child: Text(main, style: arenaText(27, color: kGold)),
                ),
              ],
            ),
          ),
          Positioned(
              left: 16,
              top: 48,
              child: _badge(Icons.person, kRoyal, board.currentPlayer == Player.x)),
          Positioned(
              right: 16,
              top: 48,
              child: _badge(Icons.shield, const Color(0xFFB3263E),
                  board.currentPlayer == Player.o)),
          Positioned(
            left: 125,
            top: 128,
            child: Container(
              width: 140,
              height: 34,
              clipBehavior: Clip.antiAlias,
              decoration: goldFramed(kNavy, radius: 10),
              child: Row(
                children: [
                  _score(game.hud.scoreX, kRoyal),
                  const Icon(Icons.hourglass_bottom, color: kGold, size: 20),
                  _score(game.hud.scoreO, const Color(0xFFB3263E)),
                ],
              ),
            ),
          ),
          Positioned(
            left: 154,
            top: 166,
            child: Container(
              width: 82,
              height: 26,
              decoration: goldFramed(
                  low ? const Color(0xFFD32F2F) : const Color(0xFF6B4423),
                  radius: 13),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text('${game.hud.secondsLeft}s', style: arenaText(15)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _score(int value, Color color) => Expanded(
        child: Container(
          color: color,
          alignment: Alignment.center,
          child: Text('$value', style: arenaText(20)),
        ),
      );

  Widget _badge(IconData icon, Color color, bool active) => AnimatedScale(
        scale: active ? 1.12 : 0.95,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: 46,
          height: 50,
          decoration: goldFramed(color, radius: 12),
          child: Icon(icon, color: kGold, size: 30),
        ),
      );
}
