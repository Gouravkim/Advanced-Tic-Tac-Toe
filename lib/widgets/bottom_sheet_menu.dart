import 'package:flutter/material.dart';
import 'dart:ui';

class BottomSheetMenu extends StatefulWidget {
  final Widget child;
  final VoidCallback? onClose;
  final double maxHeight;
  final double minHeight;

  const BottomSheetMenu({
    Key? key,
    required this.child,
    this.onClose,
    this.maxHeight = 0.75,
    this.minHeight = 0.0,
  }) : super(key: key);

  @override
  State<BottomSheetMenu> createState() => _BottomSheetMenuState();
}

class _BottomSheetMenuState extends State<BottomSheetMenu>
    with SingleTickerProviderStateMixin {
  bool _isOpen = true;
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _blurAnimation;
  late Animation<double> _arrowRotation;
  
  double _dragOffset = 0.0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _blurAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _arrowRotation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleSheet() {
    if (_isOpen) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
    setState(() {
      _isOpen = !_isOpen;
    });
  }

  void _onVerticalDragStart(DragStartDetails details) {
    setState(() {
      _isDragging = true;
    });
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
      _dragOffset = _dragOffset.clamp(0.0, 200.0);
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
      if (_dragOffset > 100.0 && _isOpen) {
        _toggleSheet();
      }
      _dragOffset = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = screenHeight * widget.maxHeight;

    return Stack(
      children: [
        // Background with Blur Effect
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 8.0 * _blurAnimation.value,
                sigmaY: 8.0 * _blurAnimation.value,
              ),
              child: Container(
                color: Colors.black.withOpacity(0.3 * _blurAnimation.value),
              ),
            );
          },
        ),

        // Main Content
        widget.child,

        // Bottom Sheet Panel
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final slideOffset = _slideAnimation.value * sheetHeight + _dragOffset;
            
            return Transform.translate(
              offset: Offset(0, slideOffset),
              child: _buildSheetPanel(sheetHeight),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSheetPanel(double sheetHeight) {
    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle with Arrow
          GestureDetector(
            onTap: _toggleSheet,
            onVerticalDragStart: _onVerticalDragStart,
            onVerticalDragUpdate: _onVerticalDragUpdate,
            onVerticalDragEnd: _onVerticalDragEnd,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  // Drag Indicator
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Arrow Button
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF64B5F6)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: AnimatedBuilder(
                      animation: _arrowRotation,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _arrowRotation.value * 3.14159,
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 32,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sheet Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}