import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import 'royal_fx.dart';

/// Claims the daily gift and plays the chest opening.
Future<void> showChestOpening(BuildContext context) async {
  final service = context.read<GameStateService>();
  if (!service.canClaimGift) return;
  // claim first, so closing the animation early cannot lose the coins
  service.claimGift();
  await showRoyalDialog<void>(context, (context) => const _ChestOpening());
}

class _ChestOpening extends StatefulWidget {
  const _ChestOpening();

  @override
  State<_ChestOpening> createState() => _ChestOpeningState();
}

class _ChestOpeningState extends State<_ChestOpening>
    with SingleTickerProviderStateMixin {
  static const _burstAt = 0.45; // the first part is shaking

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _burst = false;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      if (!_burst && _anim.value >= _burstAt) {
        _burst = true;
        SoundManager.instance.playWinSound(true);
      }
    });
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Center(
          child: AnimatedBuilder(
            animation: _anim,
            builder: (context, _) => _scene(_anim.value),
          ),
        ),
      );

  Widget _scene(double v) {
    final shaking = v < _burstAt;
    final after = shaking ? 0.0 : (v - _burstAt) / (1 - _burstAt);
    final shake = shaking ? sin(v * 90) * 0.16 * (v / _burstAt) : 0.0;
    final pop = shaking ? 1.0 : 1 + 0.35 * sin(min(after * 3, 1) * pi);
    final flash = shaking ? 0.0 : max(0.0, 1 - after * 3);

    return SizedBox(
      width: 320,
      height: 440,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (!shaking)
            Container(
              width: 300,
              height: 300,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                    colors: [Color(0xCCFFE082), Color(0x00FFE082)]),
              ),
            ),
          Transform.rotate(
            angle: shake,
            child: Transform.scale(
              scale: pop,
              child: Image.asset('assets/images/store/chest.webp', width: 210),
            ),
          ),
          if (!shaking)
            for (var i = 0; i < 14; i++) _coin(i, after),
          if (flash > 0)
            IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha((flash * 230).round()),
                ),
              ),
            ),
          if (!shaking) ...[
            Positioned(
              top: 30,
              child: Text('+${(GameStateService.giftCoins * min(after * 1.6, 1)).round()} COINS',
                  style: arenaText(34, color: kGold)),
            ),
            Positioned(
              bottom: 10,
              child: ArenaButton(
                width: 180,
                height: 52,
                radius: 16,
                color: const Color(0xFF2E7D32),
                onTap: () => Navigator.pop(context),
                child: Text('COLLECT', style: arenaText(22)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Coins fly out in a fan and fall back under gravity.
  Widget _coin(int i, double t) {
    final angle = -pi * (0.1 + 0.8 * i / 13);
    final speed = 150.0 + (i % 3) * 45;
    final dx = cos(angle) * speed * t;
    final dy = sin(angle) * speed * 1.6 * t + 260 * t * t;
    return Transform.translate(
      offset: Offset(dx, dy),
      child: Opacity(
        opacity: (1 - t * t).clamp(0.0, 1.0),
        child: Image.asset('assets/images/store/coins.webp', width: 36),
      ),
    );
  }
}
