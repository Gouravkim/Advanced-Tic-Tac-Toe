import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../ui/hero_art.dart';
import '../arena/arena_board.dart';
import '../arena/arena_controller.dart';
import '../arena/arena_style.dart';
import '../arena/piece_dock.dart';
import '../arena/turn_banner.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../game/game_state.dart';
import '../models/game_history.dart';
import '../models/game_mode.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/result_overlay.dart';
import '../ui/reward_reveal.dart';
import '../ui/royal_fx.dart';
import 'history_screen.dart';

class GameScreen extends StatefulWidget {
  final GameMode gameMode;
  const GameScreen({Key? key, required this.gameMode}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late final ArenaController _game;
  final _confetti = ConfettiController(duration: const Duration(seconds: 3));
  bool _showResult = false;
  int? _coins; // reward for the last round against the AI

  @override
  void initState() {
    super.initState();
    _game = ArenaController(widget.gameMode,
        onSound: _playSound, onRoundEnd: _onRoundEnd);
    WidgetsBinding.instance.addObserver(this);
    SoundManager.instance.pauseBackgroundMusic();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SoundManager.instance.stopEmote();
    SoundManager.instance.resumeBackgroundMusic();
    _game.dispose();
    _confetti.dispose();
    super.dispose();
  }

  // stop the turn clock while the app is in the background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    state == AppLifecycleState.resumed ? _game.resume() : _game.pause();
  }

  void _playSound(ArenaSound sound, Player player) {
    final sounds = SoundManager.instance;
    final isX = player == Player.x;
    switch (sound) {
      case ArenaSound.select:
        sounds.playPieceSelection(isX);
      case ArenaSound.place:
        sounds.playPiecePlacement(isX);
      case ArenaSound.invalid:
        sounds.playInvalidMove();
      case ArenaSound.win:
        sounds.playWinSound(isX);
        if (sounds.haptics) HapticFeedback.heavyImpact();
    }
  }

