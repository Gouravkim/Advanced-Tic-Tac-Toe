import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/toast.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'store_screen.dart';

/// Keeps the bottom bar on screen and slides between the main tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _tabs = [
    ('assets/images/ui/icon_store.webp', 'STORE'),
    ('assets/images/ui/icon_cards.webp', 'CARDS'),
    ('assets/images/ui/icon_home.webp', 'HOME'),
    ('assets/images/store/chest.webp', 'REWARDS'),
    ('assets/images/ui/icon_profile.webp', 'PROFILE'),
  ];

  int _index = kHomeTab;
  bool _forward = true;
  bool _greeted = false;

  void _go(int index) {
    if (index == _index) return;
    SoundManager.instance.playButtonPress();
    setState(() {
      _forward = index > _index;
      _index = index;
    });
  }

  Widget _page(int index) => switch (index) {
        kStoreTab => const StoreScreen(),
        1 => const StoreScreen(collection: true),
        kRewardsTab => const RewardsScreen(),
        kProfileTab => const ProfileScreen(),
        _ => const SizedBox.shrink(), // home stays underneath
      };

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final waiting = service.claimable;
    if (!_greeted && !service.isLoading) {
      _greeted = true;
      if (waiting > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Toast.show(context, '$waiting rewards ready to claim');
        });
      }
    }
    final atHome = _index == kHomeTab;

    // the phone's back button returns to the home tab first
    return PopScope(
      canPop: atHome,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _go(kHomeTab);
      },
      child: Scaffold(
        backgroundColor: kNavy,
        body: Column(
          children: [
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Offstage(
                      offstage: !atHome,
                      child: TickerMode(
                        enabled: atHome,
                        child: HomeScreen(onTab: _go, active: atHome),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        fit: StackFit.expand,
                        children: [...previous, if (current != null) current],
                      ),
                      transitionBuilder: (child, animation) {
                        final incoming = child.key == ValueKey(_index);
                        final side = (incoming == _forward) ? 0.25 : -0.25;
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                                    begin: Offset(side, 0), end: Offset.zero)
                                .animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                          key: ValueKey(_index), child: _page(_index)),
                    ),
                  ],
                ),
              ),
            ),
            _navBar(waiting),
          ],
        ),
      ),
    );
  }

  Widget _navBar(int waiting) => Container(
        color: const Color(0xFF0A1F4D),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (final (i, tab) in _tabs.indexed)
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _go(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 68,
                      decoration: i == _index
                          ? goldFramed(kRoyal, radius: 10)
                          : const BoxDecoration(),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedScale(
                                scale: i == _index ? 1.15 : 1,
                                duration: const Duration(milliseconds: 200),
                                child: Image.asset(tab.$1,
                                    width: 40, height: 40),
                              ),
                              Text(tab.$2, style: arenaText(12)),
                            ],
                          ),
                          if (i == kRewardsTab && waiting > 0)
                            Positioned(
                              top: 4,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD32F2F),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white),
                                ),
                                child: Text('$waiting', style: arenaText(11)),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
