import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/clash_ui.dart';

class OnlineLobbyScreen extends StatelessWidget {
  const OnlineLobbyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A237E), Color(0xFF0D47A1), Color(0xFF006064)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Back Button
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                
                const Spacer(),
                
                // Animated Icon
                Container(
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.construction,
                    size: 80,
                    color: Colors.white,
                  ),
                ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),
                
                const SizedBox(height: 40),
                
                // Title
                const ClashText(
                  text: 'ONLINE MODE',
                  fontSize: 36,
                  color: Colors.white,
                ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3, end: 0),
                
                const SizedBox(height: 20),
                
                // Coming Soon Text
                const ClashText(
                  text: 'COMING SOON!',
                  fontSize: 28,
                  color: Color(0xFFFFD700),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: -0.3, end: 0),
                
                const SizedBox(height: 30),
                
                // Description
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.wifi, color: Colors.white70, size: 40),
                      const SizedBox(height: 15),
                      const Text(
                        'Play with friends online!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'This feature requires Firebase setup.\nWe\'re working hard to bring it to you soon!',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3, end: 0),
                
                const Spacer(),
                
                // Back to Menu Button
                ClashButton(
                  text: 'BACK TO MENU',
                  color: const Color(0xFF2196F3),
                  width: 250,
                  icon: Icons.arrow_back,
                  onPressed: () => Navigator.pop(context),
                ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.5, end: 0),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}