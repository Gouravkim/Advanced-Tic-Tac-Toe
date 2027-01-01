import 'package:flutter/material.dart';

import '../arena/arena_style.dart';
import '../models/cosmetics.dart';

/// A hero, either standing still or looping one of their emotions.
class HeroArt extends StatelessWidget {
  const HeroArt(
      {super.key,
      required this.champion,
      required this.size,
      this.emotion = HeroEmotion.joy,
      this.animated = true});

  final Champion champion;
  final double size;
  final HeroEmotion emotion;
  final bool animated;

  /// Forgets the cached animation so the next one starts at its first frame,
  /// in step with the voice.
  static void restart(Champion champion, HeroEmotion emotion) =>
      AssetImage(champion.anim(emotion)).evict();

  @override
  Widget build(BuildContext context) => Image.asset(
        animated ? champion.anim(emotion) : champion.art,
        width: size,
        height: size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => SizedBox(
          width: size,
          height: size,
          child: Icon(Icons.shield, color: kGold, size: size * 0.5),
        ),
      );
}
