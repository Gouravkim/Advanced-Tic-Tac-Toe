import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../home/castle_scene.dart';
import '../home/video_wallpaper.dart';
import '../models/cosmetics.dart';
import '../models/game_mode.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/chest_dialog.dart';
import '../ui/profile_banner.dart';
import 'game_screen.dart';
import 'mode_selection_screen.dart';
import 'online_lobby_screen.dart';
import 'settings_screen.dart';

/// Tab numbers of the bottom bar.
const kStoreTab = 0;
const kHomeTab = 2;
const kRewardsTab = 3;
const kProfileTab = 4;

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

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _open(Widget screen) async {
    SoundManager.instance.playButtonPress();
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
              final height = max(720.0, 390 * box.maxHeight / box.maxWidth);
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

  Widget _buildScene(GameStateService service, double height) {
    final titleTop = 112 + (height - 720) * 0.2;
    final chipTop = height - 244;
    final boardTop = titleTop + 130 + (chipTop - titleTop - 130 - 194) / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: 8, right: 8, top: 4, child: _buildTopBar(service)),
        Positioned(
            left: 0,
            right: 0,
            top: titleTop,
            child: _entry(_buildTitle(), -30)),
        Positioned(left: 70, top: boardTop, child: _buildArena()),
        // champions are drawn after the board so their weapons are not hidden
        _hero(championById(service.profile.champion).art, -8, boardTop + 30,
            const Color(0xFF1C4FB8), 0),
        _hero(
            service.profile.champion == 'red_king'
                ? championById('blue_king').art
                : 'assets/images/home/hero_right.png',
            268,
            boardTop + 30,
            const Color(0xFFB3263E),
            pi),
        Positioned(
            left: 0, right: 0, top: chipTop, child: Center(child: _modeChip())),
        Positioned(
            left: 8,
            right: 8,
            top: height - 196,
            child: _entry(_buildButtons(), 40)),
        Positioned(
            left: 60, right: 60, top: height - 62, child: _buildGift(service)),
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
          child: ProfileBanner(profile: profile),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => widget.onTab(kStoreTab),
          child: Container(
            height: 36,
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: goldFramed(kNavy, radius: 18),
            child: Row(
              children: [
                Image.asset('assets/images/store/coins.webp',
                    width: 24, height: 24),
                const SizedBox(width: 4),
                Text('${profile.coins}', style: arenaText(15)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _open(const SettingsScreen()),
          child:
              Image.asset('assets/images/ui/gear.webp', width: 44, height: 44),
        ),
      ],
    );
  }

  Widget _buildTitle() => AssetSlot(
        path: 'assets/images/home/logo.png',
        width: 390,
        height: 130,
        fallback: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              const Icon(Icons.workspace_premium, color: kGold, size: 40),
              Text('ADVANCED', style: arenaText(34)),
              Text('TIC-TAC-TOE', style: arenaText(40, color: kGold)),
            ],
          ),
        ),
      );

  /// Character standing beside the board, gently bobbing.
  Widget _hero(
      String path, double left, double top, Color color, double shift) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Positioned(
          left: left, top: top + 4 * _wave(3, shift), child: child!),
      // taps go through to the board underneath
      child: IgnorePointer(
        child: AssetSlot(
          path: path,
          width: 130,
          height: 180,
          alignment: Alignment.bottomCenter,
          fallback: Container(
            width: 56,
            height: 130,
            alignment: Alignment.center,
            decoration: goldFramed(color, radius: 28),
            child: const Icon(Icons.shield, color: kGold, size: 36),
          ),
        ),
      ),
    );
  }

  Widget _buildArena() {
    const w = 250.0;
    const h = w * 1106 / 1422;
    const cell = w * 0.163;
    Widget piece(int r, int c, String name) => Positioned(
          left: w * 0.25 + c * cell + 3,
          top: h * 0.098 + r * cell + 3,
          width: cell - 6,
          height: cell - 6,
          child: Image.asset('assets/images/game/$name.png', cacheWidth: 128),
        );

    return GestureDetector(
      onTap: _openModeSelection,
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
              piece(0, 2, 'O_board'),
              piece(1, 0, 'X_baord'),
              piece(1, 1, 'O_board'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeChip() => GestureDetector(
        onTap: _openModeSelection,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: goldFramed(kNavy, radius: 18),
          child: Text('MODE: ${_selectedMode.displayName.toUpperCase()}  ▾',
              style: arenaText(15)),
        ),
      );

  Widget _buildButtons() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _sideButton('friends', 'PLAY WITH\nFRIENDS', kRoyal,
            () => _play(GameMode.twoPlayer)),
        AnimatedBuilder(
          animation: _anim,
          builder: (context, child) =>
              Transform.scale(scale: 1 + 0.025 * _wave(5), child: child),
          child: ArenaButton(
            width: 160,
            height: 122,
            radius: 20,
            color: kGoldDark,
            onTap: () => _play(_selectedMode),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AssetSlot(
                  path: 'assets/images/home/swords.png',
                  width: 60,
                  height: 36,
                  fallback: Icon(Icons.bolt, color: Colors.white, size: 34),
                ),
                Text('BATTLE!', style: arenaText(34)),
                Text(_selectedMode.displayName.toUpperCase(),
                    style: arenaText(13)),
              ],
            ),
          ),
        ),
        _sideButton('ai', 'VS AI /\nPRACTICE',
            const Color(0xFF6B4423), () => _play(GameMode.aiEasy)),
      ],
    );
  }

  Widget _sideButton(
          String icon, String label, Color color, VoidCallback onTap) =>
      ArenaButton(
        width: 102,
        height: 106,
        radius: 16,
        color: color,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/ui/icon_$icon.webp',
                width: 66, height: 48),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: arenaText(13)),
          ],
        ),
      );

  Widget _buildGift(GameStateService service) {
    final ready = service.canClaimGift;
    return ArenaButton(
      width: 270,
      height: 48,
      radius: 14,
      color: ready ? const Color(0xFF2E7D32) : const Color(0xFF4B5058),
      onTap: () {
        if (!ready) return;
        SoundManager.instance.playButtonPress();
        showChestOpening(context);
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/images/store/chest.webp', height: 38),
          const SizedBox(width: 8),
          Text(
              ready
                  ? 'CLAIM FREE ${GameStateService.giftCoins} COINS'
                  : 'NEXT GIFT TOMORROW',
              style: arenaText(15)),
        ],
      ),
    );
  }

}
