import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../models/game_history.dart';
import '../services/game_state_service.dart';
import '../ui/royal_fx.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final history = context.watch<GameStateService>().history;
    return RoyalBackground(
      asset: 'assets/images/bg/quilt.webp',
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: kRoyal,
          foregroundColor: Colors.white,
          title: Text('BATTLE LOG', style: arenaText(24, color: kGold)),
        ),
        body: history.isEmpty
            ? Center(child: Text('NO BATTLES YET', style: arenaText(22)))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: history.length,
                itemBuilder: (context, index) => PopIn(
                  order: index < 8 ? index : 0,
                  child: _HistoryTile(entry: history[index]),
                ),
              ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final GameHistoryEntry entry;

  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final color = switch (entry.result) {
      GameResult.win => const Color(0xFF2E7D32),
      GameResult.loss => const Color(0xFF8E1F26),
      GameResult.draw => kRoyal,
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: goldFramed(color),
      child: Row(
        children: [
          Icon(_getResultIcon(), color: kGold, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.mode.toUpperCase(), style: arenaText(16)),
                Text(_formatDate(entry.date),
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_getResultText(), style: arenaText(20, color: kGold)),
              Row(
                children: [
                  Image.asset('assets/images/store/coins.webp', height: 18),
                  const SizedBox(width: 4),
                  Text('+${entry.coinsEarned}', style: arenaText(13)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getResultIcon() {
    switch (entry.result) {
      case GameResult.win:
        return Icons.emoji_events;
      case GameResult.loss:
        return Icons.close;
      case GameResult.draw:
        return Icons.handshake;
    }
  }

  String _getResultText() {
    switch (entry.result) {
      case GameResult.win:
        return 'WIN';
      case GameResult.loss:
        return 'LOSS';
      case GameResult.draw:
        return 'DRAW';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    
    return '${date.day}/${date.month}/${date.year}';
  }
}
