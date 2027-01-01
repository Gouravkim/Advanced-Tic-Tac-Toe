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

/// How long an animated emote and its voice clip last.
const kEmoteDuration = Duration(milliseconds: 3500);

const banners = [
  BannerStyle('royal', 'Royal Blue', Color(0xFF1C4FB8), 0, Icons.person),
  BannerStyle('dragon', 'Crimson Dragon', Color(0xFF8E1F26), 200, Icons.local_fire_department),
  BannerStyle('frost', 'Frost Knight', Color(0xFF3D8FB5), 150, Icons.ac_unit),
  BannerStyle('crown', 'Golden Queen', Color(0xFF9A6B12), 300, Icons.auto_awesome),
  BannerStyle('stone', 'Stone Golem', Color(0xFF4B5058), 100, Icons.fort),
  BannerStyle('wizard', 'Mystic Wizard', Color(0xFF2A2478), 250, Icons.auto_fix_high),
  // season rewards
  BannerStyle('ember', 'Ember Lord', Color(0xFFB8420F), 800, Icons.whatshot),
  BannerStyle('glacial', 'Glacial Crest', Color(0xFF1F7FA8), 900, Icons.severe_cold),
  BannerStyle('grove', 'Forest Warden', Color(0xFF1F6B3A), 1000, Icons.forest),
  BannerStyle('void', 'Star Walker', Color(0xFF3B1E78), 1200, Icons.nights_stay),
];

const emotes = [
  Emote('thumbs', 'Thumbs Up Knight', '👍', 0),
  Emote('laugh', 'Laughing Blue King', '😂', 0),
  Emote('cheer', 'Cheering Dragon', '🥳', 0),
  Emote('salute', 'Saluting Knight', '🫡', 50),
  Emote('celebrate', 'Celebrating Princess', '🎉', 100),
  Emote('sneaky', 'Sneaky Dragon', '😏', 100),
  Emote('crying', 'Crying Blue King', '😭', 100),
  Emote('angry', 'Angry Red King', '😡', 100),
  Emote('shocked', 'Shocked Dragon', '😱', 150),
  Emote('hearteyes', 'Heart Eyes Princess', '😍', 150),
  Emote('facepalm', 'Facepalm Red King', '🤦', 150),
  Emote('nervous', 'Sweating Blue King', '😰', 150),
  Emote('sleeping', 'Sleeping Red King', '😴', 200),
  Emote('taunt', 'Taunting Red King', '😜', 200),
  Emote('gg', 'Good Game (GG)', '🏆', 200),
  Emote('smug', 'Smug Wizard', '😎', 250),
  Emote('mindblown', 'Mind Blown Wizard', '🤯', 300),
];

/// The feelings every hero can act out. To add one, add it here and supply
/// `characters/anim/<hero>_<name>.webp` and `sounds/hero_<hero>_<name>.mp3`.
enum HeroEmotion {
  joy('JOY', Icons.celebration),
  rage('RAGE', Icons.local_fire_department);

  const HeroEmotion(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A champion who stands on the left of the home screen.
class Champion {
  const Champion(this.id, this.name, this.color, this.price);
  final String id;
  final String name;
  final Color color;
  final int price;
  String get art => 'assets/images/characters/$id.webp';
  String anim(HeroEmotion e) =>
      'assets/images/characters/anim/${id}_${e.name}.webp';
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

Emote emoteById(String id) =>
    emotes.firstWhere((e) => e.id == id, orElse: () => emotes.first);

BannerStyle bannerById(String id) =>
    banners.firstWhere((b) => b.id == id, orElse: () => banners.first);
