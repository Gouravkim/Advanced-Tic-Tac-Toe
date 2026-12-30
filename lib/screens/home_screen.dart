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
import 'game_screen.dart';
import 'history_screen.dart';
import 'mode_selection_screen.dart';
import 'online_lobby_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'store_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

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
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                VideoWallpaper(
                  asset: 'assets/images/home/wall.mp4',
                  playing: _wallpaperPlaying,
                  fallback: AssetSlot(
                    path: 'assets/images/home/bg.png',
                    fit: BoxFit.cover,
                    fallback: CustomPaint(
                        size: Size.infinite, painter: CastlePainter()),
                  ),
                ),
                IgnorePointer(
                    child: CustomPaint(painter: SparkPainter(_anim))),
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: FittedBox(
                      child: SizedBox(
                        width: 390,
                        height: 720,
                        child: _buildScene(service),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildNavBar(),
        ],
      ),
    );
  }

  Widget _buildScene(GameStateService service) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(left: 8, right: 8, top: 8, child: _buildTopBar(service)),
        Positioned(left: 0, right: 0, top: 84, child: _entry(_buildTitle(), -30)),
        Positioned(left: 70, top: 260, child: _buildArena()),
        // champions are drawn after the board so their weapons are not hidden
        _hero(championById(service.profile.champion).art, -8,
            const Color(0xFF1C4FB8), 0),
        _hero(
            service.profile.champion == 'red_king'
                ? championById('blue_king').art
                : 'assets/images/home/hero_right.png',
            268,
            const Color(0xFFB3263E),
            pi),
        Positioned(left: 0, right: 0, top: 468, child: Center(child: _modeChip())),
        Positioned(
            left: 8, right: 8, top: 516, child: _entry(_buildButtons(), 40)),
        Positioned(left: 60, right: 60, top: 656, child: _buildGift(service)),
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
    final banner = bannerById(profile.banner);
    return Row(
      children: [
        GestureDetector(
          onTap: () => _open(const ProfileScreen()),
          child: Container(
            width: 190,
            height: 66,
            padding: const EdgeInsets.all(4),
            decoration: goldFramed(banner.color),
            child: Row(
              children: [
                BannerAvatar(banner: banner, size: 46),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: arenaText(15)),
                      Text('LV ${profile.level}   🏆 ${profile.trophies}',
                          style: arenaText(13, color: kGold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => _open(const StoreScreen()),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: goldFramed(kNavy, radius: 18),
            child: Row(
              children: [
                Image.asset('assets/images/store/coins.webp', width: 24, height: 24),
                const SizedBox(width: 4),
                Text('${profile.coins}', style: arenaText(15)),
                const SizedBox(width: 6),
                const Icon(Icons.add_box, color: Color(0xFF4CD964), size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _open(const SettingsScreen()),
          child: Image.asset('assets/images/ui/gear.webp', width: 44, height: 44),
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
  Widget _hero(String path, double left, Color color, double shift) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Positioned(
          left: left, top: 290 + 4 * _wave(3, shift), child: child!),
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

  Widget _buildNavBar() {
    Widget item(String icon, String label, Widget? screen) {
      final active = screen == null;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: active ? null : () => _open(screen),
          child: Container(
            height: 68,
            decoration: active ? goldFramed(kRoyal, radius: 10) : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: active ? 1.15 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: Image.asset('assets/images/ui/icon_$icon.webp',
                      width: 40, height: 40),
                ),
                Text(label, style: arenaText(12)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: const Color(0xFF0A1F4D),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            item('store', 'STORE', const StoreScreen()),
            item('cards', 'CARDS', const StoreScreen(collection: true)),
            item('home', 'HOME', null),
            item('history', 'HISTORY', const HistoryScreen()),
            item('profile', 'PROFILE', const ProfileScreen()),
          ],
        ),
      ),
    );
  }
}
