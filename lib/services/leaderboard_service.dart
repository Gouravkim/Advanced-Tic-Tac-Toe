import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/player_profile.dart';

class LeaderboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> uploadScore(PlayerProfile profile) async {
    await _firestore.collection('leaderboard').doc(profile.userId).set({
      'name': profile.name,
      'userId': profile.userId,
      'wins': profile.wins,
      'winRate': profile.winRate,
      'bestStreak': profile.bestStreak,
      'coins': profile.coins,
      'totalGames': profile.totalGames,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<Map<String, dynamic>>> getTopPlayers({int limit = 10}) async {
    final snapshot = await _firestore
        .collection('leaderboard')
        .orderBy('wins', descending: true)
        .orderBy('winRate', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  Future<Map<String, dynamic>?> getPlayerRank(String userId) async {
    final snapshot = await _firestore
        .collection('leaderboard')
        .orderBy('wins', descending: true)
        .get();

    int rank = 1;
    for (var doc in snapshot.docs) {
      if (doc.id == userId) {
        return {
          'rank': rank,
          'data': doc.data(),
        };
      }
      rank++;
    }
    return null;
  }
}