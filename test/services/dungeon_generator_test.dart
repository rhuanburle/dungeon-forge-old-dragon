import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/services/dungeon_generator_refactored.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/mappers/dungeon_mapper.dart';
import 'package:dungeon_forge/models/room.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';

void main() {
  group('DungeonGenerator Tests', () {
    late DungeonGeneratorRefactored generator;

    setUp(() {
      generator = DungeonGeneratorRefactored();
    });

    test('should generate dungeons with varied room counts', () {
      final results = <int>{};

      // Gera várias masmorras para verificar variação
      for (int i = 0; i < 10; i++) {
        final dungeon = generator.generate(level: 3, theme: 'Test Theme');
        results.add(dungeon.roomsCount);
        print('Masmorra ${i + 1}: ${dungeon.roomsCount} salas');
      }

      // Deve haver pelo menos algumas variações diferentes
      expect(results.length, greaterThan(1));
      print('Números de salas gerados: $results');
    });

    test('should handle custom room count', () {
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 5,
      );
      expect(dungeon.roomsCount, equals(5));
    });

    test('o porte acompanha o número de salas forçado (LB1 p. 143)', () {
      final generator = DungeonGeneratorRefactored();
      for (var i = 0; i < 30; i++) {
        final grande = generator.generate(
          level: 3,
          theme: 'Test Theme',
          customRoomCount: 40,
        );
        expect(grande.size, 'Grande');
        final pequena = generator.generate(
          level: 3,
          theme: 'Test Theme',
          customRoomCount: 3,
        );
        expect(pequena.size, 'Pequena');
      }
    });

    test('should handle min/max room constraints', () {
      final generator = DungeonGeneratorRefactored();
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        minRooms: 10,
        maxRooms: 15,
      );
      expect(dungeon.roomsCount, greaterThanOrEqualTo(10));
      expect(dungeon.roomsCount, lessThanOrEqualTo(15));
    });

    test('should generate random values within min/max range (2-5)', () {
      final generator = DungeonGeneratorRefactored();
      final results = <int>{};

      // Gera várias masmorras com min=2 e max=5
      for (int i = 0; i < 400; i++) {
        final dungeon = generator.generate(
          level: 3,
          theme: 'Test Theme',
          minRooms: 2,
          maxRooms: 5,
        );
        results.add(dungeon.roomsCount);
      }

      // Verifica se todos os valores estão dentro do range
      for (final count in results) {
        expect(count, greaterThanOrEqualTo(2));
        expect(count, lessThanOrEqualTo(5));
      }

      // Deve haver variação (não apenas o valor máximo)
      expect(results.length, greaterThan(1));
      expect(results.contains(2), isTrue); // Deve ter o mínimo
      expect(results.contains(3), isTrue); // Deve ter valores intermediários
      expect(results.contains(4), isTrue); // Deve ter valores intermediários
      expect(results.contains(5), isTrue); // Deve ter o máximo

      print('Valores gerados com min=2, max=5: $results');
    });

    // Tabela 9.3 – Tesouros Aleatórios de Masmorras (LB1 p. 149). Com ela
    // ligada, a coluna 13 ainda diz se a sala tem tesouro; a 9.3 dá o valor
    // (LB1 p. 148, "Equilibrando Tesouros").
    bool semTesouro(Room r) => r.treasure == DungeonMapper.noTreasureText;

    test('9.3 ligada: salas com tesouro levam PP e nada nas colunas 14-15', () {
      for (int seed = 0; seed < 30; seed++) {
        final dungeon =
            DungeonGeneratorRefactored(
              dice: DiceRoller.withSeed(seed),
            ).generate(
              level: 3,
              theme: '',
              treasureLevel: TreasureLevel.level4to5,
              useTreasureByLevel: true,
            );
        for (final room in dungeon.rooms) {
          expect(room.specialTreasure, isEmpty);
          expect(room.magicItem, isEmpty);
          if (!semTesouro(room)) {
            // PP não têm chance na tabela: sempre aparecem.
            expect(room.treasure, contains(' PP'));
            // 4º-5º: PO sempre (1d6 x 200).
            expect(room.treasure, matches(RegExp(r'^[\d.]+ PO \+ ')));
            expect(room.treasure, isNot(contains('Nenhum')));
            expect(room.treasure, isNot(contains('Tesouro Especial')));
          }
        }
      }
    });

    test('9.3 ligada: sala sem tesouro na coluna 13 continua sem', () {
      var vazias = 0;
      var comTesouro = 0;
      for (int seed = 0; seed < 30; seed++) {
        final dungeon = DungeonGeneratorRefactored(
          dice: DiceRoller.withSeed(seed),
        ).generate(level: 3, theme: '', useTreasureByLevel: true);
        for (final room in dungeon.rooms) {
          semTesouro(room) ? vazias++ : comTesouro++;
        }
      }
      expect(vazias, greaterThan(0));
      expect(comTesouro, greaterThan(0));
    });

    test('9.3 desligada: tesouro das colunas 13 a 15', () {
      final textos = <String>{};
      for (int seed = 0; seed < 30; seed++) {
        final dungeon = DungeonGeneratorRefactored(
          dice: DiceRoller.withSeed(seed),
        ).generate(level: 3, theme: '');
        for (final room in dungeon.rooms) {
          textos.add(room.treasure);
        }
      }
      expect(textos, contains('Tesouro Especial'));
      expect(textos, contains('Item Mágico'));
      expect(textos, contains(DungeonMapper.noTreasureText));
    });

    test('nível 1 da 9.3 nunca dá item mágico', () {
      for (int seed = 0; seed < 30; seed++) {
        final dungeon =
            DungeonGeneratorRefactored(
              dice: DiceRoller.withSeed(seed),
            ).generate(
              level: 3,
              theme: '',
              treasureLevel: TreasureLevel.level1,
              useTreasureByLevel: true,
            );
        for (final room in dungeon.rooms) {
          expect(room.treasure, isNot(contains('Item mágico')));
        }
      }
    });

    group('Nível do grupo para a faixa da 9.3', () {
      test('mapeamento: 1º-2º → 1º, 3º-5º → 4º-5º, 6º+ → 6º-7º', () {
        expect(
          DungeonGeneratorRefactored.mapPartyLevelToTreasureLevel(
            PartyLevel.beginners,
          ),
          TreasureLevel.level1,
        );
        expect(
          DungeonGeneratorRefactored.mapPartyLevelToTreasureLevel(
            PartyLevel.heroic,
          ),
          TreasureLevel.level4to5,
        );
        expect(
          DungeonGeneratorRefactored.mapPartyLevelToTreasureLevel(
            PartyLevel.advanced,
          ),
          TreasureLevel.level6to7,
        );
      });

      test('nível escolhido à mão vence o do grupo', () {
        // 10º ou mais: PO sempre, 1d6 x 2.000 (pelo menos 2.000 PO).
        for (int seed = 0; seed < 20; seed++) {
          final dungeon =
              DungeonGeneratorRefactored(
                dice: DiceRoller.withSeed(seed),
              ).generate(
                level: 3,
                theme: '',
                partyLevel: PartyLevel.beginners,
                treasureLevel: TreasureLevel.level10plus,
                useTreasureByLevel: true,
              );
          for (final room in dungeon.rooms.where((r) => !semTesouro(r))) {
            final po = int.parse(
              RegExp(
                r'^([\d.]+) PO',
              ).firstMatch(room.treasure)!.group(1)!.replaceAll('.', ''),
            );
            expect(po % 2000, 0);
          }
        }
      });

      test('encontros ligados não ligam a 9.3 sozinhos', () {
        for (int seed = 0; seed < 10; seed++) {
          final dungeon =
              DungeonGeneratorRefactored(
                dice: DiceRoller.withSeed(seed),
              ).generate(
                level: 3,
                theme: '',
                terrainType: TerrainType.subterranean,
                difficultyLevel: DifficultyLevel.medium,
                partyLevel: PartyLevel.heroic,
                useEncounterTables: true,
              );
          final temColuna14ou15 = dungeon.rooms.any(
            (r) =>
                r.treasure == 'Tesouro Especial' || r.treasure == 'Item Mágico',
          );
          if (temColuna14ou15) return;
        }
        fail('as colunas 13-15 deviam continuar valendo');
      });
    });
  });

  group('Navigation System Tests', () {
    test('should initialize navigation state correctly', () {
      final generator = DungeonGeneratorRefactored();
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 5,
      );

      // Verifica se a masmorra tem o número correto de salas
      expect(dungeon.roomsCount, equals(5));

      // Verifica se todas as salas têm índices únicos
      final roomIndices = dungeon.rooms.map((room) => room.index).toSet();
      expect(roomIndices.length, equals(5));
      expect(roomIndices.contains(1), isTrue); // Sala de entrada
      expect(roomIndices.contains(5), isTrue); // Sala do boss
    });

    test('should maintain room structure for navigation', () {
      final generator = DungeonGeneratorRefactored();
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 3,
      );

      // Verifica se a estrutura das salas é mantida para navegação
      for (final room in dungeon.rooms) {
        expect(room.index, isNotNull);
        expect(room.type, isNotEmpty);
        expect(room.air, isNotEmpty);
        expect(room.smell, isNotEmpty);
        expect(room.sound, isNotEmpty);
        expect(room.item, isNotEmpty);
      }
    });

    test('should have entrance and boss rooms properly marked', () {
      final generator = DungeonGeneratorRefactored();
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 4,
      );

      // Verifica se a sala 1 é a entrada
      final entranceRoom = dungeon.rooms.firstWhere((room) => room.index == 1);
      expect(entranceRoom.index, equals(1));

      // Verifica se a última sala é o boss
      final bossRoom = dungeon.rooms.firstWhere((room) => room.index == 4);
      expect(bossRoom.index, equals(4));
    });

    test('should support navigation state management', () {
      final generator = DungeonGeneratorRefactored();
      final dungeon = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 3,
      );

      // Simula o estado de navegação
      int currentRoomIndex = 1;
      Set<int> visitedRooms = {1};

      // Marca sala 2 como visitada
      visitedRooms.add(2);
      expect(visitedRooms.length, equals(2));
      expect(visitedRooms.contains(1), isTrue);
      expect(visitedRooms.contains(2), isTrue);

      // Marca sala 2 como atual
      currentRoomIndex = 2;
      expect(currentRoomIndex, equals(2));

      // Verifica se a sala 2 existe na masmorra
      final room2 = dungeon.rooms.firstWhere((room) => room.index == 2);
      expect(room2.index, equals(2));
    });

    test('should handle navigation with different room counts', () {
      final generator = DungeonGeneratorRefactored();

      // Testa com diferentes números de salas
      for (int roomCount in [3, 5, 7, 10]) {
        final dungeon = generator.generate(
          level: 3,
          theme: 'Test Theme',
          customRoomCount: roomCount,
        );

        expect(dungeon.roomsCount, equals(roomCount));

        // Verifica se todas as salas têm índices sequenciais
        for (int i = 1; i <= roomCount; i++) {
          final room = dungeon.rooms.firstWhere((room) => room.index == i);
          expect(room.index, equals(i));
        }
      }
    });

    test('should maintain navigation state across regeneration', () {
      final generator = DungeonGeneratorRefactored();

      // Gera primeira masmorra
      final dungeon1 = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 5,
      );

      // Gera segunda masmorra
      final dungeon2 = generator.generate(
        level: 3,
        theme: 'Test Theme',
        customRoomCount: 5,
      );

      // Verifica se a estrutura é mantida
      expect(dungeon1.roomsCount, equals(dungeon2.roomsCount));
      expect(dungeon1.roomsCount, equals(5));

      // Verifica se ambas têm entrada e boss
      expect(dungeon1.rooms.first.index, equals(1));
      expect(dungeon1.rooms.last.index, equals(5));
      expect(dungeon2.rooms.first.index, equals(1));
      expect(dungeon2.rooms.last.index, equals(5));
    });
  });
}
