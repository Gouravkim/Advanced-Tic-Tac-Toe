enum GameResult { win, loss, draw }

class GameHistoryEntry {
  final DateTime date;
  final String mode;
  final GameResult result;
  final int coinsEarned;

  GameHistoryEntry({
    required this.date,
    required this.mode,
    required this.result,
    required this.coinsEarned,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'mode': mode,
        'result': result.name,
        'coinsEarned': coinsEarned,
      };

  factory GameHistoryEntry.fromJson(Map<String, dynamic> json) => GameHistoryEntry(
        date: DateTime.parse(json['date']),
        mode: json['mode'],
        result: GameResult.values.firstWhere((e) => e.name == json['result']),
        coinsEarned: json['coinsEarned'],
      );
}