import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../models/rewards.dart';
import '../models/seasons.dart';
import '../services/game_state_service.dart';
import '../ui/reward_reveal.dart';
import '../ui/royal_fx.dart';
import '../ui/season_fx.dart';
import '../ui/toast.dart';

/// Level road and achievements, with everything that can be claimed.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final profile = service.profile;

    return DefaultTabController(
      length: 2,
      child: RoyalBackground(
        asset: 'assets/images/bg/castle_red.webp',
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: const Color(0xFF8E1F26),
            foregroundColor: Colors.white,
            title: Text('REWARDS', style: arenaText(24, color: kGold)),
            actions: [
              _money('coins', profile.coins),
              GestureDetector(
                onTap: () => Toast.show(
                    context,
                    service.exchangeGems()
                        ? '10 diamonds traded for 100 coins'
                        : 'You need 10 diamonds to trade'),
                child: _money('gems', profile.gems),
              ),
              const SizedBox(width: 8),
            ],
            bottom: TabBar(
              indicatorColor: kGold,
              tabs: [
                Tab(child: Text('LEVEL ROAD', style: arenaText(15))),
                Tab(child: Text('ACHIEVEMENTS', style: arenaText(15))),
              ],
            ),
          ),
          body: const TabBarView(children: [_Road(), _Goals()]),
        ),
      ),
    );
  }

  Widget _money(String icon, int value) => Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Row(
          children: [
            Image.asset('assets/images/store/$icon.webp', height: 28),
            const SizedBox(width: 4),
            RollingNumber(value, style: arenaText(15)),
          ],
        ),
      );
}

/// The level cards lean away in 3D as they leave the middle of the screen.
class _Road extends StatefulWidget {
  const _Road();

  @override
  State<_Road> createState() => _RoadState();
}

