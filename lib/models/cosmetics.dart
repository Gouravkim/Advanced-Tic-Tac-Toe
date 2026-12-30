import 'package:flutter/material.dart';

class BannerStyle {
  const BannerStyle(this.id, this.name, this.color, this.price, this.icon);
  final String id;
  final String name;
  final Color color;
  final int price;
  final IconData icon;
}

class Emote {
  const Emote(this.id, this.name, this.fallback, this.price);
  final String id;
  final String name;
  final String fallback; // shown until assets/images/emotes/<id>.png exists
  final int price;
}

const banners = [
  BannerStyle('royal', 'Royal Blue', Color(0xFF1C4FB8), 0, Icons.person),
  BannerStyle('dragon', 'Crimson Dragon', Color(0xFF8E1F26), 200, Icons.local_fire_department),
  BannerStyle('frost', 'Frost Knight', Color(0xFF3D8FB5), 150, Icons.ac_unit),
  BannerStyle('crown', 'Golden Queen', Color(0xFF9A6B12), 300, Icons.auto_awesome),
  BannerStyle('stone', 'Stone Golem', Color(0xFF4B5058), 100, Icons.fort),
  BannerStyle('wizard', 'Mystic Wizard', Color(0xFF2A2478), 250, Icons.auto_fix_high),
];

const emotes = [
  Emote('thumbs', 'Thumbs Up', '👍', 0),
  Emote('laugh', 'Laughing', '😂', 0),
  Emote('cheer', 'Cheering Dragon', '🥳', 0),
  Emote('salute', 'Salute', '🫡', 50),
  Emote('celebrate', 'Celebrate', '🎉', 100),
  Emote('sneaky', 'Sneaky Dragon', '😏', 100),
  Emote('shocked', 'Shocked Dragon', '😱', 150),
  Emote('hearteyes', 'Heart Eyes', '😍', 150),
];

/// A champion who stands on the left of the home screen.
class Champion {
  const Champion(this.id, this.name, this.color, this.price);
  final String id;
  final String name;
  final Color color;
  final int price;
  String get art => 'assets/images/characters/$id.png';
}

const champions = [
  Champion('blue_king', 'Blue King', Color(0xFF1C4FB8), 0),
  Champion('red_king', 'Red King', Color(0xFF8E1F26), 0),
  Champion('princess', 'Royal Princess', Color(0xFF2F6FA8), 250),
  Champion('ice_knight', 'Ice Knight', Color(0xFF3D8FB5), 350),
  Champion('dragon_rider', 'Dragon Rider', Color(0xFF9A4A12), 450),
  Champion('wizard', 'Mystic Wizard', Color(0xFF2A2478), 500),
];

Champion championById(String id) =>
    champions.firstWhere((c) => c.id == id, orElse: () => champions.first);

BannerStyle bannerById(String id) =>
    banners.firstWhere((b) => b.id == id, orElse: () => banners.first);
