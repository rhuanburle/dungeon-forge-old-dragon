// mappers/dungeon_mapper.dart

import '../models/dungeon.dart';
import '../models/dto/dungeon_generation_dto.dart';
import '../models/room.dart';
import '../enums/table_enums.dart';
import '../utils/dice_roller.dart';
import '../utils/treasure_resolver.dart';

/// Mapper responsável por converter DTOs em modelos de domínio
class DungeonMapper {
  /// Converte DungeonGenerationDto em Dungeon
  static Dungeon fromDto(DungeonGenerationDto dto, List<Room> rooms) {
    return Dungeon(
      type: dto.type.description,
      builderOrInhabitant: dto.builderOrInhabitant.description,
      status: dto.status.description,
      objective: dto.fullObjective,
      location: dto.location.description,
      entry: dto.entry.description,
      roomsCount: rooms.length,
      occupant1: dto.occupantI,
      occupant2: dto.occupantII,
      leader: dto.leader,
      occupant1Quantity: dto.occupantIQuantity,
      occupant2Quantity: dto.occupantIIQuantity,
      leaderQuantity: dto.leaderQuantity,
      size: porteDasSalas(dto.sizeLabel, rooms.length),
      rumor1: dto.fullRumor,
      rooms: rooms,
    );
  }

  /// Porte que combina com o número de [salas]. Na Coluna 9 (LB1 p. 143)
  /// a Pequena tem de 5 a 12 salas (1d6+4 ou 1d6+6), a Média de 6 a 18 e a
  /// Grande de 7 a 24. Se o Mestre forçou um número fora da faixa do porte
  /// [rolado], vale o porte de média mais próxima: até 10 salas Pequena,
  /// de 11 a 13 Média e daí para cima Grande.
  static String porteDasSalas(String rolado, int salas) {
    const faixas = {'Pequena': (5, 12), 'Média': (6, 18), 'Grande': (7, 24)};
    final faixa = faixas[rolado];
    if (faixa == null) return rolado;
    if (salas >= faixa.$1 && salas <= faixa.$2) return rolado;
    if (salas <= 10) return 'Pequena';
    if (salas <= 13) return 'Média';
    return 'Grande';
  }

  /// Converte RoomGenerationDto em Room.
  ///
  /// [dice] permite resolver as fórmulas de tesouro de forma determinística.
  /// [newMonster] sorteia o "Novo Monstro" da Coluna 10 (por exemplo, pelas
  /// tabelas de encontro); sem ele, o texto diz que o Mestre escolhe.
  /// [itensDoLivroII] sorteia os itens mágicos nas Tabelas 8.2 a 8.11 do
  /// LB2 em vez da A1.1 do LB1.
  static Room fromRoomDto(
    RoomGenerationDto dto,
    int index,
    DungeonGenerationDto dungeonDto, {
    TreasureLevel? treasureLevel,
    bool useTreasureByLevel = false,
    DiceRoller? dice,
    String Function()? newMonster,
    bool itensDoLivroII = false,
  }) {
    final roller = dice ?? DiceRoller();
    String treasure;
    String specialTreasure;
    String magicItem;

    if (useTreasureByLevel) {
      // Tabela 9.3 no lugar dos valores das colunas 13-15 (tudo no campo
      // treasure). O livro só diz para "adotar um padrão de equivalência
      // como a apresentada na tabela 9-3" (LB1 p. 148, "Equilibrando
      // Tesouros"); a coluna 13 continua dizendo se a sala tem tesouro, e
      // a 9.3 dá o valor de quem tem.
      treasure = dto.treasure == Treasure.noTreasure
          ? noTreasureText
          : TreasureResolver.resolveByLevel(
              treasureLevel ?? TreasureLevel.level1,
              dice: roller,
              livroII: itensDoLivroII,
            );
      specialTreasure = '';
      magicItem = '';
    } else {
      treasure = _buildTreasure(dto, roller);
      specialTreasure = _buildSpecialTreasure(dto, roller, itensDoLivroII);
      magicItem = _buildMagicItem(dto, roller, itensDoLivroII);
    }

    final monsters = _buildMonsters(dto, dungeonDto, newMonster);
    final finalTrap = _buildTrap(dto);

    return Room(
      index: index,
      type: _buildRoomType(dto),
      air: dto.airCurrent.description,
      smell: dto.smell.description,
      sound: dto.sound.description,
      // "itens encontrados especial…" é completado pela coluna 6.
      item: dto.specialItem?.description ?? dto.foundItem.description,
      specialItem: '',
      monster1: monsters.isNotEmpty ? monsters[0] : '',
      monster2: monsters.length > 1 ? monsters[1] : '',
      // Uma armadilha só: a da coluna 11 (completada pela 12 quando dá
      // "Armadilha Especial…") ou a da Sala Armadilha Especial.
      trap: finalTrap,
      specialTrap: finalTrap.isEmpty ? dto.specialTrap?.description ?? '' : '',
      roomCommon: _buildRoomCommon(dto),
      roomSpecial: _buildRoomSpecial(dto),
      roomSpecial2: dto.specialRoom2?.description ?? '',
      treasure: treasure,
      specialTreasure: specialTreasure,
      magicItem: magicItem,
    );
  }

