// test/models/dto/dungeon_generation_dto_test.dart

import 'package:test/test.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/dto/dungeon_generation_dto.dart';

void main() {
  group('DungeonGenerationDto', () {
    test('should create a valid DTO with all required fields', () {
      final dto = DungeonGenerationDto(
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

    test('should generate correct fullObjective', () {
      final dto = DungeonGenerationDto(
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

      // LB1 p. 142: colunas 4 + 5 ("UM/UMA") + 6 ("QUE ESTÁ").
      expect(dto.fullObjective, equals('Defender um tesouro que está intacto'));
    });

    test('fullObjective concorda o gênero do alvo (LB1 p. 142)', () {
      final dto = DungeonGenerationDto(
        type: DungeonType.lostConstruction,
        builderOrInhabitant: DungeonBuilder.unknown,
        status: DungeonStatus.lost,
        objective: DungeonObjective.protect,
        target: DungeonTarget.sword,
        targetStatus: DungeonTargetStatus.stolen,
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

      expect(dto.fullObjective, equals('Proteger uma espada que está roubada'));
    });

    test('should generate correct fullRumor with resolved references', () {
      final dto = DungeonGenerationDto(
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
        rumorSubject: RumorSubject.decapitatedOccupant,
        rumorAction: RumorAction.seenNear,
        rumorLocation: RumorLocation.nearbyVillage,
      );

      expect(
        dto.fullRumor,
        equals(
          'Um dos Kobolds decapitado foi visto próximo à aldeia vizinha próxima',
        ),
      );
    });

    // Colunas 13 a 15 da Tabela 9.1 (LB1 p. 143): o modelo do livro
    // ("Um/uma", "na/no", "a/o") sai concordando com o sorteio.
    DungeonGenerationDto rumor(
      RumorSubject sujeito,
      RumorAction acao,
      RumorLocation lugar, {
      String ocupante = 'Orcs',
      String lider = 'Hobgoblin',
    }) => DungeonGenerationDto(
      type: DungeonType.lostConstruction,
      builderOrInhabitant: DungeonBuilder.unknown,
      status: DungeonStatus.lost,
      objective: DungeonObjective.defend,
      target: DungeonTarget.treasure,
      targetStatus: DungeonTargetStatus.intact,
      location: DungeonLocation.wildForest,
      entry: DungeonEntry.secretTunnel,
      sizeFormula: '1d6 + 4 salas',
      occupantI: ocupante,
      occupantII: ocupante,
      leader: lider,
      rumorSubject: sujeito,
      rumorAction: acao,
      rumorLocation: lugar,
    );

    test('rumor concorda em gênero e número', () {
      expect(
        rumor(
          RumorSubject.primaryOccupant,
          RumorAction.capturedIn,
          RumorLocation.farmWhenSheepDisappeared,
        ).fullRumor,
        'Um dos Orcs foi capturado na fazenda quando uma ovelha sumiu',
      );
      expect(
        rumor(
          RumorSubject.primaryOccupant,
          RumorAction.capturedIn,
          RumorLocation.autumnReligiousFestival,
          ocupante: 'Sombra',
        ).fullRumor,
        'Uma Sombra foi capturada no festival religioso do outono',
      );
      // Plural feminino das tabelas A13.
      expect(
        rumor(
          RumorSubject.primaryOccupant,
          RumorAction.capturedIn,
          RumorLocation.autumnReligiousFestival,
          ocupante: 'Aranhas Gigantes',
        ).fullRumor,
        'Uma das Aranhas Gigantes foi capturada no festival religioso do outono',
      );
      expect(
        rumor(
          RumorSubject.leader,
          RumorAction.cursed,
          RumorLocation.autumnReligiousFestival,
        ).fullRumor,
        'O líder da masmorra, um Hobgoblin, amaldiçoou o festival religioso '
        'do outono',
      );
      expect(
        rumor(
          RumorSubject.drunkPeasant,
          RumorAction.seenNear,
          RumorLocation.autumnReligiousFestival,
        ).fullRumor,
        'Um camponês bêbado foi visto próximo ao festival religioso do outono',
      );
      for (final s in RumorSubject.values) {
        for (final a in RumorAction.values) {
          for (final l in RumorLocation.values) {
            final t = rumor(s, a, l).fullRumor;
            expect(t, isNot(matches(RegExp(r'/|\[|\]|  '))), reason: t);
          }
        }
      }
    });

    test('should create a copy with new values', () {
      final original = DungeonGenerationDto(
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

      final copy = original.copyWith(
        type: DungeonType.artificialLabyrinth,
        location: DungeonLocation.scorchingDesert,
      );

      expect(copy.type, equals(DungeonType.artificialLabyrinth));
      expect(copy.location, equals(DungeonLocation.scorchingDesert));
      expect(copy.builderOrInhabitant, equals(original.builderOrInhabitant));
      expect(copy.status, equals(original.status));
    });
  });

  group('RoomGenerationDto', () {
    late RoomGenerationDto dto;

    setUp(() {
      dto = const RoomGenerationDto(
        type: RoomType.monster,
        airCurrent: AirCurrent.hotDraft,
        smell: Smell.rottenMeat,
        sound: Sound.metallicScratch,
        foundItem: FoundItem.completelyEmpty,
        specialItem: SpecialItem.monsterCarcasses,
        commonRoom: CommonRoom.dormitory,
        specialRoom: SpecialRoom.trainingRoom,
        specialRoom2: SpecialRoom2.tortureChamber,
        monster: Monster.newMonster,
        trap: Trap.hiddenGuillotine,
        specialTrap: SpecialTrap.waterWell,
        treasure: Treasure.magicItem,
        specialTreasures: [SpecialTreasure.rollAgainPlusMagicItem],
        magicItems: [MagicItem.any1],
      );
    });

    test('should create instance with all properties', () {
      expect(dto.type, equals(RoomType.monster));
      expect(dto.airCurrent, equals(AirCurrent.hotDraft));
      expect(dto.smell, equals(Smell.rottenMeat));
      expect(dto.sound, equals(Sound.metallicScratch));
      expect(dto.foundItem, equals(FoundItem.completelyEmpty));
      expect(dto.specialItem, equals(SpecialItem.monsterCarcasses));
      expect(dto.commonRoom, equals(CommonRoom.dormitory));
      expect(dto.specialRoom, equals(SpecialRoom.trainingRoom));
      expect(dto.specialRoom2, equals(SpecialRoom2.tortureChamber));
      expect(dto.monster, equals(Monster.newMonster));
      expect(dto.trap, equals(Trap.hiddenGuillotine));
      expect(dto.specialTrap, equals(SpecialTrap.waterWell));
      expect(dto.treasure, equals(Treasure.magicItem));
      expect(
        dto.specialTreasures,
        equals([SpecialTreasure.rollAgainPlusMagicItem]),
      );
      expect(dto.magicItems, equals([MagicItem.any1]));
    });

    test('hasTrap should return true for trap and specialTrap types', () {
      final trapDto = dto.copyWith(
        type: RoomType.trap,
        trap: Trap.hiddenGuillotine,
        monster: null,
      );
      final specialTrapDto = dto.copyWith(
        type: RoomType.specialTrap,
        specialTrap: SpecialTrap.waterWell,
        monster: null,
      );
      final monsterDto = dto.copyWith(
        type: RoomType.monster,
        trap: null,
        specialTrap: null,
      );

      expect(trapDto.hasTraps, isTrue);
      expect(specialTrapDto.hasTraps, isTrue);
      expect(monsterDto.hasTraps, isFalse);
    });

    test('hasMonster should return true for monster type', () {
      final monsterDto = dto.copyWith(
        type: RoomType.monster,
        monster: Monster.newMonster,
        trap: null,
        specialTrap: null,
      );
      final trapDto = dto.copyWith(type: RoomType.trap, monster: null);

      expect(monsterDto.hasMonsters, isTrue);
      expect(trapDto.hasMonsters, isFalse);
    });

    test('should have correct treasure status', () {
      final treasureDto = dto.copyWith(treasure: Treasure.magicItem);
      final noTreasureDto = dto.copyWith(treasure: Treasure.noTreasure);

      expect(treasureDto.hasTreasure, isTrue);
      expect(noTreasureDto.hasTreasure, isFalse);
    });
  });

  group('TreasureDto', () {
    test('should create instance with description', () {
      const dto = TreasureDto(description: 'Test treasure');
      expect(dto.description, equals('Test treasure'));
      expect(dto.hasValue, isFalse);
    });

    test('hasValue should return true when any value is present', () {
      const dtoWithCopper = TreasureDto(description: 'Test', copperPieces: 100);
      const dtoWithSilver = TreasureDto(description: 'Test', silverPieces: 50);
      const dtoWithGold = TreasureDto(description: 'Test', goldPieces: 25);
      const dtoWithGems = TreasureDto(description: 'Test', gems: 3);
      const dtoWithValuable = TreasureDto(
        description: 'Test',
        valuableObjects: 2,
      );
      const dtoWithMagic = TreasureDto(
        description: 'Test',
        magicItem: 'Sword +1',
      );
      const dtoEmpty = TreasureDto(description: 'Test');

      expect(dtoWithCopper.hasValue, isTrue);
      expect(dtoWithSilver.hasValue, isTrue);
      expect(dtoWithGold.hasValue, isTrue);
      expect(dtoWithGems.hasValue, isTrue);
      expect(dtoWithValuable.hasValue, isTrue);
      expect(dtoWithMagic.hasValue, isTrue);
      expect(dtoEmpty.hasValue, isFalse);
    });

    test('should handle all treasure types', () {
      const dto = TreasureDto(
        description: 'Full treasure',
        copperPieces: 100,
        silverPieces: 50,
        goldPieces: 25,
        gems: 3,
        valuableObjects: 2,
        magicItem: 'Ring of Power',
      );

      expect(dto.description, equals('Full treasure'));
      expect(dto.copperPieces, equals(100));
      expect(dto.silverPieces, equals(50));
      expect(dto.goldPieces, equals(25));
      expect(dto.gems, equals(3));
      expect(dto.valuableObjects, equals(2));
      expect(dto.magicItem, equals('Ring of Power'));
      expect(dto.hasValue, isTrue);
    });
  });

  group('Rumor com os nomes das tabelas 9.1 e A13', () {
    DungeonGenerationDto dto(
      RumorSubject subject,
      RumorAction action,
      RumorLocation location, {
      String occupantI = 'Orcs',
      String occupantII = 'Kobolds',
      String leader = 'Hobgoblin',
    }) => DungeonGenerationDto(
      type: DungeonType.naturalCaves,
      builderOrInhabitant: DungeonBuilder.dwarves,
      status: DungeonStatus.lost,
      objective: DungeonObjective.hide,
      target: DungeonTarget.book,
      targetStatus: DungeonTargetStatus.disappeared,
      location: DungeonLocation.frozenMountain,
      entry: DungeonEntry.smallCave,
      sizeFormula: '1d6 + 6 salas',
      occupantI: occupantI,
      occupantII: occupantII,
      leader: leader,
      rumorSubject: subject,
      rumorAction: action,
      rumorLocation: location,
    );

    String visto(
      String nome, {
      RumorSubject s = RumorSubject.primaryOccupant,
    }) => dto(
      s,
      RumorAction.seenNear,
      RumorLocation.nearbyVillage,
      occupantI: nome,
      occupantII: nome,
      leader: nome,
    ).fullRumor;

    test('gênero e número dos casos difíceis', () {
      expect(
        visto('Fantasma'),
        'Um Fantasma foi visto próximo à aldeia vizinha próxima',
      );
      expect(
        visto('Esfinge'),
        'Uma Esfinge foi vista próximo à aldeia vizinha próxima',
      );
      expect(
        visto('Cultista'),
        'Um Cultista foi visto próximo à aldeia vizinha próxima',
      );
      expect(
        visto('Patrulhas', s: RumorSubject.decapitatedOccupant),
        'Uma das Patrulhas decapitada foi vista próximo à aldeia vizinha '
        'próxima',
      );
      expect(
        visto('Hidra (5 cabeças)'),
        'Uma Hidra de 5 cabeças foi vista próximo à aldeia vizinha próxima',
      );
      expect(
        visto('Licantropo, Homem-Lobo'),
        'Um Homem-Lobo foi visto próximo à aldeia vizinha próxima',
      );
      expect(
        visto('Sombra', s: RumorSubject.leader),
        'A líder da masmorra, uma Sombra, foi vista próximo à aldeia vizinha '
        'próxima',
      );
      expect(
        visto('Homens Lagartos', s: RumorSubject.decapitatedOccupant),
        'Um dos Homens Lagartos decapitado foi visto próximo à aldeia '
        'vizinha próxima',
      );
    });

    test('todas as combinações com os ocupantes da Tabela 9.1', () {
      final table = DungeonOccupant.values.map((o) => o.description);
      for (final s in RumorSubject.values) {
        for (final a in RumorAction.values) {
          for (final l in RumorLocation.values) {
            for (final nome in table) {
              final t = dto(
                s,
                a,
                l,
                occupantI: nome,
                occupantII: nome,
                leader: nome,
              ).fullRumor;
              expect(t, isNot(matches(RegExp(r'/|\[|\]|  |\(|\)'))), reason: t);
              expect(t, isNot(contains('null')), reason: t);
              expect(t[0], t[0].toUpperCase(), reason: t);
            }
          }
        }
      }
    });

    test('todos os monstros das tabelas A13 viram uma frase sem sobras', () {
      for (final m in MonsterType.values) {
        for (final s in [
          RumorSubject.primaryOccupant,
          RumorSubject.decapitatedOccupant,
          RumorSubject.leader,
        ]) {
          final t = visto(m.description, s: s);
          expect(t, isNot(matches(RegExp(r'/|\[|\]|  |\(|\)'))), reason: t);
          final feminino = DungeonGenerationDto.ehFeminino(m.description);
          expect(
            t.contains('foi vista'),
            feminino,
            reason: '${m.description}: $t',
          );
        }
      }
    });

    test('femininos da lista batem com as palavras do livro', () {
      for (final nome in [
        'Gosma Ocre',
        'Lesma Mangual',
        'Quimera',
        'Cocatriz',
        'Harpia',
        'Mantícora',
        'Medusa',
        'Bruxa',
        'Naga Negra',
        'Múmia',
        'Aranha Negra Gigante',
        'Árvore Maldita',
        'Vinha Mortal',
        'Gárgula',
        'Aparição',
        'Banshee',
        'Esfera da Aniquilação',
        'Centopeia Gigante',
        'Hiena',
        'Raposa',
        'Formiga Gigante',
        'Cobra Venenosa',
        'Mosca Gigante',
        'Águia Gigante',
        'Víbora Gigante',
        'Fera Refratora',
      ]) {
        expect(DungeonGenerationDto.ehFeminino(nome), isTrue, reason: nome);
      }
      for (final nome in [
        'Fantasma',
        'Cultista',
        'Troglodita',
        'Puma',
        'Dragão',
        'Necromante',
        'Oni Mago',
        'Elemental do Fogo',
      ]) {
        expect(DungeonGenerationDto.ehFeminino(nome), isFalse, reason: nome);
      }
    });

    test('porte da masmorra pela Coluna 9 (LB1 p. 143)', () {
      String porte(String f) => DungeonGenerationDto(
        type: DungeonType.naturalCaves,
        builderOrInhabitant: DungeonBuilder.dwarves,
        status: DungeonStatus.lost,
        objective: DungeonObjective.hide,
        target: DungeonTarget.book,
        targetStatus: DungeonTargetStatus.disappeared,
        location: DungeonLocation.frozenMountain,
        entry: DungeonEntry.smallCave,
        sizeFormula: f,
        occupantI: '',
        occupantII: '',
        leader: '',
        rumorSubject: RumorSubject.drunkPeasant,
        rumorAction: RumorAction.cursed,
        rumorLocation: RumorLocation.nearbyVillage,
      ).sizeLabel;
      expect(porte('1d6 + 6 salas'), 'Pequena');
      expect(porte('2d6 + 4 salas'), 'Média');
      expect(porte('3d6 + 6 salas'), 'Grande');
    });
  });
}
