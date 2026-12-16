// test/mappers/dungeon_mapper_test.dart

import 'package:test/test.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/mappers/dungeon_mapper.dart';
import 'package:dungeon_forge/models/dungeon.dart';
import 'package:dungeon_forge/models/dto/dungeon_generation_dto.dart';
import 'package:dungeon_forge/models/room.dart';

import '../utils/scripted_dice.dart';

void main() {
  group('DungeonMapper', () {
    late DungeonGenerationDto testDto;
    late List<Room> testRooms;

    setUp(() {
      testDto = DungeonGenerationDto(
        type: DungeonType.lostConstruction,
        builderOrInhabitant: DungeonBuilder.unknown,
        status: DungeonStatus.lost,
        objective: DungeonObjective.defend,
        target: DungeonTarget.treasure,
        targetStatus: DungeonTargetStatus.intact,
        location: DungeonLocation.wildForest,
        entry: DungeonEntry.secretTunnel,
        sizeFormula: '1d6 + 4 salas',
        occupantI: 'Trolls',
        occupantII: 'Kobolds',
        leader: 'Hobgoblin',
        rumorSubject: RumorSubject.drunkPeasant,
        rumorAction: RumorAction.seenNear,
        rumorLocation: RumorLocation.nearbyVillage,
      );

      testRooms = [
        Room(
          index: 1,
          type: 'Sala Comum',
          air: 'sem corrente de ar',
          smell: 'sem cheiro especial',
          sound: 'nenhum som especial',
          item: 'completamente vazia',
          specialItem: '',
          monster1: '',
          monster2: '',
          trap: '',
          specialTrap: '',
          roomCommon: 'dormitório',
          roomSpecial: '',
          roomSpecial2: '',
          treasure: 'Nenhum',
          specialTreasure: '',
          magicItem: '',
        ),
      ];
    });

    test('should convert DungeonGenerationDto to Dungeon', () {
      final dungeon = DungeonMapper.fromDto(testDto, testRooms);

      expect(dungeon.type, equals('Construção Perdida'));
      expect(dungeon.builderOrInhabitant, equals('Desconhecido'));
      expect(dungeon.status, equals('Perdidos'));
      expect(dungeon.objective, equals('Defender um tesouro que está intacto'));
      expect(dungeon.location, equals('Floresta Selvagem'));
      expect(dungeon.entry, equals('Túnel Secreto'));
      expect(dungeon.roomsCount, equals(1));
      expect(dungeon.occupant1, equals('Trolls'));
      expect(dungeon.occupant2, equals('Kobolds'));
      expect(dungeon.leader, equals('Hobgoblin'));
      expect(
        dungeon.rumor1,
        equals('Um camponês bêbado foi visto próximo a aldeia vizinha próxima'),
      );
      expect(dungeon.rooms, equals(testRooms));
    });

    test('should convert Dungeon to DungeonGenerationDto', () {
      final dungeon = Dungeon(
        type: 'Construção Perdida',
        builderOrInhabitant: 'Desconhecido',
        status: 'Perdidos',
        objective: 'Defender tesouro que está intacto',
        location: 'Floresta Selvagem',
        entry: 'Túnel Secreto',
        roomsCount: 1,
        occupant1: 'Trolls',
        occupant2: 'Kobolds',
        leader: 'Hobgoblin',
        rumor1: 'Um camponês bêbado foi visto próximo a aldeia vizinha próxima',
        rooms: testRooms,
      );

      final dto = DungeonMapper.toDto(dungeon);

      expect(dto.type, equals(DungeonType.lostConstruction));
      expect(dto.builderOrInhabitant, equals(DungeonBuilder.unknown));
      expect(dto.status, equals(DungeonStatus.lost));
      expect(dto.objective, equals(DungeonObjective.defend));
      expect(dto.target, equals(DungeonTarget.treasure));
      expect(dto.targetStatus, equals(DungeonTargetStatus.intact));
      expect(dto.location, equals(DungeonLocation.wildForest));
      expect(dto.entry, equals(DungeonEntry.secretTunnel));
      expect(dto.sizeFormula, equals('1d6 + 4 salas'));
      expect(dto.occupantI, equals('Trolls'));
      expect(dto.occupantII, equals('Kobolds'));
      expect(dto.leader, equals('Hobgoblin'));
      expect(dto.rumorSubject, equals(RumorSubject.drunkPeasant));
      expect(dto.rumorAction, equals(RumorAction.seenNear));
      expect(dto.rumorLocation, equals(RumorLocation.nearbyVillage));
    });

    test('should handle unknown descriptions with default values', () {
      final dungeon = Dungeon(
        type: 'Unknown Type',
        builderOrInhabitant: 'Unknown Builder',
        status: 'Unknown Status',
        objective: 'Unknown Objective',
        location: 'Unknown Location',
        entry: 'Unknown Entry',
        roomsCount: 1,
        occupant1: 'Unknown Occupant',
        occupant2: 'Unknown Occupant 2',
        leader: 'Unknown Leader',
        rumor1: 'Unknown Rumor',
        rooms: testRooms,
      );

      final dto = DungeonMapper.toDto(dungeon);

      // Should use default values for unknown descriptions
      expect(dto.type, equals(DungeonType.lostConstruction));
      expect(dto.builderOrInhabitant, equals(DungeonBuilder.unknown));
      expect(dto.status, equals(DungeonStatus.lost));
      expect(dto.objective, equals(DungeonObjective.defend));
      expect(dto.target, equals(DungeonTarget.treasure));
      expect(dto.targetStatus, equals(DungeonTargetStatus.intact));
      expect(dto.location, equals(DungeonLocation.wildForest));
      expect(dto.entry, equals(DungeonEntry.secretTunnel));
    });
  });

  group('DungeonMapper.fromRoomDto (Tabela 9.2, LB1 pp. 145-146)', () {
    const dungeon = DungeonGenerationDto(
      type: DungeonType.naturalCaves,
      builderOrInhabitant: DungeonBuilder.dwarves,
      status: DungeonStatus.lost,
      objective: DungeonObjective.hide,
      target: DungeonTarget.book,
      targetStatus: DungeonTargetStatus.disappeared,
      location: DungeonLocation.frozenMountain,
      entry: DungeonEntry.smallCave,
      sizeFormula: '1d6 + 6 salas',
      occupantI: 'Bugbears',
      occupantII: 'Kobolds',
      leader: 'Necromante',
      rumorSubject: RumorSubject.leader,
      rumorAction: RumorAction.seenNear,
      rumorLocation: RumorLocation.nearbyVillage,
    );

    RoomGenerationDto base(RoomType type) => RoomGenerationDto(
      type: type,
      airCurrent: AirCurrent.noAirCurrent,
      smell: Smell.noSpecialSmell,
      sound: Sound.noSpecialSound,
      foundItem: FoundItem.oldFurniture,
      treasure: Treasure.noTreasure,
    );

    test('monstros substituem Ocupante I e II pelos da masmorra', () {
      final room = DungeonMapper.fromRoomDto(
        base(
          RoomType.monster,
        ).copyWith(monster: Monster.occupantIPlusOccupantII),
        1,
        dungeon,
      );
      expect(room.type, 'Monstro');
      expect(room.monster1, 'Bugbears');
      expect(room.monster2, 'Kobolds');

      final only2 = DungeonMapper.fromRoomDto(
        base(RoomType.monster).copyWith(monster: Monster.occupantII),
        1,
        dungeon,
      );
      expect(only2.monster1, 'Kobolds');
      expect(only2.monster2, '');

      final newMonster = DungeonMapper.fromRoomDto(
        base(
          RoomType.monster,
        ).copyWith(monster: Monster.newMonsterPlusOccupantI),
        1,
        dungeon,
      );
      expect(newMonster.monster1, 'Novo Monstro');
      expect(newMonster.monster2, 'Bugbears');
    });

    test('sala comum "especial…" mostra o resultado da coluna 9', () {
      final room = DungeonMapper.fromRoomDto(
        base(RoomType.commonRoom).copyWith(
          commonRoom: CommonRoom.special,
          specialRoom: SpecialRoom.special2,
          specialRoom2: SpecialRoom2.arsenal,
        ),
        1,
        dungeon,
      );
      expect(room.type, 'Sala Comum (arsenal)');
      expect(room.roomCommon, 'arsenal');
      expect(room.roomSpecial, 'arsenal');
      expect(room.roomSpecial2, 'arsenal');
      expect(room.treasure, 'Nenhum');
    });

    test('armadilha especial… mostra o resultado da coluna 12', () {
      final room = DungeonMapper.fromRoomDto(
        base(RoomType.trap).copyWith(
          trap: Trap.specialTrap,
          specialTrap: SpecialTrap.retractableCeiling,
        ),
        1,
        dungeon,
      );
      expect(room.type, 'Armadilha (Teto Retrátil)');
      expect(room.trap, 'Teto Retrátil');
      expect(room.specialTrap, 'Teto Retrátil');
    });

    test('tesouro especial é resolvido uma vez, itens mágicos à parte', () {
      // Coluna 14: Jogue Novamente + Item Mágico, depois 1d6x100 PP +
      // 1d6x10 PO + 1d4 Gemas; coluna 15: 1 Qualquer.
      final dice = ScriptedDice([1, 1, 1, 12, 6, 6, 45]);
      final room = DungeonMapper.fromRoomDto(
        base(RoomType.monster).copyWith(
          monster: Monster.occupantI,
          treasure: Treasure.specialTreasure,
          specialTreasures: [
            SpecialTreasure.rollAgainPlusMagicItem,
            SpecialTreasure.copperSilverGems,
          ],
          magicItems: [MagicItem.any1],
        ),
        1,
        dungeon,
        dice: dice,
      );
      expect(room.treasure, 'Tesouro Especial');
      expect(room.specialTreasure, '100 PP + 10 PO + 1 Gemas: Joia (1.000 PO)');
      expect(room.magicItem, 'Poção de Cura');
      expect(dice.remaining, 0);
    });
  });
}
