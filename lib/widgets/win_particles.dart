import 'package:flutter/material.dart';
import 'dart:math';

class WinParticles extends StatefulWidget {
  final Color color;
  
  const WinParticles({Key? key, required this.color}) : super(key: key);

  @override
  State<WinParticles> createState() => _WinParticlesState();
}

class _WinParticlesState extends State<WinParticles> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    // Create particles
    for (int i = 0; i < 50; i++) {
      _particles.add(Particle(
        x: _random.nextDouble() * 400,
        y: _random.nextDouble() * 600,
        vx: (_random.nextDouble() - 0.5) * 10,
        vy: (_random.nextDouble() - 0.5) * 10,
        size: _random.nextDouble() * 8 + 4,
        color: widget.color,
      ));
    }
    
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(400, 600),
          painter: ParticlePainter(_particles, _controller.value),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class Particle {
  double x, y, vx, vy, size;
  Color color;
  
  Particle({required this.x, required this.y, required this.vx, required this.vy, 
            required this.size, required this.color});
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;
  
  ParticlePainter(this.particles, this.progress);
  
  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      particle.x += particle.vx;
      particle.y += particle.vy;
      particle.vy += 0.2; // Gravity
      
      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size * (1 - progress),
        Paint()..color = particle.color.withOpacity(1 - progress),
      );
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}