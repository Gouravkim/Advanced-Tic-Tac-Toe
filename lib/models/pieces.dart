/// A matched X and O design. Buying or equipping a set covers both pieces,
/// with a pedestal in the tray and without one on the board.
class PieceSet {
  const PieceSet(this.id, this.name, this.price,
      {this.diamonds = false, this.oKey});

  final String id;
  final String name;
  final int price;
  final bool diamonds; // priced in diamonds instead of coins
  final String? oKey; // when the O art is filed under another name

  bool get _classic => id == 'classic';

  String boardArt({required bool isX}) {
    if (_classic) {
      return 'assets/images/game/${isX ? 'X_baord' : 'O_board'}.png';
    }
    return 'assets/images/pieces/${_file(isX)}_board.webp';
  }

  String baseArt({required bool isX}) {
    if (_classic) {
      return 'assets/images/game/piece_${isX ? 'x' : 'o'}.png';
    }
    return 'assets/images/pieces/${_file(isX)}_base.webp';
  }

  String _file(bool isX) => isX ? 'x_$id' : 'o_${oKey ?? id}';

  /// The classic art has wider margins, so it is drawn a little larger.
  double get trayScale => _classic ? 1.35 : 1.22;
}

const pieceSets = [
  PieceSet('classic', 'Classic', 0),
  PieceSet('sapphire', 'Crystal & Royal', 300, oKey: 'crown'),
  PieceSet('iron', 'Forged Iron', 300, oKey: 'shield'),
  PieceSet('glacier', 'Ice & Runes', 500, oKey: 'icering'),
  PieceSet('wood', 'Elven Wood', 500),
  PieceSet('filigree', 'Golden Royal', 600, oKey: 'sun'),
  PieceSet('venom', 'Venom Alchemist', 600),
  PieceSet('pirate', 'Pirate Gold', 700),
  PieceSet('necro', 'Bone & Soul', 700),
  PieceSet('molten', 'Fire & Dragon', 40, diamonds: true, oKey: 'dragon'),
  PieceSet('shadow', 'Shadow Void', 50, diamonds: true),
  PieceSet('starry', 'Starry Night', 60, diamonds: true),
  PieceSet('neon', 'Neon Arcanist', 80, diamonds: true),
  PieceSet('amethyst', 'Mystic Amethyst', 80,
      diamonds: true, oKey: 'runestone'),
  PieceSet('paladin', 'Holy Light', 100, diamonds: true),
];

/// Also accepts the single-piece ids ('x_iron', 'o_shield') of older saves.
PieceSet setById(String id) => pieceSets.firstWhere(
    (s) => s.id == id || 'x_${s.id}' == id || 'o_${s.oKey ?? s.id}' == id,
    orElse: () => pieceSets.first);
