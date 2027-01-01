import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/castle_scene.dart';
import '../home/video_wallpaper.dart';
import '../models/cosmetics.dart';
import '../models/pieces.dart';
import '../models/game_mode.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/chest_dialog.dart';
import '../ui/hero_art.dart';
import '../ui/profile_banner.dart';
import 'game_screen.dart';
import 'mode_selection_screen.dart';
import 'online_lobby_screen.dart';
import 'settings_screen.dart';

/// Tab numbers of the bottom bar.
const kStoreTab = 0;
const kHomeTab = 2;
const kProfileTab = 3;
const kRewardsTab = 4;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onTab, required this.active});

  final ValueChanged<int> onTab;
  final bool active; // false while another tab covers the home screen

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  GameMode _selectedMode = GameMode.twoPlayer;
  bool _wallpaperPlaying = true;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  /// Heroes that were tapped and are showing their other mood for a while.
  final _tapped = <String, Timer>{};

  void _tapHero(Champion hero, HeroEmotion normal) {
    final other =
        normal == HeroEmotion.joy ? HeroEmotion.rage : HeroEmotion.joy;
    HeroArt.restart(hero, other);
    SoundManager.instance.playHero(hero.id, other.name);
    _tapped[hero.id]?.cancel();
    setState(() {
      _tapped[hero.id] = Timer(const Duration(seconds: 6), () {
        if (mounted) setState(() => _tapped.remove(hero.id));
      });
    });
  }

  @override
  void dispose() {
    for (final timer in _tapped.values) {
      timer.cancel();
    }
    _anim.dispose();
    super.dispose();
  }

  Future<void> _open(Widget screen) async {
    SoundManager.instance.playButtonPress();
    SoundManager.instance.stopEmote();
    // pause the video while another screen covers it, to save battery
    setState(() => _wallpaperPlaying = false);
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() => _wallpaperPlaying = true);
  }

  // Same mode selection panel as before.
  void _openModeSelection() async {
    final selectedMode = await Navigator.push<GameMode>(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) {
          return const ModeSelectionScreen();
        },
        transitionDuration: Duration.zero,
      ),
    );
    if (selectedMode != null && mounted) {
      setState(() => _selectedMode = selectedMode);
    }
  }

  void _play(GameMode mode) => _open(mode == GameMode.online
      ? const OnlineLobbyScreen()
      : GameScreen(gameMode: mode));

  double _wave(int times, [double shift = 0]) =>
      sin(_anim.value * 2 * pi * times + shift);

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    return Scaffold(
      backgroundColor: kNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          VideoWallpaper(
            asset: 'assets/images/home/wall.mp4',
            playing: _wallpaperPlaying && widget.active,
            // first frame of the video, shown while it loads
            fallback: Image.asset('assets/images/home/wall_poster.webp',
                fit: BoxFit.cover),
          ),
          IgnorePointer(child: CustomPaint(painter: SparkPainter(_anim))),
          SafeArea(
            bottom: false,
            // the scene grows with the phone's height, so there is no gap
            child: LayoutBuilder(builder: (context, box) {
              final height = max(660.0, 390 * box.maxHeight / box.maxWidth);
              return Center(
                child: FittedBox(
                  child: SizedBox(
                    width: 390,
                    height: height,
                    child: _buildScene(service, height),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  static const _boardWidth = 215.0;
  static const _boardHeight = _boardWidth * 1106 / 1422;

  /// Positions follow the design mock-up on a 390 wide canvas.
  Widget _buildScene(GameStateService service, double height) {
    final mine = championById(service.profile.champion);
    final rival = championById(mine.id == 'red_king' ? 'blue_king' : 'red_king');
    final boardY = height * 0.59; // centre of the board, on the castle plaza
    final boardTop = boardY - _boardHeight / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: 4, right: 10, top: 10, child: _buildTopBar(service)),
        Positioned(
            left: 0,
            right: 0,
            top: max(88.0, height * 0.185 - 56),
            child: _entry(_buildTitle(), -30)),
        Positioned(
            left: (390 - _boardWidth) / 2, top: boardTop, child: _buildArena()),
        Positioned(
            left: 0, right: 0, top: boardTop - 36, child: _buildBubble()),
        // champions are drawn after the board so their weapons are not hidden
        _hero(mine, -27, boardY - 92, HeroEmotion.joy, 0),
        _hero(rival, 247, boardY - 92, HeroEmotion.rage, pi),
        // only the outer edge of a hero is tappable, the board keeps the rest
        _heroTap(mine, 0, boardY - 70, HeroEmotion.joy),
        _heroTap(rival, 320, boardY - 70, HeroEmotion.rage),
        if (service.canClaimGift)
          Positioned(right: 10, top: 94, child: _buildGift()),
        Positioned(
            left: 8, right: 8, bottom: 24, child: _entry(_buildButtons(), 40)),
      ],
    );
  }

  Widget _entry(Widget child, double from) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutBack,
        builder: (context, t, child) =>
            Transform.translate(offset: Offset(0, from * (1 - t)), child: child),
        child: child,
      );

  Widget _buildTopBar(GameStateService service) {
    final profile = service.profile;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => widget.onTab(kProfileTab),
          child: SizedBox(
            width: 156,
            height: 156 * ProfileBanner.height / ProfileBanner.width,
            child: FittedBox(child: ProfileBanner(profile: profile)),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                children: [
                  _money('coins', profile.coins),
                  const SizedBox(width: 8),
                  _money('gems', profile.gems),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: GestureDetector(
            onTap: () => _open(const SettingsScreen()),
            child: Image.asset('assets/images/ui/gear.webp',
                width: 34, height: 34),
          ),
        ),
      ],
    );
  }

  /// A coin or diamond counter with a green plus that opens the store.
  Widget _money(String icon, int value) {
    final text = value
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
    return GestureDetector(
      onTap: () => widget.onTab(kStoreTab),
      child: SizedBox(
        height: 34,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 28,
              margin: const EdgeInsets.only(left: 12),
              padding: const EdgeInsets.only(left: 22, right: 3),
              decoration: goldFramed(kNavy, radius: 9),
              child: Row(
                children: [
                  Text(text, style: arenaText(14)),
                  const SizedBox(width: 6),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3FAE3F),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: const Color(0xFF9BE58B)),
                    ),
                    child:
                        const Icon(Icons.add, color: Colors.white, size: 17),
                  ),
                ],
              ),
            ),
            Image.asset('assets/images/store/$icon.webp',
                width: 32, height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() => Center(
        child: Image.asset('assets/images/home/logo.webp', width: 194),
      );

  Widget _buildBubble() => AnimatedBuilder(
        animation: _anim,
        builder: (context, child) => Transform.translate(
            offset: Offset(0, 3 * _wave(6)), child: child),
        child: Center(
          child: GestureDetector(
            onTap: () => _play(_selectedMode),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xF2112A5C),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: const Color(0xFF6FB8FF), width: 2),
                  ),
                  child: Text('TAP TO BATTLE!', style: arenaText(12)),
                ),
                const SizedBox(
                  height: 7,
                  child: OverflowBox(
                    maxHeight: 20,
                    child: Icon(Icons.arrow_drop_down,
                        color: Color(0xFF6FB8FF), size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  /// Character standing beside the board, looping a mood and gently bobbing.
  Widget _hero(Champion hero, double left, double top, HeroEmotion normal,
      double shift) {
    final emotion = _tapped.containsKey(hero.id)
        ? (normal == HeroEmotion.joy ? HeroEmotion.rage : HeroEmotion.joy)
        : normal;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Positioned(
          left: left, top: top + 4 * _wave(3, shift), child: child!),
      // taps go through to the board underneath
      child: IgnorePointer(
        child: HeroArt(champion: hero, emotion: emotion, size: 180),
      ),
    );
  }

  Widget _heroTap(
          Champion hero, double left, double top, HeroEmotion normal) =>
      Positioned(
        left: left,
        top: top,
        width: 70,
        height: 140,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tapHero(hero, normal),
        ),
      );

  Widget _buildArena() {
    final profile = context.read<GameStateService>().profile;
    final xArt = setById(profile.pieceSet).boardArt(isX: true);
    final oArt = setById(profile.pieceSet).boardArt(isX: false);
    const w = _boardWidth;
    const h = _boardHeight;
    const cell = w * 0.163;
    Widget piece(int r, int c, String name) => Positioned(
          left: w * 0.25 + c * cell + 3,
          top: h * 0.098 + r * cell + 3,
          width: cell - 6,
          height: cell - 6,
          child: Image.asset(name, cacheWidth: 128),
        );

    return GestureDetector(
      onTap: () => _play(_selectedMode),
      child: AnimatedBuilder(
        animation: _anim,
        builder: (context, child) => Transform.translate(
            offset: Offset(0, 5 * _wave(2)), child: child),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset('assets/images/game/game_board.png',
                    fit: BoxFit.fill, cacheWidth: 800),
              ),
              piece(0, 2, oArt),
              piece(1, 0, xArt),
              piece(1, 1, oArt),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButtons() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sideButton('friends', () => _play(GameMode.twoPlayer)),
        AnimatedBuilder(
          animation: _anim,
          builder: (context, child) =>
              Transform.scale(scale: 1 + 0.025 * _wave(5), child: child),
          child: _Pressable(
            onTap: () => _play(_selectedMode),
            child: SizedBox(
              width: 172,
              height: 172 * 468 / 600,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/home/btn_battle.webp'),
                  // the chosen mode; tapping it opens the mode list
                  Align(
                    alignment: const Alignment(0, 0.6),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _openModeSelection,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                              '${_selectedMode.displayName.toUpperCase()}  ▾',
                              style: arenaText(15)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _sideButton('ai', () => _play(GameMode.aiEasy)),
      ],
    );
  }

  Widget _sideButton(String name, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _Pressable(
          onTap: onTap,
          child: Image.asset('assets/images/home/btn_$name.webp', width: 99),
        ),
      );

  /// Shown only while the free daily coins are waiting.
  Widget _buildGift() => _Pressable(
        onTap: () {
          SoundManager.instance.playButtonPress();
          showChestOpening(context);
        },
        child: Column(
          children: [
            Image.asset('assets/images/store/chest.webp', height: 46),
            Text('FREE', style: arenaText(12, color: kGold)),
          ],
        ),
      );
}

/// Shrinks a little while held down.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  void _set(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.93 : 1,
          duration: const Duration(milliseconds: 90),
          child: widget.child,
        ),
      );
}