  /// Rótulo do tipo de sala com o detalhe das colunas 7-12.
  static String _buildRoomType(RoomGenerationDto dto) {
    final String label = dto.typeDescription;
    final String detail;
    switch (dto.type) {
      case RoomType.specialRoom:
        detail = _buildRoomSpecial(dto);
        break;
      case RoomType.commonRoom:
        detail = _buildRoomCommon(dto);
        break;
      case RoomType.trap:
        detail = _buildTrap(dto);
        break;
      case RoomType.specialTrap:
        detail = dto.specialTrap?.description ?? '';
        break;
      case RoomType.monster:
        detail = '';
        break;
    }
    return detail.isEmpty ? label : '$label ($detail)';
  }

  /// Texto de sala sem tesouro.
  static const String noTreasureText = 'Nenhum';

  /// "Novo Monstro" sem tabela de encontro: o Mestre escolhe um que caiba
  /// no nível da aventura (LB1 p. 148).
  static const String newMonsterText = 'Um monstro novo à escolha do Mestre';

  /// Monstros da Coluna 10 com os ocupantes da masmorra substituídos.
  static List<String> _buildMonsters(
    RoomGenerationDto dto,
    DungeonGenerationDto dungeonDto,
    String Function()? newMonster,
  ) {
    final monster = dto.monster;
    if (monster == null) return const [];
    return [
      for (final slot in monster.slots)
        switch (slot) {
          MonsterSlot.newMonster => newMonster?.call() ?? newMonsterText,
          MonsterSlot.occupantI => dungeonDto.occupantI,
          MonsterSlot.occupantII => dungeonDto.occupantII,
        },
    ];
  }

  /// Armadilha da Coluna 11; "Armadilha Especial…" é completada pela 12.
  static String _buildTrap(RoomGenerationDto dto) {
    final trap = dto.trap;
    if (trap == null) return '';
    if (trap == Trap.specialTrap) return dto.specialTrap?.description ?? '';
    return trap.description;
  }

  /// Sala comum (Coluna 7); "especial…" é completada pelas colunas 8/9.
  static String _buildRoomCommon(RoomGenerationDto dto) {
    final commonRoom = dto.commonRoom;
    if (commonRoom == null) return '';
    if (commonRoom == CommonRoom.special) return _buildRoomSpecial(dto);
    return commonRoom.description;
  }

  /// Sala especial (Coluna 8); "especial 2…" é completada pela Coluna 9.
  static String _buildRoomSpecial(RoomGenerationDto dto) {
    final specialRoom = dto.specialRoom;
    if (specialRoom == null) return '';
    if (specialRoom == SpecialRoom.special2) {
      return dto.specialRoom2?.description ?? '';
    }
    return specialRoom.description;
  }

  /// Coluna 13. Quando dá "Tesouro Especial…" o valor fica no campo
  /// specialTreasure (Coluna 14), sem resolver o tesouro duas vezes.
  static String _buildTreasure(RoomGenerationDto dto, DiceRoller dice) {
    switch (dto.treasure) {
      case Treasure.noTreasure:
        return noTreasureText;
      case Treasure.specialTreasure:
        return 'Tesouro Especial';
      case Treasure.magicItem:
        return 'Item Mágico';
      case Treasure.copperSilver:
      case Treasure.silverGems:
        return TreasureResolver.resolve(dto.treasure.formula!, dice: dice);
    }
  }

  /// Coluna 14: soma das partes em moedas/gemas/objetos de todas as
  /// jogadas (os itens mágicos vão para o campo magicItem).
  static String _buildSpecialTreasure(
    RoomGenerationDto dto,
    DiceRoller dice,
    bool livroII,
  ) {
    return [
      for (final special in dto.specialTreasures)
        if (special.formula != null)
          TreasureResolver.resolve(
            special.formula!,
            dice: dice,
            livroII: livroII,
          ),
    ].join(' + ');
  }

  /// Coluna 15: um sorteio por "Item Mágico" obtido nas colunas 13/14.
  static String _buildMagicItem(
    RoomGenerationDto dto,
    DiceRoller dice,
    bool livroII,
  ) {
    return [
      for (final item in dto.magicItems)
        TreasureResolver.resolveMagicItem(item, dice: dice, livroII: livroII),
    ].join(', ');
  }
}
