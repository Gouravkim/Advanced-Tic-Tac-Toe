import 'cosmetics.dart';
import 'player_profile.dart';

enum RewardType { coins, gems, chest, emote, hero, banner }

class Reward {
  const Reward(this.type, {this.amount = 0, this.id = ''});

  final RewardType type;
  final int amount; // coins or gems
  final String id; // emote, hero or banner

  String get title => switch (type) {
        RewardType.coins => '$amount COINS',
        RewardType.gems => '$amount GEMS',
        RewardType.chest => 'ROYAL CHEST',
        RewardType.emote => emoteById(id).name.toUpperCase(),
        RewardType.hero => championById(id).name.toUpperCase(),
        RewardType.banner => bannerById(id).name.toUpperCase(),
      };
}

/// What a royal chest contains.
const kChestCoins = 150;
const kChestGems = 10;

const Map<int, Reward> levelRewards = {
  2: Reward(RewardType.coins, amount: 100),
  3: Reward(RewardType.emote, id: 'salute'),
  4: Reward(RewardType.gems, amount: 10),
  5: Reward(RewardType.chest),
  6: Reward(RewardType.banner, id: 'stone'),
  7: Reward(RewardType.coins, amount: 150),
  8: Reward(RewardType.emote, id: 'sneaky'),
  9: Reward(RewardType.gems, amount: 15),
  10: Reward(RewardType.hero, id: 'princess'),
  11: Reward(RewardType.coins, amount: 200),
  12: Reward(RewardType.emote, id: 'facepalm'),
  13: Reward(RewardType.banner, id: 'frost'),
  14: Reward(RewardType.gems, amount: 20),
  15: Reward(RewardType.chest),
  16: Reward(RewardType.emote, id: 'sleeping'),
  17: Reward(RewardType.coins, amount: 250),
  18: Reward(RewardType.banner, id: 'dragon'),
  19: Reward(RewardType.emote, id: 'taunt'),
  20: Reward(RewardType.hero, id: 'ice_knight'),
  21: Reward(RewardType.gems, amount: 25),
  22: Reward(RewardType.emote, id: 'gg'),
  23: Reward(RewardType.banner, id: 'wizard'),
  24: Reward(RewardType.coins, amount: 400),
  25: Reward(RewardType.hero, id: 'dragon_rider'),
  26: Reward(RewardType.emote, id: 'smug'),
  27: Reward(RewardType.gems, amount: 40),
  28: Reward(RewardType.banner, id: 'crown'),
  29: Reward(RewardType.emote, id: 'mindblown'),
  30: Reward(RewardType.hero, id: 'wizard'),
};

class Goal {
  const Goal(this.id, this.title, this.target, this.progress, this.reward);

  final String id;
  final String title;
  final int target;
  final int Function(PlayerProfile) progress;
  final Reward reward;

  bool isDone(PlayerProfile p) => progress(p) >= target;
}

int _wins(PlayerProfile p) => p.wins;
int _games(PlayerProfile p) => p.totalGames;
int _streak(PlayerProfile p) => p.bestStreak;
int _draws(PlayerProfile p) => p.draws;

const achievements = [
  Goal('first_win', 'First Victory', 1, _wins, Reward(RewardType.coins, amount: 50)),
  Goal('wins_10', 'Win 10 battles', 10, _wins, Reward(RewardType.gems, amount: 10)),
  Goal('wins_50', 'Win 50 battles', 50, _wins, Reward(RewardType.chest)),
  Goal('games_25', 'Play 25 battles', 25, _games, Reward(RewardType.coins, amount: 200)),
  Goal('games_100', 'Play 100 battles', 100, _games, Reward(RewardType.gems, amount: 40)),
  Goal('streak_3', 'Win 3 in a row', 3, _streak, Reward(RewardType.coins, amount: 100)),
  Goal('streak_10', 'Win 10 in a row', 10, _streak, Reward(RewardType.chest)),
  Goal('draws_10', 'Draw 10 battles', 10, _draws, Reward(RewardType.gems, amount: 15)),
];
