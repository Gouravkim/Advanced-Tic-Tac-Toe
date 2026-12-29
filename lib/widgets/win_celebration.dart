import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/app_theme.dart';

class WinCelebration extends StatefulWidget {
  final String winType; // 'normal', 'quick', 'comeback', 'streak'
  final int coinsEarned;
  final VoidCallback onContinue;

  const WinCelebration({
    Key? key,
    required this.winType,
    required this.coinsEarned,
    required this.onContinue,
  }) : super(key: key);

  @override
  State<WinCelebration> createState() => _WinCelebrationState();
}

class _WinCelebrationState extends State<WinCelebration>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Color get _primaryColor {
    switch (widget.winType) {
      case 'quick':
        return Colors.purple;
      case 'comeback':
        return Colors.orange;
      case 'streak':
        return Colors.amber;
      default:
        return AppTheme.primaryGreen;
    }
  }

  String get _title {
    switch (widget.winType) {
      case 'quick':
        return '⚡ Quick Win!';
      case 'comeback':
        return '🔥 Amazing Comeback!';
      case 'streak':
        return '🏆 Streak Master!';
      default:
        return '🎉 Victory!';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: Stack(
        alignment: Alignment.center,
        children: [
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AppTheme.primaryGreen,
              AppTheme.blue,
              AppTheme.purple,
              Colors.orange,
              Colors.pink,
              AppTheme.gold,
            ],
            emissionFrequency: 0.05,
            numberOfParticles: 50,
            gravity: 0.1,
          ),
          
          Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _primaryColor.withOpacity(0.3),
                  _primaryColor.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _primaryColor, width: 3),
              boxShadow: [
                BoxShadow(
                  color: _primaryColor.withOpacity(0.5),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.winType == 'streak' ? Icons.emoji_events : Icons.star,
                  size: 100,
                  color: _primaryColor,
                ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
                
                const SizedBox(height: 20),
                
                Text(
                  _title,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms),
                
                const SizedBox(height: 30),
                
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.gold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.gold, width: 2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on, color: AppTheme.gold, size: 32),
                      const SizedBox(width: 10),
                      Text(
                        '+${widget.coinsEarned} Coins',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.gold,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5, end: 0),
                
                const SizedBox(height: 40),
                
                ElevatedButton(
                  onPressed: widget.onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ).animate().fadeIn(delay: 600.ms),
              ],
            ),
          ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),
        ],
      ),
    );
  }
}