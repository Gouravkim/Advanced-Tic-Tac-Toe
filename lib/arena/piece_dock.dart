import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../models/pieces.dart';
import '../services/game_state_service.dart';
import 'arena_controller.dart';
import 'arena_style.dart';

/// Wooden tray: O pieces on the left, X pieces on the right.
class PieceDock extends StatelessWidget {
  const PieceDock({super.key, required this.game});

  final ArenaController game;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 390,
      height: 112,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            left: 4,
            right: 4,
            top: 50,
            height: 62,
            child: Image.asset('assets/images/ui/tray.webp', fit: BoxFit.fill),
          ),
          Positioned(
            left: 6,
            top: 4,
            child: Row(children: [
              for (int i = 0; i < 3; i++) _pedestal(context, Player.o, i),
              const SizedBox(width: 18),
              for (int i = 0; i < 3; i++) _pedestal(context, Player.x, i),
            ]),
          ),
          Positioned(
            top: 76,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
              decoration: goldFramed(const Color(0xFF4E2F17), radius: 10),
              child: Text(
                'PIECES LEFT:  O ${game.piecesLeft(Player.o)}/3   '
                'X ${game.piecesLeft(Player.x)}/3',
                style: arenaText(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pedestal(BuildContext context, Player player, int index) {
    final profile = context.watch<GameStateService>().profile;
    final skin = setById(profile.pieceSet);
    final tray =
        player == Player.x ? game.board.xContainers : game.board.oContainers;
    final state = tray[index];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => game.tapTray(player, index),
      child: AnimatedScale(
        scale: state.isSelected ? 1.18 : 1,
        duration: const Duration(milliseconds: 150),
        child: Container(
          width: 60,
          height: 72,
          decoration: state.isSelected
              ? const BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0xCCFFE082), blurRadius: 16)
                  ],
                )
              : null,
          // a used piece is on the board, so its place in the tray stays empty
          child: Opacity(
            opacity: state.isUsed ? 0.12 : 1,
            child: Transform.scale(
              scale: skin.trayScale, // the art has transparent margins
              child: Image.asset(skin.baseArt(isX: player == Player.x),
                  cacheWidth: 256),
            ),
          ),
        ),
      ),
    );
  }
}

/// Emotes, rematch button and XP bar.
class ActionBar extends StatelessWidget {
  const ActionBar({
    super.key,
    required this.game,
    required this.xp,
    required this.onRematch,
  });

  final ArenaController game;
  final int xp;
  final VoidCallback onRematch;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 390,
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: goldFramed(kNavy, radius: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ArenaButton(
            width: 58,
            height: 40,
            radius: 10,
            onTap: () => game.hud.showEmote('GLHF!'),
            child: Text('GLHF!', style: arenaText(14)),
          ),
          ArenaButton(
            width: 46,
            height: 40,
            radius: 10,
            onTap: game.hud.togglePicker,
            child: const Icon(Icons.emoji_emotions, color: Colors.white, size: 22),
          ),
          ArenaButton(
            width: 140,
            height: 48,
            radius: 14,
            color: kGoldDark,
            onTap: onRematch,
            child: Text(game.isOver ? 'PLAY AGAIN' : 'REMATCH',
                style: arenaText(20)),
          ),
          SizedBox(
            width: 104,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('LV ${1 + xp ~/ 100}', style: arenaText(13)),
                    const Icon(Icons.emoji_events, color: kGold, size: 22),
                  ],
                ),
                const SizedBox(height: 3),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: (xp % 100) / 100,
                    minHeight: 10,
                    color: kGold,
                    backgroundColor: Colors.black45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
