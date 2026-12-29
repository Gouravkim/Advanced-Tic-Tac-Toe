import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:provider/provider.dart';
import '../services/multiplayer_service.dart';
import '../services/game_state_service.dart';
import '../game/game.dart';
import '../game/game_state.dart';
import '../models/game_mode.dart';
import '../widgets/clash_ui.dart';

class OnlineGameScreen extends StatefulWidget {
  final String roomCode;
  final bool isHost;

  const OnlineGameScreen({
    Key? key,
    required this.roomCode,
    required this.isHost,
  }) : super(key: key);

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  late AdvancedTicTacToeGame _game;
  bool _isMyTurn = true;

  @override
  void initState() {
    super.initState();
    _game = AdvancedTicTacToeGame(gameMode: GameMode.twoPlayer);
    
    // Listen for game state updates from opponent
    final multiplayer = MultiplayerService();
    multiplayer.onGameStateUpdate = (remoteState) {
      if (mounted) {
        setState(() {
          _syncGameState(remoteState);
          _isMyTurn = _checkIfMyTurn();
        });
      }
    };
  }

  void _syncGameState(GameState remoteState) {
    // Sync board
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        _game.gameState.board[r][c].player = remoteState.board[r][c].player;
      }
    }
    
    // Sync phase and turn
    _game.gameState.phase = remoteState.phase;
    _game.gameState.currentPlayer = remoteState.currentPlayer;
    
    // Sync containers
    for (int i = 0; i < 3; i++) {
      _game.gameState.xContainers[i].isUsed = remoteState.xContainers[i].isUsed;
      _game.gameState.oContainers[i].isUsed = remoteState.oContainers[i].isUsed;
    }
    
    _game.gameState.notifyListeners();
  }

  bool _checkIfMyTurn() {
    final isX = widget.isHost;
    return (_game.gameState.currentPlayer == Player.x && isX) ||
           (_game.gameState.currentPlayer == Player.o && !isX);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(
            game: _game,
            overlayBuilderMap: {
              'online_ui': (context, game) => _buildUI(),
            },
            initialActiveOverlays: const ['online_ui'],
          ),
        ],
      ),
    );
  }

  Widget _buildUI() {
    return ListenableBuilder(
      listenable: _game.gameState,
      builder: (context, child) {
        return Stack(
          children: [
            // Top Bar
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => _showLeaveDialog(),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.vpn_key, color: Colors.white70, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.roomCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Turn Indicator
            if (_game.gameState.phase != GamePhase.gameOver)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: _isMyTurn ? const Color(0xFF4CAF50) : const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (_isMyTurn ? const Color(0xFF4CAF50) : const Color(0xFFE53935)).withOpacity(0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Text(
                      _isMyTurn ? "Your Turn" : "Opponent's Turn",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),

            // Game Over Dialog
            if (_game.gameState.phase == GamePhase.gameOver)
              Container(
                color: Colors.black87,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(30),
                    margin: const EdgeInsets.symmetric(horizontal: 30),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClashText(
                          text: _getWinnerText(),
                          fontSize: 28,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 30),
                        ClashButton(
                          text: 'BACK TO LOBBY',
                          color: const Color(0xFF2196F3),
                          width: 220,
                          onPressed: () {
                            MultiplayerService().leaveRoom();
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String _getWinnerText() {
    final winner = _game.gameState.currentWinner;
    if (winner == null) return "It's a Draw!";
    
    final winnerIsMe = (winner == Player.x && widget.isHost) ||
                       (winner == Player.o && !widget.isHost);
    
    return winnerIsMe ? "You Win! 🎉" : "Opponent Wins! 😔";
  }

  void _showLeaveDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Game?'),
        content: const Text('This will forfeit the match.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              MultiplayerService().leaveRoom();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }
}