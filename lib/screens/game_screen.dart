import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flame/game.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:confetti/confetti.dart';
import '../game/game.dart';
import '../game/game_state.dart';
import '../models/game_mode.dart';
import '../widgets/turn_banner_widget.dart';
import '../services/sound_manager.dart';

class GameScreen extends StatefulWidget {
  final GameMode gameMode;
  const GameScreen({Key? key, required this.gameMode}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

// FIX 1: Changed to TickerProviderStateMixin to support multiple animations safely
class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late AdvancedTicTacToeGame _game;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  bool _hasPlayedSound = false;

  @override
  void initState() {
    super.initState();
    _game = AdvancedTicTacToeGame(gameMode: widget.gameMode);
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SoundManager.instance.pauseBackgroundMusic();
    });
  }

  @override
  void dispose() {
    SoundManager.instance.resumeBackgroundMusic();
    _confettiController.dispose();
    _pulseController.dispose();
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/game/game_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: GameWidget(
                  game: _game,
                  overlayBuilderMap: const <String, Widget Function(BuildContext, AdvancedTicTacToeGame)>{},
                  backgroundBuilder: (context) => Container(color: Colors.transparent),
                ),
              ),
              Column(
                children: [
                  _buildTopBar(),
                  Transform.translate(
                    offset: const Offset(0, -50),
                    child: ListenableBuilder(
                      listenable: _game.gameState,
                      builder: (context, child) {
                        final currentPlayer = _game.gameState.currentPlayer;
                        return TurnBannerWidget(
                          playerName: currentPlayer == Player.x ? 'PLAYER X' : 'PLAYER O',
                        );
                      },
                    ),
                  ),
                  const Expanded(child: SizedBox.shrink()),
                ],
              ),
              ListenableBuilder(
                listenable: _game.gameState,
                builder: (context, child) {
                  if (_game.gameState.phase == GamePhase.gameOver && _game.gameState.currentWinner != null) {
                    return _buildWinOverlay();
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              SoundManager.instance.playButtonPress();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              SoundManager.instance.playButtonPress();
              _resetGameState();
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
              ),
              child: const Icon(Icons.refresh, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWinOverlay() {
    final winner = _game.gameState.currentWinner;
    final isXWin = winner == Player.x;
    final victoryImage = isXWin ? 'assets/images/game/x_win_notification.png' : 'assets/images/game/o_win_notification.png';

    if (!_hasPlayedSound) {
      SoundManager.instance.playWinSound(isXWin);
      Future.delayed(const Duration(milliseconds: 500), () {
        SoundManager.instance.playConfetti();
      });
      _hasPlayedSound = true;
      _confettiController.play();
      HapticFeedback.heavyImpact(); // Added haptic directly here
    }

    return Container(
      color: Colors.black.withOpacity(0.3),
      child: Stack(
        children: [
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3), child: Container(color: Colors.transparent)),
          Positioned.fill(
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: isXWin ? [const Color(0xFF2196F3), const Color(0xFF64B5F6), Colors.white] : [const Color(0xFFFFD700), const Color(0xFFFFA000), Colors.white],
              particleDrag: 0.05, emissionFrequency: 0.05, numberOfParticles: 50, gravity: 0.1,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 + (_pulseController.value * 0.05),
                          child: Transform.rotate(
                            angle: (_pulseController.value - 0.5) * 0.1,
                            child: Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: (isXWin ? const Color(0xFF2196F3) : const Color(0xFFFFD700)).withOpacity(0.6 + (_pulseController.value * 0.3)),
                                    blurRadius: 80 + (_pulseController.value * 40),
                                    spreadRadius: 40 + (_pulseController.value * 20),
                                  ),
                                ],
                              ),
                              child: child,
                            ),
                          ),
                        );
                      },
                    ),
                    TweenAnimationBuilder(
                      duration: const Duration(milliseconds: 1000),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      curve: Curves.elasticOut,
                      builder: (context, double value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: MediaQuery.of(context).size.width * 0.85,
                            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 400),
                            child: Image.asset(
                              victoryImage,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  padding: const EdgeInsets.all(40),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: isXWin ? [const Color(0xFF2196F3), const Color(0xFF1976D2)] : [const Color(0xFFFFD700), const Color(0xFFFFA000)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(color: Colors.white, width: 4),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 100),
                                      const SizedBox(height: 20),
                                      Text(isXWin ? 'PLAYER X WINS!' : 'PLAYER O WINS!', textAlign: TextAlign.center, style: GoogleFonts.luckiestGuy(fontSize: 32, color: Colors.white)),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 50),
                    TweenAnimationBuilder(
                      duration: const Duration(milliseconds: 800),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
                      builder: (context, double value, child) => Transform.scale(scale: value, child: child),
                      child: GestureDetector(
                        onTap: () {
                          SoundManager.instance.playButtonPress();
                          _resetGameState();
                        },
                        child: _build3DButton(text: 'PLAY AGAIN', icon: Icons.refresh, color: const Color(0xFF4CAF50), lightColor: const Color(0xFF66BB6A), darkColor: const Color(0xFF388E3C), width: double.infinity),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TweenAnimationBuilder(
                      duration: const Duration(milliseconds: 800),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      curve: const Interval(0.5, 1.0, curve: Curves.elasticOut),
                      builder: (context, double value, child) => Transform.scale(scale: value, child: child),
                      child: GestureDetector(
                        onTap: () {
                          SoundManager.instance.playButtonPress();
                          _resetGameState();
                          Navigator.pop(context);
                        },
                        child: _build3DButton(text: 'BACK TO HOME', icon: Icons.home, color: const Color(0xFF757575), lightColor: const Color(0xFF9E9E9E), darkColor: const Color(0xFF616161), width: double.infinity),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build3DButton({required String text, required IconData icon, required Color color, required Color lightColor, required Color darkColor, required double width}) {
    return Container(
      width: width,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.6), blurRadius: 12, offset: const Offset(0, 6), spreadRadius: 2),
          BoxShadow(color: Colors.white.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, -3), spreadRadius: 1),
        ],
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [lightColor, color, darkColor], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
            ),
          ),
          Container(
            height: 25,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.white.withOpacity(0.4), Colors.white.withOpacity(0.1)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            ),
          ),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 30, shadows: [Shadow(color: Colors.black.withOpacity(0.4), offset: const Offset(0, 2), blurRadius: 4)]),
                const SizedBox(width: 15),
                Text(text, style: GoogleFonts.luckiestGuy(fontSize: 28, color: Colors.white, letterSpacing: 1.5, shadows: [Shadow(color: Colors.black.withOpacity(0.5), offset: const Offset(0, 3), blurRadius: 6)])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FIX 2: Reuse controllers instead of recreating them to prevent "Multiple Tickers" error
  void _resetGameState() {
    _confettiController.stop();
    _pulseController.stop();
    _pulseController.reset(); 
    _hasPlayedSound = false;
    SoundManager.instance.playGameReset();
    
    setState(() {
      _game = AdvancedTicTacToeGame(gameMode: widget.gameMode);
    });
    
    // Just restart the existing animation
    _pulseController.repeat(reverse: true);
  }
}