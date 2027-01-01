import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../arena/arena_style.dart';
import '../game/game_state.dart';
import '../models/cosmetics.dart';
import 'hero_art.dart';
import 'royal_fx.dart';

/// Victory, defeat or draw screen shown at the end of a round.
class ResultOverlay extends StatelessWidget {
  const ResultOverlay({
    super.key,
    required this.winner,
    required this.vsAi,
    required this.coins,
    required this.champion,
    required this.rival,
    required this.confetti,
    required this.onRematch,
    required this.onHome,
  });

  final Player? winner; // null is a draw
  final bool vsAi;
  final int? coins;
  final Champion champion; // plays X
  final Champion rival; // plays O
  final ConfettiController confetti;
  final VoidCallback onRematch;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final lost = vsAi && winner == Player.o;
    final title = winner == null
        ? 'DRAW'
        : lost
            ? 'DEFEAT'
            : vsAi
                ? 'VICTORY!'
                : 'PLAYER ${winner == Player.x ? 'X' : 'O'} WINS!';
    final happy = winner != null && !lost;

    return Positioned.fill(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        builder: (context, t, child) => Opacity(opacity: t, child: child),
        child: ColoredBox(
          color: lost ? const Color(0xE6101018) : const Color(0xF50B1E4D),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (happy) const _Rays(),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 360,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopIn(
                        child: Text(title,
                            textAlign: TextAlign.center,
                            style: arenaText(vsAi ? 52 : 36,
                                color: lost ? const Color(0xFFB8C0D0) : kGold)),
                      ),
                      const SizedBox(height: 12),
                      PopIn(order: 3, child: _picture(lost)),
                      const SizedBox(height: 12),
                      if (vsAi && coins != null)
                        PopIn(order: 6, child: _reward(coins!)),
                      const SizedBox(height: 18),
                      PopIn(
                        order: 8,
                        child: ArenaButton(
                          width: 220,
                          height: 56,
                          radius: 16,
                          color: const Color(0xFF2E7D32),
                          onTap: onRematch,
                          child: Text('PLAY AGAIN', style: arenaText(24)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      PopIn(
                        order: 8,
                        child: ArenaButton(
                          width: 220,
                          height: 48,
                          radius: 16,
                          onTap: onHome,
                          child: Text('BACK TO HOME', style: arenaText(18)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ConfettiWidget(
                confettiController: confetti,
                blastDirectionality: BlastDirectionality.explosive,
                numberOfParticles: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Winners celebrate and losers rage.
  Widget _picture(bool lost) {
    if (winner == null) {
      return HeroArt(champion: champion, size: 220, animated: false);
    }
    if (vsAi) {
      return HeroArt(
          champion: champion,
          emotion: lost ? HeroEmotion.rage : HeroEmotion.joy,
          size: 260);
    }
    Widget side(Champion hero, Player player) => Column(children: [
          HeroArt(
              champion: hero,
              emotion: winner == player ? HeroEmotion.joy : HeroEmotion.rage,
              size: winner == player ? 190 : 150),
          Text(player == Player.x ? 'X' : 'O', style: arenaText(24)),
        ]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [side(champion, Player.x), side(rival, Player.o)],
    );
  }

  Widget _reward(int amount) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
        decoration: goldFramed(kNavy, radius: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/store/coins.webp', height: 34),
            const SizedBox(width: 8),
            Text('+', style: arenaText(26)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: amount.toDouble()),
              duration: const Duration(milliseconds: 1400),
              builder: (context, v, _) =>
                  Text('${v.round()}', style: arenaText(26)),
            ),
          ],
        ),
      );
}

/// Slowly turning light beams behind a winner.
class _Rays extends StatefulWidget {
  const _Rays();

  @override
  State<_Rays> createState() => _RaysState();
}

class _RaysState extends State<_Rays> with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: RotationTransition(
          turns: _anim,
          child: CustomPaint(size: const Size(600, 600), painter: _RayPainter()),
        ),
      );
}

class _RayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x88FFD54F), Color(0x00FFD54F)],
      ).createShader(Rect.fromCircle(center: centre, radius: size.width / 2));
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(Rect.fromCircle(center: centre, radius: size.width / 2),
          i * pi / 6, pi / 14, true, paint);
    }
  }

  @override
  bool shouldRepaint(_RayPainter oldDelegate) => false;
}
