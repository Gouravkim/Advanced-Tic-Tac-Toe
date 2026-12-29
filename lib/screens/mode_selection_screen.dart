import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_mode.dart';
import '../widgets/clash_ui.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({Key? key}) : super(key: key);

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen>
    with SingleTickerProviderStateMixin {
  GameMode _selectedMode = GameMode.twoPlayer;
  bool _isPanelVisible = false;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  double _dragOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));
    
    // Show panel after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        _isPanelVisible = true;
      });
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _closePanel() {
    _animationController.reverse().then((_) {
      if (mounted) {
        Navigator.pop(context, _selectedMode);
      }
    });
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
      _dragOffset = _dragOffset.clamp(0.0, 400.0);
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > 200.0) {
      _closePanel();
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final panelHeight = screenHeight * 0.80; // 80% of screen

        return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Blur Effect for the Home Screen behind
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
            child: Container(
              color: Colors.black.withOpacity(0.2), // Slight dim
            ),
          ),

          // 2. The Sliding Panel
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                // ... (your AnimatedBuilder and bottom sheet code)
                
                // Bottom Sheet Panel
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
  0, 
  _slideAnimation.value.dy * panelHeight + _dragOffset
),
                      child: Opacity(
                        opacity: _fadeAnimation.value,
                        child: _buildBottomSheet(panelHeight),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet(double panelHeight) {
    return Container(
      height: panelHeight,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1976D2),
            Color(0xFF1565C0),
            Color(0xFF0D47A1),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Down Arrow Button
          _buildHeader(),
          
          const SizedBox(height: 20),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Competitive Modes Section
                  _buildSectionTitle('COMPETITIVE MODES'),
                  _buildModeCard(
                    mode: GameMode.twoPlayer,
                    title: 'CLASSIC 1V1',
                    subtitle: 'Play with a friend locally',
                    icon: Icons.shield,
                    color: const Color(0xFF7B1FA2),
                    imagePath: 'assets/images/modes/2player.png',
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Classic Modes Section
                  _buildSectionTitle('CLASSIC MODES'),
                  _buildModeCard(
                    mode: GameMode.aiEasy,
                    title: 'AI - EASY',
                    subtitle: 'Practice against easy AI',
                    icon: Icons.smart_toy,
                    color: const Color(0xFF4CAF50),
                    imagePath: 'assets/images/modes/playwithai.png',
                  ),
                  const SizedBox(height: 12),
                  _buildModeCard(
                    mode: GameMode.aiHard,
                    title: 'AI - HARD',
                    subtitle: 'Challenge the master AI',
                    icon: Icons.psychology,
                    color: const Color(0xFFF44336),
                    imagePath: 'assets/images/modes/playwithai.png',
                  ),
                  const SizedBox(height: 12),
                  _buildModeCard(
                    mode: GameMode.online,
                    title: 'ONLINE FRIEND',
                    subtitle: 'Play with friends online',
                    icon: Icons.language,
                    color: const Color(0xFF2196F3),
                    imagePath: 'assets/images/modes/playonline.png',
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Confirm Button
                  ClashButton(
                    text: 'SELECT MODE',
                    color: const Color(0xFFFFD700),
                    width: 280,
                    icon: Icons.check_circle,
                    onPressed: _closePanel,
                  ),
                  
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF42A5F5), Color(0xFF64B5F6)],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // Down Arrow Button
          GestureDetector(
            onTap: _closePanel,
            onVerticalDragUpdate: _onVerticalDragUpdate,
            onVerticalDragEnd: _onVerticalDragEnd,
            child: Container(
              width: 80,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF90CAF9)],
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          
          const SizedBox(height: 10),
          
          // Title
          Text(
            'Game Modes',
            style: GoogleFonts.luckiestGuy(
              fontSize: 28,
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
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Text(
        title,
        style: GoogleFonts.luckiestGuy(
          fontSize: 16,
          color: Colors.white.withOpacity(0.9),
          letterSpacing: 1.2,
          shadows: [
            Shadow(
              color: Colors.black.withOpacity(0.5),
              offset: const Offset(0, 2),
              blurRadius: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required GameMode mode,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String imagePath,
  }) {
    final isSelected = _selectedMode == mode;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMode = mode;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [color.withOpacity(0.9), color]
                : [Colors.white.withOpacity(0.15), Colors.white.withOpacity(0.08)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.3),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? color.withOpacity(0.5) 
                  : Colors.black.withOpacity(0.2),
              blurRadius: isSelected ? 15 : 8,
              spreadRadius: isSelected ? 2 : 0,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Mode Image/Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withOpacity(0.2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(icon, size: 40, color: Colors.white);
                  },
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // Mode Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.luckiestGuy(
                      fontSize: 20,
                      color: Colors.white,
                      letterSpacing: 1,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(0, 2),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Selection Indicator
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
              ),
              child: Icon(
                isSelected ? Icons.check : Icons.close,
                color: isSelected ? color : Colors.white.withOpacity(0.5),
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}