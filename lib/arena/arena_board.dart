import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game/game_state.dart';
import '../models/pieces.dart';
import '../services/game_state_service.dart';
import 'arena_controller.dart';

/// Board art with glowing runes, two torches and the 3x3 tap targets.
class ArenaBoard extends StatefulWidget {
  const ArenaBoard({super.key, required this.game});

  final ArenaController game;

  // board art is 1422 x 1106; it is drawn a little wider than the screen
  static const double width = 429;
  static const double height = width * 1106 / 1422;

  @override
  State<ArenaBoard> createState() => _ArenaBoardState();
}

class _ArenaBoardState extends State<ArenaBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  // Each piece keeps an id, so it can slide from its old square to its new one.
  final Map<int, _Piece> _pieces = {}; // square -> piece
  int _nextId = 0;

  void _trackPieces() {
    final board = widget.game.board.board;
    final left = <_Piece>[];
    _pieces.removeWhere((square, piece) {
      final gone = board[square ~/ 3][square % 3].player != piece.player;
      if (gone) left.add(piece);
      return gone;
    });
    for (var square = 0; square < 9; square++) {
      final player = board[square ~/ 3][square % 3].player;
      if (player == null || _pieces.containsKey(square)) continue;
      final from = left.indexWhere((p) => p.player == player);
      _pieces[square] =
          from >= 0 ? left.removeAt(from) : _Piece(_nextId++, player);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const w = ArenaBoard.width;
    const h = ArenaBoard.height;
    const cell = w * 0.163;
    final game = widget.game;
    final board = game.board;
    final line = _winningLine(board);
    _trackPieces();

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/images/game/game_board.png',
                fit: BoxFit.fill, cacheWidth: 1422),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ArenaEffects(_anim)),
            ),
          ),
          for (int r = 0; r < 3; r++)
            for (int c = 0; c < 3; c++)
              Positioned(
                left: w * 0.25 + c * cell,
                top: h * 0.098 + r * cell,
                width: cell,
                height: cell,
                child: _buildCell(r, c, line.contains(r * 3 + c)),
              ),
          // drawn in id order, so a piece keeps its widget while it moves
          for (final entry in _pieces.entries.toList()
            ..sort((a, b) => a.value.id.compareTo(b.value.id)))
            _buildPiece(entry.key, entry.value),
          if (line.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 550),
                  curve: Curves.easeInOut,
                  builder: (context, t, _) => CustomPaint(
                      painter: _WinLine(line.toList()..sort(), t)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCell(int r, int c, bool winning) {
    final game = widget.game;
    final board = game.board;
    final player = board.board[r][c].player;
    final selected = !game.isOver &&
        board.selectedPieceRow == r &&
        board.selectedPieceCol == c;
    final target = !game.isOver && board.canMoveTo(r, c);
    final placeable = game.canHumanPlay &&
        board.phase == GamePhase.placement &&
        game.hasTraySelection &&
        player == null;
    final glow = winning || selected || target;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => game.tapCell(r, c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: glow
              ? const Color(0x55FFD54F)
              : placeable
                  ? const Color(0x22FFD54F)
                  : Colors.transparent,
          border: glow
              ? Border.all(color: const Color(0xFFFFE082), width: 2)
              : null,
          boxShadow: winning
              ? const [BoxShadow(color: Color(0xAAFFC107), blurRadius: 14)]
              : null,
        ),
        child: player == null && target
            ? const Icon(Icons.star, color: Color(0xFFFFE082), size: 26)
            : null,
      ),
    );
  }

  Widget _buildPiece(int square, _Piece piece) {
    const w = ArenaBoard.width;
    const h = ArenaBoard.height;
    const cell = w * 0.163;
    final board = widget.game.board;
    final profile = context.watch<GameStateService>().profile;
    final skin = setById(profile.pieceSet);
    final selected = !widget.game.isOver &&
        board.selectedPieceRow == square ~/ 3 &&
        board.selectedPieceCol == square % 3;

    return AnimatedPositioned(
      key: ValueKey(piece.id),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOutCubic,
      left: w * 0.25 + (square % 3) * cell + 3,
      top: h * 0.098 + (square ~/ 3) * cell + 3,
      width: cell - 6,
      height: cell - 6,
      child: IgnorePointer(
        child: AnimatedScale(
          scale: selected ? 1.18 : 1,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1.8, end: 1), // drops onto the board
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Image.asset(skin.boardArt(isX: piece.player == Player.x),
                cacheWidth: 256),
          ),
        ),
      ),
    );
  }

  Set<int> _winningLine(GameState board) {
    const lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6],
      [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6],
    ];
    Player? at(int i) => board.board[i ~/ 3][i % 3].player;
    for (final l in lines) {
      if (at(l[0]) != null && at(l[0]) == at(l[1]) && at(l[0]) == at(l[2])) {
        return l.toSet();
      }
    }
    return const {};
  }
}

