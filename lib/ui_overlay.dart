import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'game_state.dart';
import 'game.dart';

class GameOverlay extends StatelessWidget {
  final AdvancedTicTacToeGame game;

  const GameOverlay({Key? key, required this.game}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: game.gameState,
      builder: (context, child) {
        final state = game.gameState;
        final isXTurn = state.currentPlayer == Player.x;

        return Stack(
          children: [
            // Top Bar: Back, Score, Reset
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        _ScoreBadge('X', state.xWins, const Color(0xFFE53935)),
                        const SizedBox(width: 20),
                        _ScoreBadge('Draw', state.draws, Colors.grey),
                        const SizedBox(width: 20),
                        _ScoreBadge('O', state.oWins, const Color(0xFF43A047)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white, size: 30),
                    onPressed: state.resetGame,
                  ),
                ],
              ),
            ),

            // Turn Indicator (Teal for active player as per PDF)
            if (state.phase != GamePhase.gameOver)
              Positioned(
                top: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF009688), // Teal
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFF009688).withOpacity(0.5), blurRadius: 15, spreadRadius: 2)
                      ],
                    ),
                    child: Text(
                      isXTurn ? "Player X's Turn (Select Container)" : "Player O's Turn (Select Container)",
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ),

            // Game Over Dialog
            if (state.phase == GamePhase.gameOver)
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
                        Text(
                          state.xWins > state.oWins ? "Player X Wins! 🎉" 
                          : state.oWins > state.xWins ? "Player O Wins! 🎉" 
                          : "It's a Draw! 🤝",
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),
                        ElevatedButton(
                          onPressed: state.resetGame,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD700),
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: Text("Play Again", style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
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

  Widget _ScoreBadge(String label, int score, Color color) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        Text('$score', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 20)),
      ],
    );
  }
}