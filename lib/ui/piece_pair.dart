import 'package:flutter/material.dart';

import '../models/pieces.dart';

/// The X and O of a set, overlapped inside a square.
class PiecePair extends StatelessWidget {
  const PiecePair({super.key, required this.set, required this.size});

  final PieceSet set;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget art(bool isX) => Image.asset(set.baseArt(isX: isX),
        width: size * 0.62,
        height: size * 0.62,
        cacheWidth: 256,
        fit: BoxFit.contain);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(children: [
        Align(alignment: Alignment.centerLeft, child: art(true)),
        Align(alignment: Alignment.centerRight, child: art(false)),
      ]),
    );
  }
}