class _Piece {
  _Piece(this.id, this.player);
  final int id;
  final Player player;
}

/// A glowing stroke through the three winning squares, drawn up to [t].
class _WinLine extends CustomPainter {
  _WinLine(this.squares, this.t);
  final List<int> squares;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width * 0.163;
    Offset centre(int i) => Offset(size.width * 0.25 + (i % 3 + 0.5) * cell,
        size.height * 0.098 + (i ~/ 3 + 0.5) * cell);
    final a = centre(squares.first);
    final b = centre(squares.last);
    final reach = (b - a) / (b - a).distance * cell * 0.35;
    final start = a - reach;
    final end = Offset.lerp(start, b + reach, t)!;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        start,
        end,
        stroke(const Color(0xAAFFB300), 18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawLine(start, end, stroke(const Color(0xFFFFD54F), 9));
    canvas.drawLine(start, end, stroke(Colors.white, 3));
  }

  @override
  bool shouldRepaint(_WinLine old) => old.t != t;
}

class _ArenaEffects extends CustomPainter {
  _ArenaEffects(this.anim) : super(repaint: anim);

  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value * 2 * pi;
    _runes(canvas, size, 0.6 + 0.4 * sin(t));

    // left torch: extra blue glow. right torch: gold flame over the blue one.
    _glow(canvas, Offset(size.width * 0.105, size.height * 0.24),
        const Color(0xFF40C4FF), 22 + 3 * sin(t * 3));
    final base = Offset(size.width * 0.886, size.height * 0.29);
    _glow(canvas, base.translate(0, -18), const Color(0xFFFF9800),
        24 + 3 * sin(t * 3 + 1));
    _flame(canvas, base, 27, 48 + 4 * sin(t * 5), const Color(0xFFFF7A00));
    _flame(canvas, base, 17, 33 + 4 * sin(t * 4), const Color(0xFFFFC400));
    _flame(canvas, base, 8, 18 + 2 * sin(t * 6), const Color(0xFFFFF3B0));
  }

  void _glow(Canvas canvas, Offset at, Color color, double radius) {
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..color = color.withAlpha(90)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }

  void _flame(Canvas canvas, Offset base, double w, double h, Color color) {
    final sway = sin(anim.value * 2 * pi * 4) * 3;
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..cubicTo(base.dx - w, base.dy - h * 0.15, base.dx - w * 0.4,
          base.dy - h * 0.6, base.dx + sway, base.dy - h)
      ..cubicTo(base.dx + w * 0.4, base.dy - h * 0.6, base.dx + w,
          base.dy - h * 0.15, base.dx, base.dy);
    canvas.drawPath(path, Paint()..color = color);
  }

  void _runes(Canvas canvas, Size size, double pulse) {
    final paint = Paint()
      ..color = const Color(0xFFFFD36B).withAlpha((110 + 130 * pulse).round())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    final random = Random(7); // fixed seed: same runes on every frame

    void rune(double fx, double fy) {
      final o = Offset(size.width * fx - 3, size.height * fy - 4);
      Offset point() =>
          o + Offset(random.nextInt(3) * 3.0, random.nextInt(3) * 4.0);
      final path = Path()..moveTo(o.dx + 3, o.dy);
      path.lineTo(o.dx + 3, o.dy + 8);
      for (int i = 0; i < 2; i++) {
        final a = point();
        final b = point();
        path
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy);
      }
      canvas.drawPath(path, paint);
    }

    for (double x = 0.28; x < 0.73; x += 0.04) {
      rune(x, 0.060);
    }
    for (final x in const [0.27, 0.31, 0.35, 0.39, 0.61, 0.65, 0.69, 0.73]) {
      rune(x, 0.752);
    }
    for (double y = 0.14; y < 0.68; y += 0.06) {
      rune(0.214, y);
      rune(0.786, y);
    }
  }

  @override
  bool shouldRepaint(_ArenaEffects oldDelegate) => false;
}
