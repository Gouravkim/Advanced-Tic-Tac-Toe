import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kGold = Color(0xFFFFC83D);
const kGoldDark = Color(0xFFB7741A);
const kRoyal = Color(0xFF1C4FB8);
const kNavy = Color(0xFF0B2A66);

TextStyle arenaText(double size, {Color color = Colors.white}) =>
    GoogleFonts.luckiestGuy(
      fontSize: size,
      color: color,
      letterSpacing: 0.8,
      shadows: const [Shadow(color: Colors.black87, offset: Offset(0, 2))],
    );

BoxDecoration goldFramed(Color fill, {double radius = 14}) => BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(fill, Colors.white, 0.28)!, fill],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: kGold, width: 2.5),
      boxShadow: const [
        BoxShadow(color: Colors.black45, offset: Offset(0, 4), blurRadius: 4),
      ],
    );

class ArenaButton extends StatefulWidget {
  const ArenaButton({
    super.key,
    required this.onTap,
    required this.child,
    this.color = kRoyal,
    this.width = 46,
    this.height = 46,
    this.radius = 23,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final double width;
  final double height;
  final double radius;

  @override
  State<ArenaButton> createState() => _ArenaButtonState();
}

class _ArenaButtonState extends State<ArenaButton> {
  bool _down = false;

  void _press(bool down) => setState(() => _down = down);

  // squashes while held and springs back on release
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        child: AnimatedScale(
          scale: _down ? 0.9 : 1,
          duration: Duration(milliseconds: _down ? 70 : 260),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: Container(
            width: widget.width,
            height: widget.height,
            alignment: Alignment.center,
            decoration: goldFramed(widget.color, radius: widget.radius),
            child: widget.child,
          ),
        ),
      );
}
