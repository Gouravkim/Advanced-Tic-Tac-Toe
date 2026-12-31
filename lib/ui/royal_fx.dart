import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/castle_scene.dart';
import '../home/video_wallpaper.dart';
import '../services/game_state_service.dart';

/// Full-screen picture with a soft shade and floating sparks behind [child].
class RoyalBackground extends StatefulWidget {
  const RoyalBackground({
    super.key,
    this.asset,
    this.video,
    required this.child,
    this.shade = 0.2,
  });

  /// Null uses the wallpaper chosen in Settings.
  final String? asset;

  /// A looping video drawn over [asset], which shows while it loads.
  final String? video;
  final Widget child;
  final double shade;

  @override
  State<RoyalBackground> createState() => _RoyalBackgroundState();
}

class _RoyalBackgroundState extends State<RoyalBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  String _chosen(BuildContext context) => context.select<GameStateService,
          bool>((s) => s.profile.selectedWallpaper == 'crimson')
      ? 'assets/images/bg/castle_red.webp'
      : 'assets/images/bg/castle_blue.webp';

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: kNavy),
          if (widget.video case final video?)
            VideoWallpaper(
              asset: video,
              playing: true,
              fallback: Image.asset(widget.asset ?? _chosen(context),
                  fit: BoxFit.cover),
            )
          else
            Image.asset(widget.asset ?? _chosen(context), fit: BoxFit.cover),
          ColoredBox(color: Colors.black.withAlpha((widget.shade * 255).round())),
          IgnorePointer(
            child: RepaintBoundary(
                child: CustomPaint(painter: SparkPainter(_anim))),
          ),
          widget.child,
        ],
      );
}

/// Bounces its child into place. A higher [order] starts later.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    final wait = 60 * order.clamp(0, 8);
    final total = 420 + wait;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(wait / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
    );
  }
}

/// Screen change: the new screen fades in while growing and rising a little.
class RoyalPageTransitions extends PageTransitionsBuilder {
  const RoyalPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.06), end: Offset.zero)
            .animate(curved),
        child: ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

/// A dialog that springs open.
Future<T?> showRoyalDialog<T>(BuildContext context, WidgetBuilder builder) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (context, _, __) => builder(context),
      transitionBuilder: (context, animation, _, child) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
          child: child,
        ),
      ),
    );

/// A number that rolls to its new value.
class RollingNumber extends StatelessWidget {
  const RollingNumber(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value.toDouble()),
        duration: const Duration(milliseconds: 600),
        builder: (context, v, _) => Text('${v.round()}', style: style),
      );
}
