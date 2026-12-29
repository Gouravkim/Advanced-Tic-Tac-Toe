import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/game_state_service.dart';
import '../models/shop_item.dart';
import '../widgets/coin_display.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.grey.shade900, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Shop',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const CoinDisplay(),
                  ],
                ),
              ),
              TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).primaryColor,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                tabs: const [
                  Tab(text: 'Wallpapers'),
                  Tab(text: 'X Symbols'),
                  Tab(text: 'O Symbols'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _ShopGrid(items: ShopCatalog.wallpapers, type: 'wallpaper'),
                    _ShopGrid(items: ShopCatalog.xSymbols, type: 'x_symbol'),
                    _ShopGrid(items: ShopCatalog.oSymbols, type: 'o_symbol'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShopGrid extends StatelessWidget {
  final List<ShopItem> items;
  final String type;

  const _ShopGrid({required this.items, required this.type});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameStateService>(
      builder: (context, service, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.85,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final isUnlocked = _isUnlocked(service, item.id);
            final isSelected = _isSelected(service, item.id);

            return GestureDetector(
              onTap: () {
                if (isUnlocked) {
                  _selectItem(context, service, item.id);
                } else {
                  _purchaseItem(context, service, item);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isSelected
                        ? [Theme.of(context).primaryColor, Theme.of(context).primaryColor.withOpacity(0.7)]
                        : [Colors.grey.shade800, Colors.grey.shade900],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.preview,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (isUnlocked)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.green,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isSelected ? 'SELECTED' : 'EQUIP',
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${item.price}',
                            style: const TextStyle(
                              color: Colors.amber,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  bool _isUnlocked(GameStateService service, String itemId) {
    switch (type) {
      case 'wallpaper':
        return service.profile.unlockedWallpapers.contains(itemId);
      case 'x_symbol':
        return service.profile.unlockedXSymbols.contains(itemId);
      case 'o_symbol':
        return service.profile.unlockedOSymbols.contains(itemId);
      default:
        return false;
    }
  }

  bool _isSelected(GameStateService service, String itemId) {
    switch (type) {
      case 'wallpaper':
        return service.profile.selectedWallpaper == itemId;
      case 'x_symbol':
        return service.profile.selectedXSymbol == itemId;
      case 'o_symbol':
        return service.profile.selectedOSymbol == itemId;
      default:
        return false;
    }
  }

  void _selectItem(BuildContext context, GameStateService service, String itemId) {
  if (type == 'wallpaper') {
    service.selectWallpaper(itemId); // 👈 THIS MUST BE CALLED
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Wallpaper changed to $itemId!')),
    );
  }
  // ... handle other types
}

  void _purchaseItem(BuildContext context, GameStateService service, ShopItem item) {
    if (service.profile.coins < item.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough coins!')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Purchase ${item.name}?'),
        content: Text('Cost: ${item.price} coins'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              service.unlockItem(item.id, item.price, type);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.name} unlocked!')),
              );
            },
            child: const Text('Buy'),
          ),
        ],
      ),
    );
  }
}