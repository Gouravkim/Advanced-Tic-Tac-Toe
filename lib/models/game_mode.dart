enum GameMode {
  twoPlayer,
  aiEasy,
  aiHard,
  online,
}

extension GameModeExtension on GameMode {
  String get displayName {
    switch (this) {
      case GameMode.twoPlayer:
        return '2 Players';
      case GameMode.aiEasy:
        return 'AI - Easy';
      case GameMode.aiHard:
        return 'AI - Hard';
      case GameMode.online:
        return 'Online Friend';
    }
  }

  String get description {
    switch (this) {
      case GameMode.twoPlayer:
        return 'Play with a friend locally';
      case GameMode.aiEasy:
        return 'Casual AI opponent';
      case GameMode.aiHard:
        return 'Challenge the master AI';
      case GameMode.online:
        return 'Play with friends online';
    }
  }
}