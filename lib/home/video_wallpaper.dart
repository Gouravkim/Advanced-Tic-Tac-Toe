import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Muted looping video that fills the screen. [fallback] stays visible until
/// the video is ready, or if this platform cannot play it (e.g. Windows).
class VideoWallpaper extends StatefulWidget {
  const VideoWallpaper({
    super.key,
    required this.asset,
    required this.playing,
    required this.fallback,
  });

  final String asset;
  final bool playing;
  final Widget fallback;

  @override
  State<VideoWallpaper> createState() => _VideoWallpaperState();
}

class _VideoWallpaperState extends State<VideoWallpaper> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final controller = VideoPlayerController.asset(
      widget.asset,
      // do not interrupt the game's music
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    try {
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(true);
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
      if (widget.playing) await controller.play();
    } catch (e) {
      debugPrint('Video wallpaper unavailable: $e');
      await controller.dispose();
    }
  }

  @override
  void didUpdateWidget(VideoWallpaper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playing != widget.playing) {
      widget.playing ? _controller?.play() : _controller?.pause();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.fallback;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}
