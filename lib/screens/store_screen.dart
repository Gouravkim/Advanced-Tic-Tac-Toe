import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../arena/arena_style.dart';
import '../home/asset_slot.dart';
import '../models/cosmetics.dart';
import '../models/pieces.dart';
import '../services/game_state_service.dart';
import '../services/sound_manager.dart';
import '../ui/chest_dialog.dart';
import '../ui/hero_art.dart';
import '../ui/piece_pair.dart';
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
      length: 4,
      child: RoyalBackground(
        child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: kRoyal,
          foregroundColor: Colors.white,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(collection ? 'MY COLLECTION' : 'ROYAL STORE',
                style: arenaText(24, color: kGold)),
          ),
          actions: [
            GestureDetector(
              onTap: () => _buyDiamonds(context),
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(children: [
                  const _Diamond(size: 24),
                  const SizedBox(width: 4),
                  RollingNumber(profile.gems, style: arenaText(16)),
                  const Icon(Icons.add_circle, color: kGold, size: 18),
                ]),
              ),
            ),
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
            labelPadding: const EdgeInsets.symmetric(horizontal: 2),
            tabs: [
              Tab(child: Text('HEROES', style: arenaText(13))),
              Tab(child: Text('BANNERS', style: arenaText(13))),
              Tab(child: Text('EMOTES', style: arenaText(13))),
              Tab(child: Text('PIECES', style: arenaText(13))),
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
                    // the equipped hero keeps moving, the others stand still
                    art: HeroArt(
                        champion: c,
                        size: 125,
                        animated: profile.champion == c.id),
                    price: c.price,
                    owned: profile.ownedChampions.contains(c.id),
                    equipped: profile.champion == c.id,
                    onTap: () => _previewHero(context, c),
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
            _pieces(context, service),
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

  /// Plays a hero's moods with their voice, then buys or equips them.
  Future<void> _previewHero(BuildContext context, Champion hero) async {
    final service = context.read<GameStateService>();
    final sounds = SoundManager.instance;
    var emotion = HeroEmotion.joy;
    var replay = 0;
    void play(HeroEmotion next) {
      emotion = next;
      replay++;
      HeroArt.restart(hero, next);
      sounds.playHero(hero.id, next.name);
    }

    await sounds.pauseBackgroundMusic();
    if (!context.mounted) return;
    play(HeroEmotion.joy);
    await showRoyalDialog<void>(
      context,
      (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final owned = service.profile.ownedChampions.contains(hero.id);
          final equipped = service.profile.champion == hero.id;

          Future<void> act() async {
            if (equipped) {
              Navigator.pop(dialogContext);
            } else if (owned) {
              await service.equipChampion(hero.id);
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext, '${hero.name} equipped');
              Navigator.pop(dialogContext);
            } else if (await service.buyChampion(hero.id, hero.price)) {
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext, '${hero.name} unlocked');
              setDialogState(() {});
            } else {
              sounds.playInvalidMove();
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext, 'Not enough coins');
            }
          }

          return Center(
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                width: 310,
                padding: const EdgeInsets.all(16),
                decoration: goldFramed(hero.color, radius: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(hero.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: arenaText(22, color: kGold)),
                    HeroArt(
                        key: ValueKey(replay),
                        champion: hero,
                        emotion: emotion,
                        size: 250),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final e in HeroEmotion.values)
                          ArenaButton(
                            width: 120,
                            height: 42,
                            radius: 12,
                            color: e == emotion ? kGoldDark : kNavy,
                            onTap: () => setDialogState(() => play(e)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(e.icon, color: Colors.white, size: 18),
                                const SizedBox(width: 6),
                                Text(e.label, style: arenaText(16)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ArenaButton(
                      width: 220,
                      height: 48,
                      radius: 12,
                      color: const Color(0xFF2E7D32),
                      onTap: act,
                      child: Text(
                          equipped
                              ? 'EQUIPPED'
                              : owned
                                  ? 'EQUIP'
                                  : 'BUY  ${hero.price}',
                          style: arenaText(18)),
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

  static const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: 14,
    crossAxisSpacing: 14,
    childAspectRatio: 0.82,
  );

  Widget _grid(List<Widget> items) => GridView(
        padding: const EdgeInsets.all(14),
        gridDelegate: _gridDelegate,
        children: [
          for (int i = 0; i < items.length; i++)
            PopIn(order: i, child: items[i]),
        ],
      );

  /// Each card is a matched X and O.
  Widget _pieces(BuildContext context, GameStateService service) {
    final profile = service.profile;
    return _grid([
      for (final p in pieceSets)
        if (!collection || profile.ownedPieces.contains(p.id))
          _Item(
            name: p.name,
            color: p.diamonds ? const Color(0xFF4A2C7A) : kRoyal,
            art: PiecePair(set: p, size: 120),
            price: p.price,
            diamonds: p.diamonds,
            owned: profile.ownedPieces.contains(p.id),
            equipped: profile.pieceSet == p.id,
            onTap: () => _previewPiece(context, p),
          ),
    ]);
  }

  /// Shows a design on the tray and on the board, then buys or equips it.
  Future<void> _previewPiece(BuildContext context, PieceSet skin) {
    final service = context.read<GameStateService>();
    return showRoyalDialog<void>(
      context,
      (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final profile = service.profile;
          final owned = profile.ownedPieces.contains(skin.id);
          final equipped = profile.pieceSet == skin.id;

          Widget view(String label, String Function({required bool isX}) art) =>
              Column(children: [
                Text(label, style: arenaText(12)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final isX in [true, false])
                      Image.asset(art(isX: isX),
                          width: 100, height: 100, fit: BoxFit.contain),
                  ],
                ),
              ]);

          Future<void> act() async {
            if (equipped) {
              Navigator.pop(dialogContext);
            } else if (owned) {
              await service.equipPiece(skin);
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext, '${skin.name} equipped');
              Navigator.pop(dialogContext);
            } else if (await service.buyPiece(skin)) {
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext, '${skin.name} unlocked');
              setDialogState(() {}); // the button now offers to equip it
            } else {
              SoundManager.instance.playInvalidMove();
              if (!dialogContext.mounted) return;
              Toast.show(dialogContext,
                  'Not enough ${skin.diamonds ? 'diamonds' : 'coins'}');
            }
          }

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
                    Text(skin.name.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: arenaText(20, color: kGold)),
                    const SizedBox(height: 12),
                    view('IN TRAY', skin.baseArt),
                    view('ON BOARD', skin.boardArt),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ArenaButton(
                          width: 56,
                          height: 46,
                          radius: 12,
                          color: kNavy,
                          onTap: () => Navigator.pop(dialogContext),
                          child: const Icon(Icons.close, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        ArenaButton(
                          width: 170,
                          height: 46,
                          radius: 12,
                          color: const Color(0xFF2E7D32),
                          onTap: act,
                          child: owned
                              ? Text(equipped ? 'EQUIPPED' : 'EQUIP',
                                  style: arenaText(18))
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('BUY ', style: arenaText(18)),
                                    skin.diamonds
                                        ? const _Diamond(size: 20)
                                        : Image.asset(
                                            'assets/images/store/coins.webp',
                                            height: 20),
                                    Text(' ${skin.price}',
                                        style: arenaText(18)),
                                  ],
                                ),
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
  }

  Future<void> _buyDiamonds(BuildContext context) async {
    final service = context.read<GameStateService>();
    final yes = await showRoyalDialog<bool>(
      context,
      (context) => AlertDialog(
        title: const Text('Buy 10 diamonds?'),
        content: const Text('Price: 150 coins'),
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
    if (yes != true || !context.mounted) return;
    if (service.buyDiamonds()) {
      Toast.show(context, '+10 diamonds');
    } else {
      SoundManager.instance.playInvalidMove();
      Toast.show(context, 'Not enough coins');
    }
  }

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
    this.diamonds = false,
  });

  final String name;
  final Color color;
  final Widget art;
  final int price;
  final bool owned;
  final bool equipped;
  final VoidCallback onTap;
  final bool diamonds;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: goldFramed(color),
          // a bright ring and glow mark the item in use
          foregroundDecoration: equipped
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF6CFF7A), width: 4),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name.toUpperCase(),
                  textAlign: TextAlign.center, style: arenaText(14)),
              // shrinks on narrow phones instead of overflowing
              Expanded(
                  child: Center(
                      child: FittedBox(fit: BoxFit.scaleDown, child: art))),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6),
                alignment: Alignment.center,
                decoration: goldFramed(
                    equipped
                        ? const Color(0xFF2E7D32)
                        : owned
                            ? const Color(0xFFB5651D)
                            : kNavy,
                    radius: 10),
                child: owned
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                              equipped
                                  ? Icons.check_circle
                                  : Icons.inventory_2,
                              color: Colors.white,
                              size: 18),
                          const SizedBox(width: 6),
                          Text(equipped ? 'EQUIPPED' : 'OWNED',
                              style: arenaText(14)),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          diamonds
                              ? const _Diamond(size: 20)
                              : Image.asset('assets/images/store/coins.webp',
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

class _Diamond extends StatelessWidget {
  const _Diamond({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
      'assets/images/store/gems.webp',
      width: size * 1.2,
      height: size * 1.2,
      cacheWidth: 96);
}
