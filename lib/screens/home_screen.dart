import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/game_state_service.dart';
import '../widgets/clash_ui.dart';
import 'mode_selection_screen.dart';
import 'profile_screen.dart';
import 'game_screen.dart';
import 'online_lobby_screen.dart';
import '../models/game_mode.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GameMode _selectedMode = GameMode.twoPlayer;
  bool _isImagePressed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          Image.asset(
            'assets/images/modes/home_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF006064)],
                  ),
                ),
              );
            },
          ),
          
          // Dark overlay for better visibility
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          
          SafeArea(
            child: Consumer<GameStateService>(
              builder: (context, service, child) {
                final profile = service.profile;
                return Column(
                  children: [
                    // Top Bar - Profile and Coins
                    _buildTopBar(profile.coins),
                    
                    const Spacer(),
                    
                    // Game Title
                    _buildGameTitle(),
                    
                    const SizedBox(height: 30),
                    
                    // Mode Image Display with Press Animation
                    _buildModeImageDisplay(),
                    
                    const SizedBox(height: 30),
                    
                    // Start Game Button
                    _buildStartGameButton(),
                    
                    const Spacer(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(int coins) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile Button
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.4),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 24),
            ),
          ),
          
          // Coin Display
          ClashCoinDisplay(coins: coins),
        ],
      ),
    );
  }

  Widget _buildGameTitle() {
    return Column(
      children: [
        Text(
          'ADVANCED',
          style: GoogleFonts.luckiestGuy(
            fontSize: 42,
            color: const Color(0xFFFFD700),
            letterSpacing: 2,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                offset: const Offset(0, 3),
                blurRadius: 5,
              ),
            ],
          ),
        ),
        Text(
          'TIC-TAC-TOE',
          style: GoogleFonts.luckiestGuy(
            fontSize: 32,
            color: Colors.white,
            letterSpacing: 1.5,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                offset: const Offset(0, 3),
                blurRadius: 5,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModeImageDisplay() {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isImagePressed = true);
      },
      onTapUp: (_) {
        setState(() => _isImagePressed = false);
        _openModeSelection();
      },
      onTapCancel: () {
        setState(() => _isImagePressed = false);
      },
      child: AnimatedScale(
        scale: _isImagePressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _buildModeImage(_selectedMode),
          ),
        ),
      ),
    );
  }

    void _openModeSelection() async {
    final selectedMode = await Navigator.push<GameMode>(
      context,
      PageRouteBuilder(
        opaque: false, //  THIS MAKES THE SCREEN TRANSPARENT!
        pageBuilder: (context, animation, secondaryAnimation) {
          return const ModeSelectionScreen();
        },
        transitionDuration: Duration.zero, // No fade, we use slide animation
      ),
    );
    if (selectedMode != null && mounted) {
      setState(() {
        _selectedMode = selectedMode;
      });
    }
  }

  Widget _buildModeImage(GameMode mode) {
    String imagePath;
    switch (mode) {
      case GameMode.twoPlayer:
        imagePath = 'assets/images/modes/2player.png';
        break;
      case GameMode.aiEasy:
      case GameMode.aiHard:
        imagePath = 'assets/images/modes/playwithai.png';
        break;
      case GameMode.online:
        imagePath = 'assets/images/modes/playonline.png';
        break;
    }
    
    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: _getModeColor(mode),
          child: Center(
            child: Icon(
              _getModeIcon(mode),
              size: 100,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStartGameButton() {
    return ClashButton(
      text: 'START GAME',
      color: const Color(0xFF4CAF50),
      width: 280,
      icon: Icons.play_arrow,
      onPressed: () {
        // Check if Online mode is selected
        if (_selectedMode == GameMode.online) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OnlineLobbyScreen()),
          );
        } else {
          // Start the actual game
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GameScreen(gameMode: _selectedMode),
            ),
          );
        }
      },
    );
  }

  Color _getModeColor(GameMode mode) {
    switch (mode) {
      case GameMode.twoPlayer:
        return const Color(0xFF2196F3);
      case GameMode.aiEasy:
        return const Color(0xFF4CAF50);
      case GameMode.aiHard:
        return const Color(0xFFF44336);
      case GameMode.online:
        return const Color(0xFF9C27B0);
    }
  }

  IconData _getModeIcon(GameMode mode) {
    switch (mode) {
      case GameMode.twoPlayer:
        return Icons.people;
      case GameMode.aiEasy:
      case GameMode.aiHard:
        return Icons.smart_toy;
      case GameMode.online:
        return Icons.language;
    }
  }
}