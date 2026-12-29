import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../utils/app_theme.dart';

class DailyRewardDialog extends StatelessWidget {
  final int dayStreak;
  final int rewardCoins;
  final VoidCallback onClaim;

  const DailyRewardDialog({
    Key? key,
    required this.dayStreak,
    required this.rewardCoins,
    required this.onClaim,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.purple, AppTheme.blue],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.purple.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎁 Daily Reward',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.5, end: 0),
            
            const SizedBox(height: 20),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Day $dayStreak Streak! 🔥',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ).animate().fadeIn(delay: 200.ms),
            
            const SizedBox(height: 30),
            
            Shimmer.fromColors(
              baseColor: AppTheme.gold,
              highlightColor: Colors.amber.shade100,
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.monetization_on, size: 60, color: Colors.white),
                    const SizedBox(height: 10),
                    Text(
                      '+$rewardCoins Coins',
                      style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).scale(),
            
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: onClaim,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.purple,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              child: const Text(
                'Claim Reward',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.5, end: 0),
          ],
        ),
      ),
    );
  }
}