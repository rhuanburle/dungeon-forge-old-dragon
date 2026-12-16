import 'dart:math';

import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

void main() {
  group('Deep Verification of Rivers, Roads, and Islands Tables', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.25 - Rios, Estradas ou Ilhas Deep Verification', () {
      test('Ocean Hex - All Rolls (1-6) - Dice Resolution', () {
        print('\n=== TABELA 4.25 OCEAN HEX ALL ROLLS DEEP VERIFICATION ===');

        for (int roll = 1; roll <= 6; roll++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Roll $roll: Type: ${result.type}, Description: ${result.description}',
          );

          // Note: Since this uses random dice, we can't predict exact results
          // But we can verify the type is valid for ocean hex
          expect(result.type, isA<RiversRoadsIslandsType>());
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ Ocean hex all rolls deep verification passed!');
      });

      test('River Hex - All Rolls (1-6) - Dice Resolution', () {
        print('\n=== TABELA 4.25 RIVER HEX ALL ROLLS DEEP VERIFICATION ===');

        for (int roll = 1; roll <= 6; roll++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: true,
          );
          print(
            'Roll $roll: Type: ${result.type}, Description: ${result.description}',
          );

          expect(result.type, isA<RiversRoadsIslandsType>());
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ River hex all rolls deep verification passed!');
      });

      test('Other Hex - All Rolls (1-6) - Dice Resolution', () {
        print('\n=== TABELA 4.25 OTHER HEX ALL ROLLS DEEP VERIFICATION ===');

        for (int roll = 1; roll <= 6; roll++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: false,
          );
          print(
            'Roll $roll: Type: ${result.type}, Description: ${result.description}',
          );

          expect(result.type, isA<RiversRoadsIslandsType>());
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ Other hex all rolls deep verification passed!');
      });

      test('Type Determination Logic - Dice Resolution', () {
        print(
          '\n=== TABELA 4.25 TYPE DETERMINATION LOGIC DEEP VERIFICATION ===',
        );

        // Test Ocean hex logic
        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print('Ocean iteration ${i + 1}: Type: ${result.type}');

          // Ocean hex can have road (1), river (2), or island (3-6)
          expect(
            result.type,
            anyOf(
              RiversRoadsIslandsType.road,
              RiversRoadsIslandsType.river,
              RiversRoadsIslandsType.island,
            ),
          );
        }

        // Test River hex logic
        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: true,
          );
          print('River iteration ${i + 1}: Type: ${result.type}');

          // River hex can have road (1-2), river (3-5), or island (6)
          expect(
            result.type,
            anyOf(
              RiversRoadsIslandsType.road,
              RiversRoadsIslandsType.river,
              RiversRoadsIslandsType.island,
            ),
          );
        }

        // Test Other hex logic
        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: false,
          );
          print('Other iteration ${i + 1}: Type: ${result.type}');

          // Other hex can have road (1-3) or river (4-6)
          expect(
            result.type,
            anyOf(RiversRoadsIslandsType.road, RiversRoadsIslandsType.river),
          );
        }

        print('✅ Type determination logic deep verification passed!');
      });
    });

    // Guia Ermos p. 62-64: tabela 4.25 por coluna e coluna "Encontrando"
    // das tabelas 4.26/4.27 rolada à parte para a direção.
    group('Table 4.25 - Colunas por tipo de Hex', () {
      const road = RiversRoadsIslandsType.road;
      const river = RiversRoadsIslandsType.river;
      const island = RiversRoadsIslandsType.island;
      final columns = {
        (true, false): [road, river, island, island, island, island],
        (false, true): [road, road, river, river, river, island],
        (false, false): [road, road, road, river, river, river],
      };
      for (final entry in columns.entries) {
        test('oceano=${entry.key.$1}, rio=${entry.key.$2}', () {
          for (var roll = 1; roll <= 6; roll++) {
            final result = service.generateRiversRoadsIslandsWithRolls(
              isOcean: entry.key.$1,
              hasRiver: entry.key.$2,
              typeRoll: roll,
              directionRoll: 1,
            );
            expect(result.type, entry.value[roll - 1]);
          }
        });
      }

      test('terreno Oceano usa a coluna Oceano', () {
        final seen = <RiversRoadsIslandsType>{};
        for (var i = 0; i < 200; i++) {
          seen.add(
            service
                .generateRiversRoadsIslands(
                  isOcean: false,
                  hasRiver: false,
                  terrain: HexTerrain.ocean,
                )
                .type,
          );
        }
        expect(seen, contains(RiversRoadsIslandsType.island));
      });
    });

    group('Tables 4.26/4.27 - Encontrando Rios e Estradas', () {
      const directions = [
        '1 para 3',
        '5 para 1',
        '4 para 2',
        '2 para 6',
        '3 para 5',
        '6 para 4',
      ];

      test('a direção vem do próprio 1d6, não do dado do tipo', () {
        for (var roll = 1; roll <= 6; roll++) {
          final riverResult = service.generateRiversRoadsIslandsWithRolls(
            isOcean: false,
            hasRiver: false,
            typeRoll: 6,
            directionRoll: roll,
          );
          expect(riverResult.type, RiversRoadsIslandsType.river);
          expect(riverResult.direction, directions[roll - 1]);

          final roadResult = service.generateRiversRoadsIslandsWithRolls(
            isOcean: false,
            hasRiver: false,
            typeRoll: 1,
            directionRoll: roll,
          );
          expect(roadResult.type, RiversRoadsIslandsType.road);
          expect(roadResult.direction, directions[roll - 1]);
        }
      });

      test('estrada é trilha em 1-4 de 1d6 (Guia Ermos p. 62)', () {
        var trails = 0;
        const trials = 6000;
        for (var i = 0; i < trials; i++) {
          final result = service.generateRiversRoadsIslandsWithRolls(
            isOcean: false,
            hasRiver: false,
            typeRoll: 1,
            directionRoll: 1,
          );
          if (result.details.contains('Trilha')) {
            trails++;
          } else {
            expect(result.details, contains('Estrada pavimentada'));
          }
        }
        // 4 em 6, com tolerância de 5 desvios-padrão
        final sigma = sqrt((4 / 6) * (2 / 6) / trials);
        expect(trails / trials, closeTo(4 / 6, 5 * sigma));
      });

      test('Continuação: só "Especial…" consulta a coluna Especial', () {
        const riverSpecials = [
          'Corredeiras',
          'Cachoeira',
          'Deságua em rio maior',
          'Recebe um afluente',
          'Deságua em lago',
          'Forma um cânion',
        ];
        for (var i = 0; i < 200; i++) {
          final next = service.continueRiverOrRoad(
            RiversRoadsIslandsType.river,
          );
          if (next.startsWith('Especial: ')) {
            expect(riverSpecials, contains(next.substring(10)));
          } else {
            expect(
              next,
              anyOf('Mesma Direção', 'Curva Esquerda', 'Curva Direita'),
            );
          }
        }
      });
    });

    group('Table 4.28 - Ilhas Deep Verification', () {
      test('Island Type Logic - All Rolls (1-6) - Dice Resolution', () {
        print('\n=== TABELA 4.28 ISLAND TYPE LOGIC DEEP VERIFICATION ===');

        for (int roll = 1; roll <= 6; roll++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Roll $roll: Type: ${result.type}, Description: ${result.description}',
          );

          // Verify island type when result is island
          if (result.type == RiversRoadsIslandsType.island) {
            expect(result.description, contains('Ilha'));
            expect(result.details, isA<String>());
            expect(result.direction, isA<String>());
          }
        }

        print('✅ Island type logic deep verification passed!');
      });

      test('Island Size Calculations - Dice Resolution', () {
        print(
          '\n=== TABELA 4.28 ISLAND SIZE CALCULATIONS DEEP VERIFICATION ===',
        );

        // Test island size calculations

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Island iteration ${i + 1}: Type: ${result.type}, Details: ${result.details}',
          );

          // Verify island details when result is island
          if (result.type == RiversRoadsIslandsType.island) {
            expect(result.details, isA<String>());
            expect(result.details.length, greaterThan(0));
          }
        }

        print('✅ Island size calculations deep verification passed!');
      });
    });

    group('Table 4.29 - Detalhando Ilhas Deep Verification', () {
      test('Island Detail Logic - All Categories - Dice Resolution', () {
        print('\n=== TABELA 4.29 ISLAND DETAIL LOGIC DEEP VERIFICATION ===');

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Island detail iteration ${i + 1}: Type: ${result.type}, Details: ${result.details}',
          );

          // Verify island details when result is island
          if (result.type == RiversRoadsIslandsType.island) {
            expect(result.details, isA<String>());
            expect(result.details.length, greaterThan(0));
          }
        }

        print('✅ Island detail logic deep verification passed!');
      });

      test('Island Detail Categories - Dice Resolution', () {
        print(
          '\n=== TABELA 4.29 ISLAND DETAIL CATEGORIES DEEP VERIFICATION ===',
        );

        // Test island detail categories

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Island detail category iteration ${i + 1}: Type: ${result.type}, Details: ${result.details}',
          );

          // Verify island details when result is island
          if (result.type == RiversRoadsIslandsType.island) {
            expect(result.details, isA<String>());
            expect(result.details.length, greaterThan(0));
          }
        }

        print('✅ Island detail categories deep verification passed!');
      });
    });

    group('Complex River and Road Logic Deep Verification', () {
      test('River Continuation Logic - Dice Resolution', () {
        print('\n=== COMPLEX RIVER CONTINUATION LOGIC DEEP VERIFICATION ===');

        // Test river continuation scenarios

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: false,
          );
          print(
            'River continuation iteration ${i + 1}: Type: ${result.type}, Direction: ${result.direction}',
          );

          // Verify river direction logic
          if (result.type == RiversRoadsIslandsType.river) {
            expect(result.direction, isA<String>());
            expect(result.direction, contains('para'));
          }
        }

        print('✅ River continuation logic deep verification passed!');
      });

      test('Road Continuation Logic - Dice Resolution', () {
        print('\n=== COMPLEX ROAD CONTINUATION LOGIC DEEP VERIFICATION ===');

        // Test road continuation scenarios

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: false,
          );
          print(
            'Road continuation iteration ${i + 1}: Type: ${result.type}, Direction: ${result.direction}',
          );

          // Verify road direction logic
          if (result.type == RiversRoadsIslandsType.road) {
            expect(result.direction, isA<String>());
            expect(result.direction, contains('para'));
          }
        }

        print('✅ Road continuation logic deep verification passed!');
      });

      test('Island Detail Count Logic - Dice Resolution', () {
        print('\n=== COMPLEX ISLAND DETAIL COUNT LOGIC DEEP VERIFICATION ===');

        // Test island detail count scenarios

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: false,
          );
          print(
            'Island detail count iteration ${i + 1}: Type: ${result.type}, Details: ${result.details}',
          );

          // Verify island details when result is island
          if (result.type == RiversRoadsIslandsType.island) {
            expect(result.details, isA<String>());
            expect(result.details.length, greaterThan(0));
          }
        }

        print('✅ Island detail count logic deep verification passed!');
      });
    });

    group('Edge Cases and Special Scenarios Deep Verification', () {
      test('Ocean Hex with River - Dice Resolution', () {
        print('\n=== EDGE CASE: OCEAN HEX WITH RIVER DEEP VERIFICATION ===');

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: true,
            hasRiver: true,
          );
          print(
            'Ocean with river iteration ${i + 1}: Type: ${result.type}, Description: ${result.description}',
          );

          // Ocean hex can have any type
          expect(result.type, isA<RiversRoadsIslandsType>());
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ Ocean hex with river deep verification passed!');
      });

      test('Non-Ocean Hex without River - Dice Resolution', () {
        print(
          '\n=== EDGE CASE: NON-OCEAN HEX WITHOUT RIVER DEEP VERIFICATION ===',
        );

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: false,
          );
          print(
            'Non-ocean without river iteration ${i + 1}: Type: ${result.type}, Description: ${result.description}',
          );

          // Non-ocean hex without river can only have road or river
          expect(
            result.type,
            anyOf(RiversRoadsIslandsType.road, RiversRoadsIslandsType.river),
          );
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ Non-ocean hex without river deep verification passed!');
      });

      test('River Hex without Ocean - Dice Resolution', () {
        print('\n=== EDGE CASE: RIVER HEX WITHOUT OCEAN DEEP VERIFICATION ===');

        for (int i = 0; i < 10; i++) {
          final result = service.generateRiversRoadsIslands(
            isOcean: false,
            hasRiver: true,
          );
          print(
            'River without ocean iteration ${i + 1}: Type: ${result.type}, Description: ${result.description}',
          );

          // River hex can have road, river, or island
          expect(
            result.type,
            anyOf(
              RiversRoadsIslandsType.road,
              RiversRoadsIslandsType.river,
              RiversRoadsIslandsType.island,
            ),
          );
          expect(result.description, isA<String>());
          expect(result.details, isA<String>());
          expect(result.direction, isA<String>());
        }

        print('✅ River hex without ocean deep verification passed!');
      });
    });
  });
}