class _RoadState extends State<_Road> {
  static const _extent = 132.0;
  ScrollController? _scroll;
  int? _season; // null until first shown

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final level = service.profile.level;
    // start at the first reward waiting to be claimed, or the current level
    final ready = [...service.readyLevels, ...service.readyPieces]..sort();
    final focus = ready.isNotEmpty ? ready.first : level;
    final season = seasons[(_season ??= seasonOf(focus).number) - 1];
    // a level with a new piece gets a second row
    final rows = [
      for (var l = season.firstLevel; l <= season.lastLevel; l++) ...[
        if (levelRewards.containsKey(l)) (level: l, piece: false),
        if (levelPieces.containsKey(l)) (level: l, piece: true),
      ],
    ];

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              color: season.color.withAlpha(110)),
        ),
        Positioned.fill(child: SeasonWeather(season: season)),
        Column(
          children: [
            _picker(season, ready),
            Expanded(
              // a new key, so each season springs in with its own scroll
              child: PopIn(
                key: ValueKey(season.number),
                child: _list(service, rows, focus),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _show(int number) {
    final old = _scroll;
    setState(() {
      _season = number;
      _scroll = null;
    });
    // the old list lets go of its controller when this frame is done
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  /// Season title with arrows; a dot marks rewards waiting elsewhere.
  Widget _picker(Season season, List<int> ready) {
    final level = context.read<GameStateService>().profile.level;
    final locked = level < season.firstLevel;

    Widget arrow(int step, IconData icon) {
      final target = season.number + step;
      if (target < 1 || target > seasons.length) {
        return const SizedBox(width: 48);
      }
      final waiting = ready.any((l) => step < 0
          ? l < season.firstLevel
          : l > season.lastLevel);
      return IconButton(
        onPressed: () => _show(target),
        icon: Badge(
          isLabelVisible: waiting,
          smallSize: 10,
          child: Icon(icon, color: kGold, size: 30),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: goldFramed(season.color),
      child: Row(
        children: [
          arrow(-1, Icons.chevron_left),
          Expanded(
            child: Column(
              children: [
                Text('SEASON ${season.number}',
                    style: arenaText(20, color: season.accent)),
                Text(season.name.toUpperCase(), style: arenaText(14)),
                Text(
                    locked
                        ? 'Opens at level ${season.firstLevel}'
                        : 'Levels ${season.firstLevel} - ${season.lastLevel}',
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          arrow(1, Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _list(GameStateService service,
      List<({int level, bool piece})> rows, int focus) {
    return LayoutBuilder(builder: (context, box) {
      final scroll = _scroll ??= ScrollController(
          initialScrollOffset: max(
              0, (rows.indexWhere((r) => r.level >= focus) - 1) * _extent));
      return ListView.builder(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        itemExtent: _extent,
        itemCount: rows.length,
        itemBuilder: (context, i) => AnimatedBuilder(
          animation: scroll,
          builder: (context, child) {
            final offset = scroll.hasClients
                ? scroll.offset
                : scroll.initialScrollOffset;
            final middle = i * _extent + _extent / 2 + 16 - offset;
            final away =
                ((middle - box.maxHeight / 2) / box.maxHeight).clamp(-0.5, 0.5);
            return Transform(
              alignment: Alignment.center,
              transform: tilt3d(x: -away * 1.1),
              child:
                  Transform.scale(scale: 1 - away.abs() * 0.14, child: child),
            );
          },
          child: _node(context, service, rows[i].level, rows[i].piece),
        ),
      );
    });
  }

  Widget _node(
      BuildContext context, GameStateService service, int level, bool piece) {
    final reward = (piece ? levelPieces : levelRewards)[level]!;
    final claimed = piece
        ? service.profile.claimedGoals.contains('lv_$level')
        : service.profile.claimedLevels.contains(level);
    final reached = service.profile.level >= level;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _RewardRow(
        badge: '$level',
        reward: reward,
        title: reward.title,
        subtitle: reached ? 'Level $level reached' : 'Reach level $level',
        claimed: claimed,
        ready: reached && !claimed,
        onClaim: () {
          final given =
              piece ? service.claimPiece(level) : service.claimLevel(level);
          if (given != null) showReward(context, given);
        },
        onLocked: () => Toast.show(context, 'Reach level $level to unlock'),
      ),
    );
  }
}

class _Goals extends StatelessWidget {
  const _Goals();

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final profile = service.profile;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final (i, goal) in achievements.indexed)
          PopIn(
            order: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                height: 120,
                child: _RewardRow(
                  reward: goal.reward,
                  title: goal.title.toUpperCase(),
                  subtitle:
                      '${min(goal.progress(profile), goal.target)} / ${goal.target}'
                      '  -  ${goal.reward.title}',
                  progress: min(1.0, goal.progress(profile) / goal.target),
                  claimed: profile.claimedGoals.contains(goal.id),
                  ready: goal.isDone(profile) &&
                      !profile.claimedGoals.contains(goal.id),
                  onClaim: () {
                    final given = service.claimGoal(goal);
                    if (given != null) showReward(context, given);
                  },
                  onLocked: () => Toast.show(context, 'Keep battling!'),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow({
    required this.reward,
    required this.title,
    required this.subtitle,
    required this.claimed,
    required this.ready,
    required this.onClaim,
    required this.onLocked,
    this.badge,
    this.progress,
  });

  final Reward reward;
  final String title;
  final String subtitle;
  final bool claimed;
  final bool ready;
  final VoidCallback onClaim;
  final VoidCallback onLocked;
  final String? badge;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final color = ready
        ? const Color(0xFF2E7D32)
        : claimed
            ? kNavy
            : const Color(0xFF4B5058);
    return GestureDetector(
      onTap: () {
        if (ready) {
          onClaim();
        } else if (!claimed) {
          onLocked();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: goldFramed(color, radius: 18),
        child: Row(
          children: [
            if (badge != null) ...[
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: goldFramed(kGoldDark, radius: 23),
                child: Text(badge!, style: arenaText(18)),
              ),
              const SizedBox(width: 10),
            ],
            RewardArt(reward: reward, size: 72),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: arenaText(15)),
                  Text(subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12)),
                  if (progress != null) ...[
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: kGold,
                      backgroundColor: Colors.black45,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (claimed)
              const Icon(Icons.check_circle, color: kGold, size: 30)
            else if (ready)
              Text('CLAIM', style: arenaText(16, color: kGold))
            else
              const Icon(Icons.lock, color: Colors.white54, size: 28),
          ],
        ),
      ),
    );
  }
}
