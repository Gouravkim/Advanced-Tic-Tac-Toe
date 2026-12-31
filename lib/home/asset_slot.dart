import 'package:flutter/material.dart';

import '../models/cosmetics.dart';

/// Shows an image if the file exists, otherwise the fallback.
/// [path] ends in .png; an animated or still .webp of the same name wins.
class AssetSlot extends StatelessWidget {
  const AssetSlot({
    super.key,
    required this.path,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  final String path;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          path.replaceFirst(RegExp(r'\.png$'), '.webp'),
          fit: fit,
          alignment: alignment,
          errorBuilder: (_, __, ___) => Image.asset(
            path,
            fit: fit,
            alignment: alignment,
            errorBuilder: (_, __, ___) => Center(child: fallback),
          ),
        ),
      );
}

class EmoteArt extends StatelessWidget {
  const EmoteArt(
      {super.key, required this.emote, required this.size, this.animated = false});

  final Emote emote;
  final double size;
  final bool animated;

  /// Forgets the cached animation so the next one starts at its first frame,
  /// in step with the sound.
  static void restart(Emote emote) =>
      AssetImage('assets/images/emotes/${emote.id}_anim.webp').evict();

  @override
  Widget build(BuildContext context) => AssetSlot(
        path: 'assets/images/emotes/${emote.id}${animated ? '_anim' : ''}.png',
        width: size,
        height: size,
        fallback: Text(emote.fallback, style: TextStyle(fontSize: size * 0.7)),
      );
}

class BannerAvatar extends StatelessWidget {
  const BannerAvatar({super.key, required this.banner, this.size = 48});

  final BannerStyle banner;
  final double size;

  @override
  Widget build(BuildContext context) => AssetSlot(
        path: 'assets/images/banners/${banner.id}.png',
        width: size,
        height: size,
        fallback: Icon(banner.icon, color: Colors.white, size: size * 0.7),
      );
}
