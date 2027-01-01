import 'package:flutter/foundation.dart';
import '../models/player_profile.dart';
import '../models/game_history.dart';
import '../models/cosmetics.dart';
import '../models/rewards.dart';
import '../models/pieces.dart';
import 'storage_service.dart'; // 👈 THIS LINE IS CRUCIAL! MAKE SURE IT IS HERE


class GameStateService extends ChangeNotifier {
  PlayerProfile _profile = PlayerProfile();
  List<GameHistoryEntry> _history = [];
  bool _isLoading = true;

  PlayerProfile get profile => _profile;
  List<GameHistoryEntry> get history => _history;
  bool get isLoading => _isLoading;

    Future<void> initialize() async {
    _profile = await StorageService.loadProfile();
    
    // 👇 FIX CORRUPTED WALLPAPER PATH
    // If the saved wallpaper contains a drive letter (:) or slashes, it's a broken Windows path.
    if (_profile.selectedWallpaper.isEmpty || 
        _profile.selectedWallpaper.contains(':') || 
        _profile.selectedWallpaper.contains('\\')) {
      
      _profile.selectedWallpaper = 'default';
      await StorageService.saveProfile(_profile);
    }

    _history = await StorageService.loadHistory();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateProfile(PlayerProfile newProfile) async {
    _profile = newProfile;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> addCoins(int amount) async {
    _profile.coins += amount;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> recordGameResult(String mode, GameResult result) async {
    int coinsEarned = 0;
    
    switch (result) {
      case GameResult.win:
        _profile.wins++;
        _profile.winStreak++;
        if (_profile.winStreak > _profile.bestStreak) {
          _profile.bestStreak = _profile.winStreak;
        }
        coinsEarned = _profile.comboBonus;
        break;
      case GameResult.loss:
        _profile.losses++;
        _profile.winStreak = 0;
        coinsEarned = 2;
        break;
      case GameResult.draw:
        _profile.draws++;
        coinsEarned = 5;
        break;
    }

    _profile.coins += coinsEarned;
    
    final entry = GameHistoryEntry(
      date: DateTime.now(),
      mode: mode,
      result: result,
      coinsEarned: coinsEarned,
    );

    _history.insert(0, entry);
    if (_history.length > 50) _history.removeLast();

    await StorageService.saveProfile(_profile);
    await StorageService.saveHistory(_history);
    notifyListeners();
  }

  Future<void> unlockItem(String itemId, int price, String type) async {
    if (_profile.coins < price) return;

    _profile.coins -= price;
    
    switch (type) {
      case 'wallpaper':
        _profile.unlockedWallpapers.add(itemId);
        break;
      case 'x_symbol':
        _profile.unlockedXSymbols.add(itemId);
        break;
      case 'o_symbol':
        _profile.unlockedOSymbols.add(itemId);
        break;
    }

    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> selectWallpaper(String wallpaperId) async {
    _profile.selectedWallpaper = wallpaperId;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> selectXSymbol(String symbolId) async {
    _profile.selectedXSymbol = symbolId;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> selectOSymbol(String symbolId) async {
    _profile.selectedOSymbol = symbolId;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    _profile.name = name;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  // 👇 ADDED THESE NEW METHODS
  Future<bool> checkTutorialSeen() async {
    return _profile.totalGames > 0;
  }

  Future<bool> checkDailyReward() async {
    final now = DateTime.now();
    final lastLogin = _profile.lastLoginDate;
    
    if (now.year > lastLogin.year || 
        now.month > lastLogin.month || 
        now.day > lastLogin.day) {
      
      final difference = now.difference(lastLogin).inDays;
      if (difference == 1) {
        _profile.dailyRewardStreak++;
      } else if (difference > 1) {
        _profile.dailyRewardStreak = 1;
      }
      
      _profile.lastLoginDate = now;
      await StorageService.saveProfile(_profile);
      notifyListeners();
      return true;
    }
    
    return false;
  }

  Future<void> claimDailyReward() async {
    int reward = 25;
    if (_profile.dailyRewardStreak >= 7) reward = 100;
    else if (_profile.dailyRewardStreak >= 5) reward = 75;
    else if (_profile.dailyRewardStreak >= 3) reward = 50;
    
    await addCoins(reward);
  }

  List<int> get readyLevels => [
        for (final level in levelRewards.keys)
          if (level <= _profile.level &&
              !_profile.claimedLevels.contains(level))
            level,
      ];

  List<Goal> get readyGoals => [
        for (final g in achievements)
          if (g.isDone(_profile) && !_profile.claimedGoals.contains(g.id)) g,
      ];

  /// Levels whose bonus piece is waiting.
  List<int> get readyPieces => [
        for (final level in levelPieces.keys)
          if (level <= _profile.level &&
              !_profile.claimedGoals.contains('lv_$level'))
            level,
      ];

  int get claimable => _isLoading
      ? 0
      : readyLevels.length + readyGoals.length + readyPieces.length;

  Reward? claimPiece(int level) {
    if (_isLoading || !readyPieces.contains(level)) return null;
    _profile.claimedGoals.add('lv_$level');
    return _grant(levelPieces[level]!);
  }

  Future<bool> buyPiece(PieceSet skin) async {
    if (_isLoading || _profile.ownedPieces.contains(skin.id)) return false;
    if (skin.diamonds) {
      if (_profile.gems < skin.price) return false;
      _profile.gems -= skin.price;
    } else {
      if (_profile.coins < skin.price) return false;
      _profile.coins -= skin.price;
    }
    _profile.ownedPieces.add(skin.id);
    notifyListeners();
    await StorageService.saveProfile(_profile);
    return true;
  }

  Future<void> equipPiece(PieceSet skin) async {
    if (_isLoading || !_profile.ownedPieces.contains(skin.id)) return;
    _profile.pieceSet = skin.id;
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }

  /// Trades 150 coins for 10 diamonds.
  bool buyDiamonds() {
    if (_isLoading || _profile.coins < 150) return false;
    _profile.coins -= 150;
    _profile.gems += 10;
    notifyListeners();
    StorageService.saveProfile(_profile);
    return true;
  }

  /// Returns what was actually given, or null if it cannot be claimed.
  Reward? claimLevel(int level) {
    if (_isLoading || !readyLevels.contains(level)) return null;
    _profile.claimedLevels.add(level);
    return _grant(levelRewards[level]!);
  }

  Reward? claimGoal(Goal goal) {
    if (_isLoading || !readyGoals.contains(goal)) return null;
    _profile.claimedGoals.add(goal.id);
    return _grant(goal.reward);
  }

  Reward _grant(Reward reward) {
    var given = reward;
    // something already owned is paid out as coins instead
    Reward unlock(List<String> owned, int price) {
      if (owned.contains(reward.id)) {
        final coins = price > 200 ? price ~/ 2 : 100;
        _profile.coins += coins;
        return Reward(RewardType.coins, amount: coins);
      }
      owned.add(reward.id);
      return reward;
    }

    switch (reward.type) {
      case RewardType.coins:
        _profile.coins += reward.amount;
      case RewardType.gems:
        _profile.gems += reward.amount;
      case RewardType.chest:
        _profile.coins += kChestCoins;
        _profile.gems += kChestGems;
      case RewardType.emote:
        given = unlock(_profile.ownedEmotes, emoteById(reward.id).price);
      case RewardType.hero:
        given = unlock(_profile.ownedChampions, championById(reward.id).price);
      case RewardType.banner:
        given = unlock(_profile.ownedBanners, bannerById(reward.id).price);
      case RewardType.piece:
        final skin = setById(reward.id);
        given = unlock(_profile.ownedPieces,
            skin.diamonds ? skin.price * 10 : skin.price);
    }
    notifyListeners();
    StorageService.saveProfile(_profile);
    return given;
  }

  /// Trades 10 gems for 100 coins.
  bool exchangeGems() {
    if (_isLoading || _profile.gems < 10) return false;
    _profile.gems -= 10;
    _profile.coins += 100;
    notifyListeners();
    StorageService.saveProfile(_profile);
    return true;
  }

  bool get hasNewLevel => !_isLoading && _profile.level > _profile.seenLevel;

  void markLevelSeen() {
    _profile.seenLevel = _profile.level;
    StorageService.saveProfile(_profile);
  }

  static const int giftCoins = 100;

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  bool get canClaimGift => !_isLoading && _profile.lastGiftDate != _today;

  Future<void> claimGift() async {
    if (!canClaimGift) return;
    _profile.lastGiftDate = _today;
    await addCoins(giftCoins);
  }

  /// Buys a banner or emote. Returns false if it cannot be bought.
  Future<bool> buyCosmetic(String id, int price, {required bool isBanner}) async {
    final owned = isBanner ? _profile.ownedBanners : _profile.ownedEmotes;
    if (_isLoading || owned.contains(id) || _profile.coins < price) return false;
    _profile.coins -= price;
    owned.add(id);
    notifyListeners();
    await StorageService.saveProfile(_profile);
    return true;
  }

  Future<bool> buyChampion(String id, int price) async {
    final owned = _profile.ownedChampions;
    if (_isLoading || owned.contains(id) || _profile.coins < price) return false;
    _profile.coins -= price;
    owned.add(id);
    notifyListeners();
    await StorageService.saveProfile(_profile);
    return true;
  }

  Future<void> equipChampion(String id) async {
    if (!_profile.ownedChampions.contains(id)) return;
    _profile.champion = id;
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }

  Future<void> equipBanner(String id) async {
    if (!_profile.ownedBanners.contains(id)) return;
    _profile.banner = id;
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }
}
