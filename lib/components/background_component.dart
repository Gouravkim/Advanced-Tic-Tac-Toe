import 'package:flame/components.dart';
import 'dart:ui';

class BackgroundComponent extends PositionComponent {
  @override
  Future<void> onLoad() async {
    super.onLoad();
    anchor = Anchor.center;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
    position = Vector2(size.x / 2, size.y / 2);
  }

  @override
  void render(Canvas canvas) {
    // INTENTIONALLY EMPTY
    // Background is handled entirely by Flutter's Container in game_screen.dart
    // This component renders ZERO pixels to prevent any background split
  }
}