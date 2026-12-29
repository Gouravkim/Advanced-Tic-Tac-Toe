import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_profile.dart';
import '../models/game_history.dart';

class StorageService {
  static const String _profileKey = 'player_profile';
  static const String _historyKey = 'game_history';

  static Future<PlayerProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_profileKey);
    if (json == null) return PlayerProfile();
    return PlayerProfile.fromJson(jsonDecode(json));
  }

  static Future<void> saveProfile(PlayerProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  static Future<List<GameHistoryEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_historyKey);
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.map((e) => GameHistoryEntry.fromJson(e)).toList();
  }

  static Future<void> saveHistory(List<GameHistoryEntry> history) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(history.map((e) => e.toJson()).toList());
    await prefs.setString(_historyKey, json);
  }

  static Future<void> addHistoryEntry(GameHistoryEntry entry) async {
    final history = await loadHistory();
    history.insert(0, entry);
    if (history.length > 50) history.removeLast();
    await saveHistory(history);
  }
}