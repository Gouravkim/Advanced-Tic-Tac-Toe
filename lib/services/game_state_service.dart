import 'package:flutter/foundation.dart';
import '../models/player_profile.dart';
import '../models/game_history.dart';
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
