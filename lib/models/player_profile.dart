import 'pieces.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PlayerProfile {
  String name;
  int coins;
  int wins;
  int losses;
  int draws;
  int winStreak;        // 👈 ADD THIS
  int bestStreak;       // 👈 ADD THIS
  String selectedWallpaper;
  String selectedXSymbol;
  String selectedOSymbol;
  List<String> unlockedWallpapers;
  List<String> unlockedXSymbols;
  List<String> unlockedOSymbols;
  DateTime lastLoginDate;  // 👈 ADD THIS
  int dailyRewardStreak;   // 👈 ADD THIS
  String banner;
  List<String> ownedBanners;
  List<String> ownedEmotes;
  String champion;
  List<String> ownedChampions;
  String lastGiftDate; // yyyy-mm-dd of the last free gift
  int gems; // shown to players as diamonds
  List<String> ownedPieces;
  String pieceSet;
  int seenLevel; // highest level already announced
  List<int> claimedLevels;
  List<String> claimedGoals;

  PlayerProfile({
    this.name = 'Player 1',
    this.coins = 100,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.winStreak = 0,      // 👈 ADD THIS
    this.bestStreak = 0,     // 👈 ADD THIS
    this.selectedWallpaper = 'default',
    this.selectedXSymbol = 'default',
    this.selectedOSymbol = 'default',
    List<String>? unlockedWallpapers,
    List<String>? unlockedXSymbols,
    List<String>? unlockedOSymbols,
    DateTime? lastLoginDate,   // 👈 ADD THIS
    this.dailyRewardStreak = 0, // 👈 ADD THIS
    this.banner = 'royal',
    List<String>? ownedBanners,
    List<String>? ownedEmotes,
    this.lastGiftDate = '',
    this.champion = 'blue_king',
    List<String>? ownedChampions,
    this.gems = 0,
    List<String>? ownedPieces,
    this.pieceSet = 'classic',
    this.seenLevel = 1,
    List<int>? claimedLevels,
    List<String>? claimedGoals,
  })  : unlockedWallpapers = unlockedWallpapers ?? ['default'],
        unlockedXSymbols = unlockedXSymbols ?? ['default'],
        unlockedOSymbols = unlockedOSymbols ?? ['default'],
        lastLoginDate = lastLoginDate ?? DateTime.now(),
        ownedBanners = ownedBanners ?? ['royal'],
        ownedEmotes = ownedEmotes ?? ['thumbs', 'laugh', 'cheer'],
        ownedChampions = ownedChampions ?? ['blue_king', 'red_king'],
        ownedPieces = ownedPieces ?? ['classic'],
        claimedLevels = claimedLevels ?? [],
        claimedGoals = claimedGoals ?? [];

  int get xp => wins * 30 + draws * 15 + losses * 5;
  int get level => 1 + xp ~/ 100;
  int get trophies => wins * 30;

  int get totalGames => wins + losses + draws;
  double get winRate => totalGames > 0 ? (wins / totalGames) * 100 : 0;
  
  // 👇 ADD THIS METHOD
  int get comboBonus {
    if (winStreak >= 5) return 50;
    if (winStreak >= 3) return 25;
    if (winStreak >= 2) return 15;
    return 10;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'coins': coins,
    'wins': wins,
    'losses': losses,
    'draws': draws,
    'winStreak': winStreak,        // 👈 ADD THIS
    'bestStreak': bestStreak,      // 👈 ADD THIS
    'selectedWallpaper': selectedWallpaper,
    'selectedXSymbol': selectedXSymbol,
    'selectedOSymbol': selectedOSymbol,
    'unlockedWallpapers': unlockedWallpapers,
    'unlockedXSymbols': unlockedXSymbols,
    'unlockedOSymbols': unlockedOSymbols,
    'lastLoginDate': lastLoginDate.toIso8601String(),  // 👈 ADD THIS
    'dailyRewardStreak': dailyRewardStreak,  // 👈 ADD THIS
    'banner': banner,
    'ownedBanners': ownedBanners,
    'ownedEmotes': ownedEmotes,
    'lastGiftDate': lastGiftDate,
    'champion': champion,
    'ownedChampions': ownedChampions,
    'gems': gems,
    'ownedPieces': ownedPieces,
    'pieceSet': pieceSet,
    'seenLevel': seenLevel,
    'claimedLevels': claimedLevels,
    'claimedGoals': claimedGoals,
  };

  factory PlayerProfile.fromJson(Map<String, dynamic> json) => PlayerProfile(
    name: json['name'] ?? 'Player 1',
    coins: json['coins'] ?? 100,
    wins: json['wins'] ?? 0,
    losses: json['losses'] ?? 0,
    draws: json['draws'] ?? 0,
    winStreak: json['winStreak'] ?? 0,      // 👈 ADD THIS
    bestStreak: json['bestStreak'] ?? 0,    // 👈 ADD THIS
    selectedWallpaper: json['selectedWallpaper'] ?? 'default',
    selectedXSymbol: json['selectedXSymbol'] ?? 'default',
    selectedOSymbol: json['selectedOSymbol'] ?? 'default',
    unlockedWallpapers: List<String>.from(json['unlockedWallpapers'] ?? ['default']),
    unlockedXSymbols: List<String>.from(json['unlockedXSymbols'] ?? ['default']),
    unlockedOSymbols: List<String>.from(json['unlockedOSymbols'] ?? ['default']),
    lastLoginDate: json['lastLoginDate'] != null 
        ? DateTime.parse(json['lastLoginDate']) 
        : DateTime.now(),  // 👈 ADD THIS
    dailyRewardStreak: json['dailyRewardStreak'] ?? 0,  // 👈 ADD THIS
    banner: json['banner'] ?? 'royal',
    ownedBanners: json['ownedBanners'] == null
        ? null
        : List<String>.from(json['ownedBanners']),
    ownedEmotes: json['ownedEmotes'] == null
        ? null
        // the free emotes are always added, also for older saves
        : {...List<String>.from(json['ownedEmotes']), 'thumbs', 'laugh', 'cheer'}
            .toList(),
    champion: json['champion'] ?? 'blue_king',
    ownedChampions: json['ownedChampions'] == null
        ? null
        : List<String>.from(json['ownedChampions']),
    lastGiftDate: json['lastGiftDate'] ?? '',
    gems: json['gems'] ?? 0,
    // older saves stored single pieces; owning either one gives the set
    ownedPieces: {
      'classic',
      for (final id in List<String>.from(json['ownedPieces'] ?? []))
        setById(id).id,
    }.toList(),
    pieceSet: setById(json['pieceSet'] ??
            (json['pieceX'] == 'x_classic' ? json['pieceO'] : json['pieceX']) ??
            'classic')
        .id,
    seenLevel: json['seenLevel'] ?? 1,
    claimedLevels: List<int>.from(json['claimedLevels'] ?? []),
    claimedGoals: List<String>.from(json['claimedGoals'] ?? []),
  );
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final int coinReward;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.coinReward,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'coinReward': coinReward,
    'isUnlocked': isUnlocked,
    'unlockedAt': unlockedAt?.toIso8601String(),
  };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    coinReward: json['coinReward'],
    isUnlocked: json['isUnlocked'] ?? false,
    unlockedAt: json['unlockedAt'] != null 
        ? DateTime.parse(json['unlockedAt']) 
        : null,
  );
}