  void _onRoundEnd(Player? winner) {
    // only games against the AI count for the profile (you are always X)
    if (_game.board.aiPlayer != null) {
      final service = context.read<GameStateService>();
      service.recordGameResult(
        widget.gameMode.displayName,
        winner == null
            ? GameResult.draw
            : (winner == Player.x ? GameResult.win : GameResult.loss),
      );
      _coins = service.history.first.coinsEarned;
    }
    // wait for the winning line to be drawn
    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted || !_game.isOver) return;
      final lost = _game.board.aiPlayer != null && winner == Player.o;
      _playHeroVoice(winner, lost);
      setState(() => _showResult = true);
      if (winner != null && !lost) _confetti.play();
      // announce a new level once the result has had its moment
      if (_game.board.aiPlayer != null) {
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted) showLevelUp(context);
        });
      }
    });
  }

  (Champion, Champion) _heroes() {
    final mine =
        championById(context.read<GameStateService>().profile.champion);
    final rival = championById(mine.id == 'red_king' ? 'blue_king' : 'red_king');
    return (mine, rival);
  }

  /// Your hero reacts to a win or loss; between two players the winner cheers.
  void _playHeroVoice(Player? winner, bool lost) {
    if (winner == null) return;
    final (mine, rival) = _heroes();
    final vsAi = _game.board.aiPlayer != null;
    final hero = vsAi || winner == Player.x ? mine : rival;
    final emotion = lost ? HeroEmotion.rage : HeroEmotion.joy;
    HeroArt.restart(hero, emotion);
    SoundManager.instance.playHero(hero.id, emotion.name);
  }

  void _rematch() {
    SoundManager.instance.stopEmote();
    SoundManager.instance.playGameReset();
    _confetti.stop();
    setState(() => _showResult = false);
    _game.rematch();
  }

  Future<void> _openSettings() async {
    _game.pause();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: kNavy,
      builder: (sheetContext) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text('SOUND', style: arenaText(18)),
                value: !SoundManager.instance.isMuted,
                onChanged: (_) async {
                  await SoundManager.instance.toggleMute();
                  // unmuting restarts the menu music; keep it off in a match
                  await SoundManager.instance.pauseBackgroundMusic();
                  if (context.mounted) setSheetState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.history, color: kGold),
                title: Text('GAME HISTORY', style: arenaText(18)),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) _game.resume();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<GameStateService>().profile;
    final xp = profile.xp;

    return Scaffold(
      body: RoyalBackground(
        asset: 'assets/images/game/arena_poster.webp',
        video: 'assets/images/game/arena_loop.mp4',
        child: Stack(
          children: [
            SafeArea(
              // designed 390 wide and at least 800 tall; taller phones get a
              // taller canvas instead of empty space
              child: LayoutBuilder(builder: (context, box) {
                final height = max(800.0, 390 * box.maxHeight / box.maxWidth);
                return Center(
                  child: FittedBox(
                    child: SizedBox(
                      width: 390,
                      height: height,
                      child: ListenableBuilder(
                        listenable:
                            Listenable.merge([_game.board, _game.hud]),
                        builder: (context, _) => _buildArena(xp, height - 800),
                      ),
                    ),
                  ),
                );
              }),
            ),
            if (_showResult) _buildResult(),
          ],
        ),
      ),
    );
  }

  Widget _buildArena(int xp, double extra) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(top: 46 + extra * 0.1, left: 0, child: PopIn(child: ArenaBanner(game: _game))),
        Positioned(
          top: 8,
          left: 12,
          right: 12,
          child: Row(
            children: [
              _imageButton('back', () => Navigator.pop(context)),
              const Spacer(),
              _imageButton('gear', _openSettings),
              const SizedBox(width: 10),
              _imageButton('refresh', _rematch),
            ],
          ),
        ),
        Positioned(top: 252 + extra * 0.45, left: -19.5, child: PopIn(order: 2, child: ArenaBoard(game: _game))),
        Positioned(top: 598 + extra * 0.85, left: 0, child: PopIn(order: 5, child: PieceDock(game: _game))),
        Positioned(
          top: 726 + extra,
          left: 0,
          child: ActionBar(game: _game, xp: xp, onRematch: _rematch),
        ),
        if (_game.hud.emote != null)
          Positioned(
            left: 8,
            bottom: 80,
            child: IgnorePointer(child: _emoteBubble(_game.hud.emote!)),
          ),
        if (_game.hud.pickerOpen)
          Positioned(bottom: 80, left: 8, right: 8, child: _emotePicker()),
      ],
    );
  }

  Widget _imageButton(String name, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Image.asset('assets/images/ui/$name.webp', width: 46, height: 46),
      );

  Widget _emoteBubble(String value) {
    for (final e in emotes) {
      if (e.id == value) {
        return EmoteArt(
          key: ValueKey(_game.hud.emoteCount),
          emote: e,
          size: 130,
          animated: true,
        );
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: goldFramed(kRoyal),
      child: Text(value, style: arenaText(22)),
    );
  }

  Widget _emotePicker() {
    final owned = context.read<GameStateService>().profile.ownedEmotes;
    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      decoration: goldFramed(kNavy),
      child: GridView.count(
        shrinkWrap: true,
        crossAxisCount: 5,
        padding: const EdgeInsets.all(8),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        children: [
          for (final e in emotes.where((e) => owned.contains(e.id)))
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _playEmote(e),
              child: EmoteArt(emote: e, size: 62),
            ),
        ],
      ),
    );
  }

  void _playEmote(Emote emote) {
    EmoteArt.restart(emote);
    _game.hud.showEmote(emote.id, duration: kEmoteDuration);
    SoundManager.instance.playEmote(emote.id);
  }

  Widget _buildResult() {
    return ResultOverlay(
      winner: _game.board.currentWinner,
      vsAi: _game.board.aiPlayer != null,
      coins: _coins,
      champion: _heroes().$1,
      rival: _heroes().$2,
      confetti: _confetti,
      onRematch: _rematch,
      onHome: () => Navigator.pop(context),
    );
  }
}
