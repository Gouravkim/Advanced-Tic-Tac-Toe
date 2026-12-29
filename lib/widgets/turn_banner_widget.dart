import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TurnBannerWidget extends StatelessWidget {
  final String playerName;

  const TurnBannerWidget({
    Key? key,
    required this.playerName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 220, // Slightly reduced from 240
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Banner Image
          Image.asset(
            'assets/images/game/turn_banner.png',
            width: 750,
            height: 220, // Reduced from 240
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 750,
                height: 220,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFFD700), width: 3),
                ),
              );
            },
          ),

          // Text - positioned higher
          Positioned(
            top: 75, // Adjusted upward from 85
            child: Text(
              "$playerName'S TURN",
              textAlign: TextAlign.center,
              style: GoogleFonts.luckiestGuy(
                fontSize: 30,
                color: Colors.white,
                letterSpacing: 2,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.7),
                    offset: const Offset(0, 4),
                    blurRadius: 8,
                  ),
                  Shadow(
                    color: const Color(0xFFFFD700).withOpacity(0.5),
                    offset: const Offset(0, -1),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}