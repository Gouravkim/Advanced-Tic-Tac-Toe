import 'package:flutter/material.dart';

/// How the particles of a season move.
enum SeasonFx { sparks, embers, snow, leaves, stars }

const kSeasonLength = 30;

class Season {
  const Season(this.number, this.name, this.color, this.accent, this.fx);

  final int number;
  final String name;
  final Color color; // tints the reward road
  final Color accent; // particles and highlights
  final SeasonFx fx;

  int get firstLevel => (number - 1) * kSeasonLength + 1;
  int get lastLevel => number * kSeasonLength;
}

const seasons = [
  Season(1, 'Royal Castle', Color(0xFF1C4FB8), Color(0xFFFFD54F),
      SeasonFx.sparks),
  Season(2, 'Dragon Fire', Color(0xFF9E2A12), Color(0xFFFF8A3D),
      SeasonFx.embers),
  Season(3, 'Frozen Kingdom', Color(0xFF1F7FA8), Color(0xFFE6F7FF),
      SeasonFx.snow),
  Season(4, 'Enchanted Forest', Color(0xFF1F6B3A), Color(0xFF9BE15D),
      SeasonFx.leaves),
  Season(5, 'Celestial Void', Color(0xFF3B1E78), Color(0xFFC9A6FF),
      SeasonFx.stars),
];

Season seasonOf(int level) =>
    seasons[((level - 1) ~/ kSeasonLength).clamp(0, seasons.length - 1)];
