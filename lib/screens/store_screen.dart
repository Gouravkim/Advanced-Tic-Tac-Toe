import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/chest_dialog.dart';
import '../ui/royal_fx.dart';
import '../ui/toast.dart';

/// The store, or (with [collection]) only the items you already own.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key, this.collection = false});

  final bool collection;

  @override
  Widget build(BuildContext context) {
    final service = context.watch<GameStateService>();
    final profile = service.profile;

    return DefaultTabController(
      length: 3,
      child: RoyalBackground(
        child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: kRoyal,
          foregroundColor: Colors.white,
          title: Text(collection ? 'MY COLLECTION' : 'ROYAL STORE',
              style: arenaText(24, color: kGold)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(children: [
                Image.asset('assets/images/store/coins.webp', height: 30),
                const SizedBox(width: 6),
                RollingNumber(profile.coins, style: arenaText(16)),
              ]),
            ),
          ],
          bottom: TabBar(
            indicatorColor: kGold,
            tabs: [
              Tab(child: Text('HEROES', style: arenaText(15))),
              Tab(child: Text('BANNERS', style: arenaText(15))),
              Tab(child: Text('EMOTES', style: arenaText(15))),
            ],
          ),
        ),
        body: Column(
          children: [
            if (!collection) _giftCard(context, service),
            Expanded(child: TabBarView(
          children: [
            _grid([
              for (final c in champions)
                if (!collection || profile.ownedChampions.contains(c.id))
                  _Item(
                    name: c.name,
                    color: c.color,
                    art: AssetSlot(
                      path: c.art,
                      width: 110,
                      height: 110,
                      fallback: const Icon(Icons.shield, color: kGold, size: 60),
                    ),
                    price: c.price,
                    owned: profile.ownedChampions.contains(c.id),
                    equipped: profile.champion == c.id,
                    onTap: () => profile.ownedChampions.contains(c.id)
                        ? _equip(context, c.name, () => service.equipChampion(c.id))
                        : _buy(context, c.name, c.price,
                            () => service.buyChampion(c.id, c.price)),
                  ),
            ]),
            _grid([
              for (final b in banners)
                if (!collection || profile.ownedBanners.contains(b.id))
                  _Item(
                    name: b.name,
                    color: b.color,
                    art: BannerAvatar(banner: b, size: 80),
                    price: b.price,
                    owned: profile.ownedBanners.contains(b.id),
                    equipped: profile.banner == b.id,
                    onTap: () => profile.ownedBanners.contains(b.id)
                        ? _equip(context, b.name, () => service.equipBanner(b.id))
                        : _buy(context, b.name, b.price,
                            () => service.buyCosmetic(b.id, b.price, isBanner: true)),
                  ),
            ]),
            _grid([
              for (final e in emotes)
                if (!collection || profile.ownedEmotes.contains(e.id))
                  _Item(
                    name: e.name,
                    color: kRoyal,
                    art: EmoteArt(emote: e, size: 80),
                    price: e.price,
                    owned: profile.ownedEmotes.contains(e.id),
                    equipped: false,
                    onTap: () => _previewEmote(context, e),
                  ),
            ]),
          ],
        )),
          ],
        ),
      ),
    ));
  }

  Widget _giftCard(BuildContext context, GameStateService service) {
    final ready = service.canClaimGift;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      padding: const EdgeInsets.all(8),
      decoration: goldFramed(const Color(0xFF4A2C7A)),
      child: Row(
        children: [
          Image.asset('assets/images/store/chest.webp', height: 64),
          const SizedBox(width: 10),
          Expanded(
            child: Text('DAILY CHEST\n${GameStateService.giftCoins} COINS',
                style: arenaText(15)),
          ),
          ArenaButton(
            width: 92,
            height: 42,
            radius: 10,
            color: ready ? const Color(0xFF2E7D32) : const Color(0xFF4B5058),
            onTap: () {
              if (ready) showChestOpening(context);
            },
            child: Text(ready ? 'CLAIM' : 'CLAIMED', style: arenaText(14)),
          ),
          const SizedBox(width: 4),
          Image.asset('assets/images/store/gems.webp', height: 48),
        ],
      ),
    );
  }

  void _equip(BuildContext context, String name, Future<void> Function() equip) {
    equip();
    Toast.show(context, '$name equipped');
  }

  /// Plays the emote with its sound; locked ones can be bought from here.
  Future<void> _previewEmote(BuildContext context, Emote emote) async {
    final service = context.read<GameStateService>();
    final sounds = SoundManager.instance;
    var replay = 0;
    void play() {
      EmoteArt.restart(emote);
      sounds.playEmote(emote.id);
    }

    await sounds.pauseBackgroundMusic();
    if (!context.mounted) return;
    play();
    await showRoyalDialog<void>(
      context,
      (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final owned = service.profile.ownedEmotes.contains(emote.id);
          return Center(
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: 290,
                padding: const EdgeInsets.all(16),
                decoration: goldFramed(kRoyal, radius: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emote.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: arenaText(22, color: kGold)),
                    const SizedBox(height: 10),
                    EmoteArt(
                        key: ValueKey(replay),
                        emote: emote,
                        size: 220,
                        animated: true),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ArenaButton(
                          width: 56,
                          height: 46,
                          radius: 12,
                          color: kNavy,
                          onTap: () {
                            play();
                            setDialogState(() => replay++);
                          },
                          child:
                              const Icon(Icons.volume_up, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        ArenaButton(
                          width: 170,
                          height: 46,
                          radius: 12,
                          color: const Color(0xFF2E7D32),
                          onTap: () async {
                            if (owned) {
                              Navigator.pop(dialogContext);
                            } else if (service.profile.coins < emote.price) {
                              sounds.playInvalidMove();
                              Toast.show(dialogContext, 'Not enough coins');
                            } else {
                              Toast.show(dialogContext, '${emote.name} unlocked');
                              Navigator.pop(dialogContext);
                              await service.buyCosmetic(emote.id, emote.price,
                                  isBanner: false);
                            }
                          },
                          child: Text(owned ? 'CLOSE' : 'BUY  ${emote.price}',
                              style: arenaText(18)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    await sounds.stopEmote();
    await sounds.resumeBackgroundMusic();
  }

  Widget _grid(List<Widget> items) => GridView.count(
        padding: const EdgeInsets.all(14),
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.82,
        children: [
          for (int i = 0; i < items.length; i++)
            PopIn(order: i, child: items[i]),
        ],
      );

  Future<void> _buy(BuildContext context, String name, int price,
      Future<bool> Function() purchase) async {
    final service = context.read<GameStateService>();
    if (service.profile.coins < price) {
      SoundManager.instance.playInvalidMove();
      Toast.show(context, 'Not enough coins');
      return;
    }
    final yes = await showRoyalDialog<bool>(
      context,
      (context) => AlertDialog(
        title: Text('Buy $name?'),
        content: Text('Price: $price coins'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Buy')),
        ],
      ),
    );
    if (yes == true && await purchase() && context.mounted) {
      Toast.show(context, '$name unlocked');
    }
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.name,
    required this.color,
    required this.art,
    required this.price,
    required this.owned,
    required this.equipped,
    required this.onTap,
  });

  final String name;
  final Color color;
  final Widget art;
  final int price;
  final bool owned;
  final bool equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: goldFramed(color),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name.toUpperCase(),
                  textAlign: TextAlign.center, style: arenaText(14)),
              art,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                alignment: Alignment.center,
                decoration: goldFramed(
                    owned ? const Color(0xFF2E7D32) : kNavy,
                    radius: 10),
                child: owned
                    ? Text(equipped ? 'EQUIPPED' : 'OWNED',
                        style: arenaText(14))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/store/coins.webp',
                              height: 20),
                          const SizedBox(width: 6),
                          Text('$price', style: arenaText(14)),
                        ],
                      ),
              ),
            ],
          ),
        ),
      );
}
