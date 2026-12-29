import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

// 1. Clash Royale Style Text
class ClashText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final TextAlign textAlign;

  const ClashText({
    Key? key,
    required this.text,
    this.fontSize = 24,
    this.color = Colors.white,
    this.textAlign = TextAlign.center,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      style: GoogleFonts.luckiestGuy(
        fontSize: fontSize,
        color: color,
        letterSpacing: 1.2,
        shadows: [
          Shadow(
            offset: const Offset(0, 4),
            blurRadius: 0,
            color: Colors.black.withOpacity(0.6),
          ),
          Shadow(
            offset: const Offset(0, 2),
            blurRadius: 0,
            color: Colors.black.withOpacity(0.4),
          ),
        ],
      ),
    );
  }
}

// 2. 3D "Chunky" Clash Button
class ClashButton extends StatefulWidget {
  final String text;
  final Color color;
  final VoidCallback onPressed;
  final IconData? icon;
  final double width;

  const ClashButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.color = const Color(0xFF4CAF50), // Default Green
    this.icon,
    this.width = 200,
  }) : super(key: key);

  @override
  State<ClashButton> createState() => _ClashButtonState();
}

class _ClashButtonState extends State<ClashButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: widget.width,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                offset: const Offset(0, 8),
                blurRadius: 4,
              ),
            ],
          ),
          child: Stack(
            children: [
              // 3D Extrusion (Bottom part)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 50,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black.withOpacity(0.3), width: 2),
                  ),
                ),
              ),
              // Button Face (Top part)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: _isPressed ? 0 : 10,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        widget.color.withOpacity(0.9),
                        widget.color,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 28),
                        const SizedBox(width: 10),
                      ],
                      ClashText(
                        text: widget.text,
                        fontSize: 22,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. Wood/Stone Panel (Like a card or menu background)
class ClashPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const ClashPanel({Key? key, required this.child, this.padding = const EdgeInsets.all(20)}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8B5A2B), Color(0xFF5C3A1E)], // Wood texture simulation
        ),
        border: Border.all(color: const Color(0xFF3E2712), width: 4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            offset: const Offset(0, 6),
            blurRadius: 8,
          ),
          const BoxShadow(
            color: Color(0xFFFFD700), // Gold inner glow
            offset: Offset(0, -2),
            blurRadius: 4,
            spreadRadius: -2,
          ),
        ],
      ),
      child: child,
    );
  }
}

// 4. Gold Coin Display
class ClashCoinDisplay extends StatelessWidget {
  final int coins;

  const ClashCoinDisplay({Key? key, required this.coins}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [Color(0xFFFFE082), Color(0xFFFFB300)],
              ),
              boxShadow: [BoxShadow(color: Color(0xFFFFB300), blurRadius: 4)],
            ),
            child: const Icon(Icons.monetization_on, size: 16, color: Color(0xFF5D4037)),
          ),
          const SizedBox(width: 8),
          ClashText(text: '$coins', fontSize: 18, color: const Color(0xFFFFE082)),
        ],
      ),
    );
  }
}