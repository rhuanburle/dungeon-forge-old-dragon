// services/room_generation_service.dart

import '../enums/table_enums.dart';
import '../models/dto/dungeon_generation_dto.dart';
import '../tables/room_table.dart';
import '../tables/table_manager.dart';
import '../utils/dice_roller.dart';

/// Gera salas pela Tabela 9.2 – Salas e Câmaras de Masmorras
/// (OD2 Livro I – Regras Básicas, pp. 145-147).
///
/// Ordem do livro (OBS da p. 146): 2d6 na Coluna 1 para o tipo da sala;
/// colunas 2 a 6 para a descrição; colunas 7 a 12 de acordo com o tipo de
/// sala; por fim colunas 13 a 15 para o tesouro. Resultados terminados em
/// "…" são completados com outra coluna.
class RoomGenerationService {
  final TableManager _tableManager = TableManager();
  final DiceRoller _dice;

  RoomGenerationService({DiceRoller? dice}) : _dice = dice ?? DiceRoller();

  /// Limite de segurança para cadeias de "Jogue Novamente" na Coluna 14.
  static const int maxSpecialTreasureRolls = 50;

  /// Bônus nas jogadas de tesouro (LB1 p. 146): "+1 para salas de
  /// armadilhas e +2 para salas de monstros". A "Sala Armadilha Especial"
  /// conta como sala de armadilha.
  ///
  /// Vale nas colunas 13, 14 e 15: na p. 146 (PDF 148) o "2D6*" e os três
  /// cabeçalhos (Tesouro*, Tesouro Especial*, Item Mágico*) têm o asterisco
  /// da nota, e as três colunas terminam na linha "12-14".
  static int treasureModifier(RoomType type) {
    switch (type) {
      case RoomType.trap:
      case RoomType.specialTrap:
        return 1;
      case RoomType.monster:
        return 2;
      case RoomType.specialRoom:
      case RoomType.commonRoom:
        return 0;
    }
  }

  /// Gera uma sala com base nos dados da masmorra
  RoomGenerationDto generateRoom(
    DungeonGenerationDto dungeonData,
    int roomIndex,
  ) {
    final table = _tableManager.roomTable;

    // Coluna 1: tipo da sala.
    final type = table.getColumn1(_roll());

    // Colunas 2-6: descrição.
    final airCurrent = table.getColumn2(_roll());
    final smell = table.getColumn3(_roll());
    final sound = table.getColumn4(_roll());
    final foundItem = table.getColumn5(_roll());
    final specialItem = foundItem == FoundItem.specialItems
        ? table.getColumn6(_roll())
        : null;

    // Colunas 7-12: de acordo com o tipo da sala.
    CommonRoom? commonRoom;
    SpecialRoom? specialRoom;
    SpecialRoom2? specialRoom2;
    Monster? monster;
    Trap? trap;
    SpecialTrap? specialTrap;

    switch (type) {
      case RoomType.specialRoom: // "Sala Especial (coluna 8)"
        specialRoom = table.getColumn8(_roll());
        break;
      case RoomType.commonRoom: // "Sala Comum (coluna 7)"
        commonRoom = table.getColumn7(_roll());
        if (commonRoom == CommonRoom.special) {
          specialRoom = table.getColumn8(_roll()); // "especial…"
        }
        break;
      case RoomType.monster: // "Monstro (coluna 10)"
        monster = table.getColumn10(_roll());
        break;
      case RoomType.trap: // "Armadilha (coluna 11)"
        trap = table.getColumn11(_roll());
        if (trap == Trap.specialTrap) {
          specialTrap = table.getColumn12(_roll()); // "Armadilha Especial…"
        }
        break;
      case RoomType.specialTrap: // "Sala Armadilha Especial (coluna 12)"
        specialTrap = table.getColumn12(_roll());
        break;
    }
    if (specialRoom == SpecialRoom.special2) {
      specialRoom2 = table.getColumn9(_roll()); // "especial 2…"
    }

    // Colunas 13-15: tesouro, todas com o bônus do tipo de sala.
    final bonus = treasureModifier(type);
    int treasureRoll() => RoomTable.treasureColumnRoll(_roll() + bonus);
    final treasure = table.getColumn13(treasureRoll());

    final specialTreasures = <SpecialTreasure>[];
    var magicItemRolls = treasure.magicItems;
    if (treasure == Treasure.specialTreasure) {
      // "Jogue Novamente" = nova jogada na própria Coluna 14.
      for (int i = 0; i < maxSpecialTreasureRolls; i++) {
        final special = table.getColumn14(treasureRoll());
        specialTreasures.add(special);
        magicItemRolls += special.magicItems;
        if (!special.rollAgain) break;
      }
    }

    final magicItems = [
      for (int i = 0; i < magicItemRolls; i++)
        table.getColumn15(treasureRoll()),
    ];

    return RoomGenerationDto(
      type: type,
      airCurrent: airCurrent,
      smell: smell,
      sound: sound,
      foundItem: foundItem,
      specialItem: specialItem,
      commonRoom: commonRoom,
      specialRoom: specialRoom,
      specialRoom2: specialRoom2,
      monster: monster,
      trap: trap,
      specialTrap: specialTrap,
      treasure: treasure,
      specialTreasures: specialTreasures,
      magicItems: magicItems,
    );
  }

  int _roll() => _dice.rollDice(2, 6);

  /// Obtém informações sobre a tabela de salas
  String getRoomTableInfo() {
    return _tableManager.roomTable.getTableInfo();
  }
}
