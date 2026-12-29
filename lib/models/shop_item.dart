class ShopItem {
  final String id;
  final String name;
  final String preview;
  final int price;
  final String type; // 'wallpaper', 'x_symbol', 'o_symbol'

  ShopItem({
    required this.id,
    required this.name,
    required this.preview,
    required this.price,
    required this.type,
  });
}

class ShopCatalog {
  static final List<ShopItem> wallpapers = [
    ShopItem(id: 'default', name: 'Classic Dark', preview: '⬛', price: 0, type: 'wallpaper'),
    ShopItem(id: 'ocean', name: 'Ocean Blue', preview: '🌊', price: 50, type: 'wallpaper'),
    ShopItem(id: 'sunset', name: 'Sunset Orange', preview: '🌅', price: 75, type: 'wallpaper'),
    ShopItem(id: 'forest', name: 'Forest Green', preview: '🌲', price: 100, type: 'wallpaper'),
    ShopItem(id: 'galaxy', name: 'Galaxy Purple', preview: '🌌', price: 150, type: 'wallpaper'),
    ShopItem(id: 'neon', name: 'Neon Cyber', preview: '💜', price: 200, type: 'wallpaper'),
  ];

  static final List<ShopItem> xSymbols = [
    ShopItem(id: 'default', name: 'Classic X', preview: 'X', price: 0, type: 'x_symbol'),
    ShopItem(id: 'star', name: 'Star', preview: '⭐', price: 30, type: 'x_symbol'),
    ShopItem(id: 'fire', name: 'Fire', preview: '🔥', price: 50, type: 'x_symbol'),
    ShopItem(id: 'lightning', name: 'Lightning', preview: '⚡', price: 75, type: 'x_symbol'),
    ShopItem(id: 'diamond', name: 'Diamond', preview: '💎', price: 100, type: 'x_symbol'),
  ];

  static final List<ShopItem> oSymbols = [
    ShopItem(id: 'default', name: 'Classic O', preview: 'O', price: 0, type: 'o_symbol'),
    ShopItem(id: 'moon', name: 'Moon', preview: '🌙', price: 30, type: 'o_symbol'),
    ShopItem(id: 'heart', name: 'Heart', preview: '❤️', price: 50, type: 'o_symbol'),
    ShopItem(id: 'target', name: 'Target', preview: '🎯', price: 75, type: 'o_symbol'),
    ShopItem(id: 'planet', name: 'Planet', preview: '🪐', price: 100, type: 'o_symbol'),
  ];
}