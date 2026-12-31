import 'package:flutter/material.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../models/player_profile.dart';

/// Portrait, name, trophies with level progress and a level ribbon.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key, required this.profile});

  static const width = 214.0;
  static const height = 104.0;

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final banner = bannerById(profile.banner);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: 46,
            right: 0,
            top: 5,
            height: 64,
            child: Container(
              padding: const EdgeInsets.only(left: 36, right: 8),
              decoration: goldFramed(banner.color, radius: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: arenaText(17)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('${profile.trophies}',
                          style: arenaText(14, color: kGold)),
                      const SizedBox(width: 3),
                      const Icon(Icons.emoji_events, color: kGold, size: 18),
                      const SizedBox(width: 3),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: (profile.xp % 100) / 100,
                            minHeight: 9,
                            color: kGold,
                            backgroundColor: Colors.black45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 15,
            top: 68,
            child: CustomPaint(
              painter: _RibbonPainter(banner.color),
              child: SizedBox(
                width: 50,
                height: 34,
                child: Center(
                  child: FittedBox(
                    child: Text('LV. ${profile.level}', style: arenaText(13)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 78,
              height: 76,
              padding: const EdgeInsets.all(3),
              decoration: goldFramed(banner.color, radius: 14),
              child: BannerAvatar(banner: banner, size: 66),
            ),
          ),
        ],
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  _RibbonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height * 0.68)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = kGold);
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) => oldDelegate.color != color;
}
