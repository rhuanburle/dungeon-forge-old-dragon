// models/room.dart

class Room {
  final int index;
  final String type;
  final String air;
  final String smell;
  final String sound;
  final String item;
  final String specialItem;
  final String monster1;
  final String monster2;
  final String trap;
  final String specialTrap;
  final String roomCommon;
  final String roomSpecial;
  final String roomSpecial2;
  final String treasure;
  final String specialTreasure;
  final String magicItem;

  Room({
    required this.index,
    required this.type,
    required this.air,
    required this.smell,
    required this.sound,
    required this.item,
    required this.specialItem,
    required this.monster1,
    required this.monster2,
    required this.trap,
    required this.specialTrap,
    required this.roomCommon,
    required this.roomSpecial,
    required this.roomSpecial2,
    required this.treasure,
    required this.specialTreasure,
    required this.magicItem,
  });

  @override
  String toString() {
    final monsters = [monster1, monster2].where((m) => m.isNotEmpty).join(', ');
    return 'Sala $index:\n'
        '  - Tipo: $type\n'
        '  - Ar: $air\n'
        '  - Cheiro: $smell\n'
        '  - Som: $sound\n'
        '  - Item: $item\n'
        '  - Item especial: $specialItem\n'
        '  - Monstros: $monsters\n'
        '  - Armadilha: $trap\n'
        '  - Armadilha especial: $specialTrap\n'
        '  - Sala comum: $roomCommon\n'
        '  - Sala especial: $roomSpecial\n'
        '  - Sala especial 2: $roomSpecial2\n'
        '  - Tesouro: $treasure\n'
        '  - Tesouro especial: $specialTreasure\n'
        '  - Item mágico: $magicItem\n';
  }
}
