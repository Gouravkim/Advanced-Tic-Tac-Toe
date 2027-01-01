import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../models/rewards.dart';
import '../models/pieces.dart';
import 'piece_pair.dart';
import 'hero_art.dart';
import '../models/seasons.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import 'royal_fx.dart';
import 'toast.dart';

class RewardArt extends StatelessWidget {
  const RewardArt(
      {super.key,
      required this.reward,
      required this.size,
      this.animated = false});

  final Reward reward;
  final double size;
  final bool animated; // emotes only

  @override
  Widget build(BuildContext context) => switch (reward.type) {
        RewardType.coins => _image('coins'),
        RewardType.gems => _image('gems'),
        RewardType.chest => _image('chest'),
        RewardType.emote => EmoteArt(
            emote: emoteById(reward.id), size: size, animated: animated),
        RewardType.hero => HeroArt(
            champion: championById(reward.id), size: size, animated: animated),
        RewardType.banner =>
          BannerAvatar(banner: bannerById(reward.id), size: size),
        RewardType.piece => PiecePair(set: setById(reward.id), size: size),
      };

  Widget _image(String name) => Image.asset('assets/images/store/$name.webp',
      width: size, height: size, fit: BoxFit.contain);
}

/// Perspective turn used for all the 3D card effects.
Matrix4 tilt3d({double x = 0, double y = 0}) => Matrix4.identity()
  ..setEntry(3, 2, 0.0015)
  ..rotateX(x)
  ..rotateY(y);

/// Shows a claimed reward spinning in as a 3D card.
Future<void> showReward(BuildContext context, Reward reward) =>
    showRoyalDialog<void>(context, (_) => _Reveal(reward: reward));

/// Announces a new level, once, with a button to claim its reward.
Future<void> showLevelUp(BuildContext context) async {
  final service = context.read<GameStateService>();
  if (!service.hasNewLevel) return;
  service.markLevelSeen();
  final level = service.profile.level;
  SoundManager.instance.playConfetti();
  final claim = await showRoyalDialog<bool>(
    context,
    (context) => Center(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: 290,
          padding: const EdgeInsets.all(20),
          decoration: goldFramed(kRoyal, radius: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LEVEL UP!', style: arenaText(36, color: kGold)),
              if (level > 1 && level == seasonOf(level).firstLevel)
                Text(
                    'SEASON ${seasonOf(level).number}: '
                    '${seasonOf(level).name.toUpperCase()}',
                    textAlign: TextAlign.center,
                    style: arenaText(16, color: seasonOf(level).accent)),
              const SizedBox(height: 8),
              PopIn(
                order: 3,
                child: Container(
                  width: 110,
                  height: 110,
                  alignment: Alignment.center,
                  decoration: goldFramed(kGoldDark, radius: 55),
                  child: Text('$level', style: arenaText(48)),
                ),
              ),
              const SizedBox(height: 18),
              ArenaButton(
                width: 200,
                height: 52,
                radius: 16,
                color: const Color(0xFF2E7D32),
                onTap: () => Navigator.pop(context, true),
                child: Text('CLAIM REWARD', style: arenaText(20)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('LATER', style: arenaText(15)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (claim != true || !context.mounted) return;
  final ready = service.readyLevels;
  if (ready.isEmpty) return;
  final reward = service.claimLevel(ready.last);
  if (reward != null) await showReward(context, reward);
  final more = service.readyLevels.length + service.readyPieces.length;
  if (context.mounted && more > 0) {
    Toast.show(context, '$more more rewards in the Rewards tab');
  }
}

class _Reveal extends StatefulWidget {
  const _Reveal({required this.reward});

  final Reward reward;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with TickerProviderStateMixin {
  late final bool _chest = widget.reward.type == RewardType.chest;
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _chest ? 2200 : 1100),
  );
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void initState() {
    super.initState();
    if (widget.reward.type == RewardType.emote) {
      EmoteArt.restart(emoteById(widget.reward.id));
      SoundManager.instance.playEmote(widget.reward.id);
    } else if (widget.reward.type == RewardType.hero) {
      final hero = championById(widget.reward.id);
      HeroArt.restart(hero, HeroEmotion.joy);
      SoundManager.instance.playHero(hero.id, HeroEmotion.joy.name);
    } else {
      SoundManager.instance.playWinSound(true);
    }
    _enter.forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    SoundManager.instance.stopEmote();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([_enter, _float]),
            builder: (context, _) => _scene(context),
          ),
        ),
      );

  Widget _scene(BuildContext context) {
    final v = _enter.value;
    // a chest rattles first, then the card spins out of it
    final split = _chest ? 0.5 : 0.0;
    final shaking = v < split;
    final t = shaking ? 0.0 : (v - split) / (1 - split);
    final spin = (1 - Curves.easeOutCubic.transform(t)) * pi * 4;
    final wobble = sin(_float.value * 2 * pi);

    return SizedBox(
      width: 320,
      height: 420,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: _float.value * 2 * pi,
            child: CustomPaint(size: const Size(420, 420), painter: _Rays()),
          ),
          if (shaking)
            Transform(
              alignment: Alignment.center,
              transform: tilt3d(x: sin(v * 50) * 0.25, y: sin(v * 70) * 0.5),
              child:
                  Image.asset('assets/images/store/chest.webp', width: 200),
            )
          else ...[
            Transform(
              alignment: Alignment.center,
              transform: tilt3d(x: wobble * 0.08, y: spin + wobble * 0.18),
              child: Transform.scale(
                scale: 0.3 + 0.7 * Curves.easeOutBack.transform(t),
                child: _card(),
              ),
            ),
            if (widget.reward.type == RewardType.coins || _chest)
              for (var i = 0; i < 12; i++) _coin(i, t),
          ],
          if (t >= 1)
            Positioned(
              bottom: 0,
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
      ),
    );
  }

  Widget _card() => Container(
        width: 220,
        height: 270,
        padding: const EdgeInsets.all(12),
        decoration: goldFramed(kRoyal, radius: 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text('NEW REWARD', style: arenaText(18, color: kGold)),
            RewardArt(reward: widget.reward, size: 140, animated: true),
            Text(
              _chest
                  ? '+$kChestCoins COINS  +$kChestGems DIAMONDS'
                  : widget.reward.title,
              textAlign: TextAlign.center,
              style: arenaText(_chest ? 13 : 17),
            ),
          ],
        ),
      );

  Widget _coin(int i, double t) {
    final angle = i * 2 * pi / 12;
    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(cos(angle) * 190 * t, sin(angle) * 170 * t + 120 * t * t),
        child: Opacity(
          opacity: (1 - t).clamp(0.0, 1.0),
          child: Image.asset('assets/images/store/coins.webp', width: 34),
        ),
      ),
    );
  }
}

class _Rays extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final area = Rect.fromCircle(center: centre, radius: size.width / 2);
    final paint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0x99FFD54F), Color(0x00FFD54F)],
      ).createShader(area);
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(area, i * pi / 6, pi / 14, true, paint);
    }
  }

  @override
  bool shouldRepaint(_Rays oldDelegate) => false;
}
