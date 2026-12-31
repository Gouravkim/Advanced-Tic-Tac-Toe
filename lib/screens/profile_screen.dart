import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../services/game_state_service.dart';
import '../ui/royal_fx.dart';
import 'history_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<GameStateService>().profile;
    final banner = bannerById(profile.banner);
    final champion = championById(profile.champion);

    return RoyalBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: kRoyal,
          foregroundColor: Colors.white,
          title: Text('PROFILE', style: arenaText(24, color: kGold)),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PopIn(
              child: _panel(banner.color, [
                BannerAvatar(banner: banner, size: 120),
                const SizedBox(height: 8),
                Text(profile.name, style: arenaText(28)),
                Text('LEVEL ${profile.level}',
                    style: arenaText(18, color: kGold)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (profile.xp % 100) / 100,
                    minHeight: 12,
                    color: kGold,
                    backgroundColor: Colors.black45,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${profile.xp % 100} / 100 XP', style: arenaText(12)),
              ]),
            ),
            const SizedBox(height: 14),
            PopIn(
              order: 1,
              child: Row(
                children: [
                  _stat(Icons.emoji_events, profile.wins, 'WINS',
                      const Color(0xFF2E7D32)),
                  const SizedBox(width: 10),
                  _stat(Icons.close, profile.losses, 'LOSSES',
                      const Color(0xFF8E1F26)),
                  const SizedBox(width: 10),
                  _stat(Icons.handshake, profile.draws, 'DRAWS', kRoyal),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PopIn(
              order: 2,
              child: _panel(kNavy, [
                _line('TOTAL GAMES', '${profile.totalGames}'),
                _line('WIN RATE', '${profile.winRate.toStringAsFixed(1)}%'),
                _line('BEST WIN STREAK', '${profile.bestStreak}'),
                _line('TROPHIES', '${profile.trophies}'),
              ]),
            ),
            const SizedBox(height: 14),
            Center(
              child: ArenaButton(
                width: 220,
                height: 50,
                radius: 14,
                color: kGoldDark,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const HistoryScreen())),
                child: Text('BATTLE LOG', style: arenaText(20)),
              ),
            ),
            const SizedBox(height: 14),
            PopIn(
              order: 3,
              child: _panel(champion.color, [
                Text('MY CHAMPION', style: arenaText(16, color: kGold)),
                AssetSlot(
                  path: champion.art,
                  width: 180,
                  height: 180,
                  fallback: const Icon(Icons.shield, color: kGold, size: 80),
                ),
                Text(champion.name.toUpperCase(), style: arenaText(18)),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(Color color, List<Widget> children) => Container(
        padding: const EdgeInsets.all(14),
        decoration: goldFramed(color),
        child: Column(children: children),
      );

  Widget _stat(IconData icon, int value, String label, Color color) => Expanded(
        child: _panel(color, [
          Icon(icon, color: kGold, size: 30),
          RollingNumber(value, style: arenaText(26)),
          Text(label, style: arenaText(12)),
        ]),
      );

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: arenaText(15)),
            Text(value, style: arenaText(17, color: kGold)),
          ],
        ),
      );
}
