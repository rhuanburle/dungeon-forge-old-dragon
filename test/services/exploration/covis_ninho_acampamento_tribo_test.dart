import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/exploration.dart';

void main() {
  group('Ninhos, acampamentos e tribos (Tabelas 4.21 a 4.24, Guia Ermos p. 59-61)', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.21 - Ninhos Deep Verification', () {
      test(
        'Roll 1: Águia Gigante (1d6) + Plataforma rochosa - Dice Resolution',
        () {
          // Test multiple iterations to verify dice resolution
          for (int i = 0; i < 10; i++) {
            final nest = service.generateNestWithRoll(1);

            // Verify owner format and dice resolution
            expect(nest.owner, matches(RegExp(r'^\d+ Águias? Gigantes?$')));
            final ownerNumber = int.parse(nest.owner.split(' ')[0]);
            expect(ownerNumber, greaterThanOrEqualTo(1));
            expect(ownerNumber, lessThanOrEqualTo(6));

            // Verify characteristic is static
            expect(nest.characteristic, equals('Plataforma rochosa'));
          }
        },
      );

      test(
        'Roll 2: Pégaso (1d6) + Oco no topo de árvores - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final nest = service.generateNestWithRoll(2);

            expect(nest.owner, matches(RegExp(r'^\d+ Pégasos?$')));
            final ownerNumber = int.parse(nest.owner.split(' ')[0]);
            expect(ownerNumber, greaterThanOrEqualTo(1));
            expect(ownerNumber, lessThanOrEqualTo(6));

            expect(nest.characteristic, equals('Oco no topo de árvores'));
          }
        },
      );

      test('Roll 3: Wyvern (1d4) + Grutas de pedra - Dice Resolution', () {
        for (int i = 0; i < 10; i++) {
          final nest = service.generateNestWithRoll(3);

          expect(nest.owner, matches(RegExp(r'^\d+ Wyverns?$')));
          final ownerNumber = int.parse(nest.owner.split(' ')[0]);
          expect(ownerNumber, greaterThanOrEqualTo(1));
          expect(ownerNumber, lessThanOrEqualTo(4));

          expect(nest.characteristic, equals('Grutas de pedra'));
        }
      });

      test('Roll 4: Grifo (1d4) + Ninho de gravetos - Dice Resolution', () {
        for (int i = 0; i < 10; i++) {
          final nest = service.generateNestWithRoll(4);

          expect(nest.owner, matches(RegExp(r'^\d+ Grifos?$')));
          final ownerNumber = int.parse(nest.owner.split(' ')[0]);
          expect(ownerNumber, greaterThanOrEqualTo(1));
          expect(ownerNumber, lessThanOrEqualTo(4));

          expect(nest.characteristic, equals('Ninho de gravetos'));
        }
      });

      test('Roll 5: Harpia (1d4) + Contém 1d3 ovos - Dice Resolution', () {
        for (int i = 0; i < 10; i++) {
          final nest = service.generateNestWithRoll(5);

          expect(nest.owner, matches(RegExp(r'^\d+ Harpias?$')));
          final ownerNumber = int.parse(nest.owner.split(' ')[0]);
          expect(ownerNumber, greaterThanOrEqualTo(1));
          expect(ownerNumber, lessThanOrEqualTo(4));

          expect(nest.characteristic, matches(RegExp(r'^Contém \d+ ovos?$')));
          final eggNumber = int.parse(nest.characteristic.split(' ')[1]);
          expect(eggNumber, greaterThanOrEqualTo(1));
          expect(eggNumber, lessThanOrEqualTo(3));
        }
      });

      test(
        'Roll 6: Mantícora (1d4) + Contém 1d2 filhotes - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final nest = service.generateNestWithRoll(6);

            expect(nest.owner, matches(RegExp(r'^\d+ Mantícoras?$')));
            final ownerNumber = int.parse(nest.owner.split(' ')[0]);
            expect(ownerNumber, greaterThanOrEqualTo(1));
            expect(ownerNumber, lessThanOrEqualTo(4));

            expect(
              nest.characteristic,
              matches(RegExp(r'^Contém \d+ filhotes?$')),
            );
            final babyNumber = int.parse(nest.characteristic.split(' ')[1]);
            expect(babyNumber, greaterThanOrEqualTo(1));
            expect(babyNumber, lessThanOrEqualTo(2));
          }
        },
      );
    });

    group('Table 4.22 - Acampamentos Deep Verification', () {
      test(
        'Roll 1: Bandidos (2d4 x 10) + Elfos (2d10 x 10) + Paliçada - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(1, 1, 1, 1, 1);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 1, 1, 1, 1)
                .special;
            expect(camp.special, startsWith('Não se aplica'));

            // Verify bandidos calculation: 2d4 x 10
            expect(camp.type, matches(RegExp(r'^\d+ bandidos$')));
            final banditNumber = int.parse(camp.type.split(' ')[0]);
            expect(
              banditNumber,
              greaterThanOrEqualTo(20),
            ); // 2d4 minimum = 2, so 2*10 = 20
            expect(
              banditNumber,
              lessThanOrEqualTo(80),
            ); // 2d4 maximum = 8, so 8*10 = 80
            expect(banditNumber % 10, equals(0)); // Must be multiple of 10

            // Verify elfos calculation: 2d10 x 10
            expect(special, matches(RegExp(r'^\d+ elfos$')));
            final elfNumber = int.parse(special.split(' ')[0]);
            expect(
              elfNumber,
              greaterThanOrEqualTo(20),
            ); // 2d10 minimum = 2, so 2*10 = 20
            expect(
              elfNumber,
              lessThanOrEqualTo(200),
            ); // 2d10 maximum = 20, so 20*10 = 200
            expect(elfNumber % 10, equals(0)); // Must be multiple of 10

            expect(camp.tents, equals('1 a cada 25 membros'));
            expect(camp.watch, equals('Guardas dormindo'));
            expect(camp.defenses, equals('Paliçada'));
          }
        },
      );

      test(
        'Roll 2: Bárbaros (3d10 x 10) + Anões (4d10 x 10) + Muro de terra - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(2, 2, 2, 2, 2);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 2, 2, 2, 2)
                .special;
            expect(camp.special, startsWith('Não se aplica'));

            // Verify bárbaros calculation: 3d10 x 10
            expect(camp.type, matches(RegExp(r'^\d+ bárbaros$')));
            final barbarianNumber = int.parse(camp.type.split(' ')[0]);
            expect(
              barbarianNumber,
              greaterThanOrEqualTo(30),
            ); // 3d10 minimum = 3, so 3*10 = 30
            expect(
              barbarianNumber,
              lessThanOrEqualTo(300),
            ); // 3d10 maximum = 30, so 30*10 = 300
            expect(barbarianNumber % 10, equals(0)); // Must be multiple of 10

            // Verify anões calculation: 4d10 x 10
            expect(special, matches(RegExp(r'^\d+ anões$')));
            final dwarfNumber = int.parse(special.split(' ')[0]);
            expect(
              dwarfNumber,
              greaterThanOrEqualTo(40),
            ); // 4d10 minimum = 4, so 4*10 = 40
            expect(
              dwarfNumber,
              lessThanOrEqualTo(400),
            ); // 4d10 maximum = 40, so 40*10 = 400
            expect(dwarfNumber % 10, equals(0)); // Must be multiple of 10

            expect(camp.tents, equals('1 a cada 10 membros'));
            expect(camp.watch, equals('Sentinelas alertas'));
            expect(camp.defenses, equals('Muro de terra'));
          }
        },
      );

      test(
        'Roll 3: Cultistas (2d4) + Jogue na tabela 4.23 + Forte abandonado - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(3, 3, 3, 3, 3);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 3, 3, 3, 3)
                .special;
            expect(camp.special, startsWith('Não se aplica'));

            // Verify cultistas calculation: 2d4
            expect(camp.type, matches(RegExp(r'^\d+ cultistas$')));
            final cultistNumber = int.parse(camp.type.split(' ')[0]);
            expect(cultistNumber, greaterThanOrEqualTo(2)); // 2d4 minimum = 2
            expect(cultistNumber, lessThanOrEqualTo(8)); // 2d4 maximum = 8

            expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
            expect(camp.tents, equals('1 a cada 5 membros'));
            expect(camp.watch, equals('Vigias em ronda'));
            expect(camp.defenses, equals('Forte abandonado'));
          }
        },
      );

      test(
        'Roll 4: Mercenários (7d6) + Jogue na tabela 4.23 + Torre de vigília - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(4, 4, 4, 4, 4);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 4, 4, 4, 4)
                .special;
            expect(camp.special, startsWith('Não se aplica'));

            // Verify mercenários calculation: 7d6
            expect(camp.type, matches(RegExp(r'^\d+ mercenários$')));
            final mercenaryNumber = int.parse(camp.type.split(' ')[0]);
            expect(mercenaryNumber, greaterThanOrEqualTo(7)); // 7d6 minimum = 7
            expect(mercenaryNumber, lessThanOrEqualTo(42)); // 7d6 maximum = 42

            expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
            expect(camp.tents, equals('Apenas uma grande tenda'));
            expect(camp.watch, equals('Cães de guarda'));
            expect(camp.defenses, equals('Torre de vigília'));
          }
        },
      );

      test(
        'Roll 5: Patrulha (2d6) + Jogue na tabela 4.23 + Sem defesas - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(5, 5, 5, 5, 5);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 5, 5, 5, 5)
                .special;
            expect(camp.special, startsWith('Não se aplica'));

            // Verify patrulha calculation: 2d6
            expect(
              camp.type,
              matches(RegExp(r'^uma patrulha de \d+ membros?$')),
            );
            final patrolNumber = int.parse(camp.type.split(' ')[3]);
            expect(patrolNumber, greaterThanOrEqualTo(2)); // 2d6 minimum = 2
            expect(patrolNumber, lessThanOrEqualTo(12)); // 2d6 maximum = 12

            expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
            expect(camp.tents, equals('Não há tendas'));
            expect(camp.watch, equals('Patrulha montada'));
            expect(camp.defenses, equals('Sem defesas'));
          }
        },
      );

      test(
        'Roll 6: Especial + Jogue na tabela 4.23 + Sem defesas - Dice Resolution',
        () {
          for (int i = 0; i < 10; i++) {
            final camp = service.generateCampWithRolls(6, 6, 6, 6, 6);
            // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
            final special = service
                .generateCampWithRolls(6, 6, 6, 6, 6)
                .special;

            expect(camp.type, equals(camp.special));
            expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
            expect(camp.tents, equals('Não há tendas'));
            expect(camp.watch, equals('Sem vigília'));
            expect(camp.defenses, equals('Sem defesas'));
          }
        },
      );
    });

    group('Table 4.23 - Tribos Deep Verification', () {
      test('Subterranean - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Orc',
          'Hobgoblin',
          'Goblin',
          'Drakold',
          'Homem das Cavernas',
          'Sahuagin',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(HexTerrain.ocean, roll);

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });

      test('Forests - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Orc',
          'Goblin',
          'Ogro',
          'Hobgoblin',
          'Sibilantes',
          'Gnoll',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(HexTerrain.forest, roll);

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });

      test('Plains - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Orc',
          'Goblin',
          'Ogro',
          'Hobgoblin',
          'Homem Lagarto',
          'Gnoll',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(HexTerrain.plain, roll);

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });

      test('Deserts - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Ogro',
          'Goblin',
          'Orc',
          'Drakold',
          'Homem das Cavernas',
          'Sibilantes',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(HexTerrain.desert, roll);

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });

      test('Hills - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Goblin',
          'Hobgoblin',
          'Ogro',
          'Orc',
          'Kobold',
          'Bugbear',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(HexTerrain.hill, roll);

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });

      test('Mountains - All Rolls (1-6) - Dice Resolution', () {
        final expectedTypes = [
          'Ogro',
          'Orc',
          'Goblin',
          'Trogloditas',
          'Kobold',
          'Bugbear',
        ];

        for (int roll = 1; roll <= 6; roll++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.mountain,
            roll,
          );

          expect(tribe.type, equals(expectedTypes[roll - 1]));

          // Verify member count calculations based on type
          _verifyTribeMemberCalculations(tribe);
        }
      });
    });

    group('Table 4.24 - Detalhando Membros Deep Verification', () {
      test('Bugbear (6d6) - Member Calculations', () {
        for (int i = 0; i < 10; i++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.hill,
            6,
          ); // Bugbear

          expect(tribe.type, equals('Bugbear'));

          // Verify member count: 6d6
          expect(tribe.members, greaterThanOrEqualTo(6)); // 6d6 minimum = 6
          expect(tribe.members, lessThanOrEqualTo(36)); // 6d6 maximum = 36

          // Verify soldiers: 2 a cada 5
          expect(tribe.soldiers, equals((tribe.members * 2) ~/ 5));

          // Verify leaders: always 1
          expect(tribe.leaders, equals(1));

          // Verify religious: none for Bugbear
          expect(tribe.religious, equals(0));

          // Verify special: none for Bugbear
          expect(tribe.special, equals(0));
        }
      });

      test('Drakold (4d10 x 10) - Member Calculations', () {
        for (int i = 0; i < 10; i++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.ocean,
            4,
          ); // Drakold

          expect(tribe.type, equals('Drakold'));

          // Verify member count: 4d10 x 10
          expect(
            tribe.members,
            greaterThanOrEqualTo(40),
          ); // 4d10 minimum = 4, so 4*10 = 40
          expect(
            tribe.members,
            lessThanOrEqualTo(400),
          ); // 4d10 maximum = 40, so 40*10 = 400
          expect(tribe.members % 10, equals(0)); // Must be multiple of 10

          // Verify soldiers: 1 a cada 10
          expect(tribe.soldiers, equals(tribe.members ~/ 10));

          // Drakold não tem Líder ("-" na 4.24, Guia Ermos p. 61)
          expect(tribe.leaders, equals(0));

          // Verify religious: 1 a cada 100
          expect(tribe.religious, equals(tribe.members ~/ 100));

          // Verify special: none for Drakold
          expect(tribe.special, equals(0));
        }
      });

      test('Goblin (4d10 x 10) - Member Calculations', () {
        for (int i = 0; i < 10; i++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.hill,
            1,
          ); // Goblin

          expect(tribe.type, equals('Goblin'));

          // Verify member count: 4d10 x 10
          expect(
            tribe.members,
            greaterThanOrEqualTo(40),
          ); // 4d10 minimum = 4, so 4*10 = 40
          expect(
            tribe.members,
            lessThanOrEqualTo(400),
          ); // 4d10 maximum = 40, so 40*10 = 400
          expect(tribe.members % 10, equals(0)); // Must be multiple of 10

          // Verify soldiers: 1 a cada 5
          // Goblin: 1 a cada 5 (4.24, Guia Ermos p. 61)
          expect(tribe.soldiers, equals(tribe.members ~/ 5));

          // Verify leaders: always 1
          expect(tribe.leaders, equals(1));

          // Verify religious: 1 a cada 100
          expect(tribe.religious, equals(tribe.members ~/ 100));

          // Verify special: 1 a cada 50
          expect(tribe.special, equals(tribe.members ~/ 50));
        }
      });

      test('Ogro (2d10) - Member Calculations', () {
        for (int i = 0; i < 10; i++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.desert,
            1,
          ); // Ogro

          expect(tribe.type, equals('Ogro'));

          // Verify member count: 2d10
          expect(tribe.members, greaterThanOrEqualTo(2)); // 2d10 minimum = 2
          expect(tribe.members, lessThanOrEqualTo(20)); // 2d10 maximum = 20

          // Verify soldiers: 3 a cada 5
          expect(tribe.soldiers, equals((tribe.members * 3) ~/ 5));

          // Verify leaders: always 1
          expect(tribe.leaders, equals(1));

          // Verify religious: none for Ogro
          expect(tribe.religious, equals(0));

          // Verify special: none for Ogro
          expect(tribe.special, equals(0));
        }
      });

      test('Orc (3d10 x 10) - Member Calculations', () {
        for (int i = 0; i < 10; i++) {
          final tribe = service.generateTribeWithRoll(
            HexTerrain.ocean,
            1,
          ); // Orc

          expect(tribe.type, equals('Orc'));

          // Verify member count: 3d10 x 10
          expect(
            tribe.members,
            greaterThanOrEqualTo(30),
          ); // 3d10 minimum = 3, so 3*10 = 30
          expect(
            tribe.members,
            lessThanOrEqualTo(300),
          ); // 3d10 maximum = 30, so 30*10 = 300
          expect(tribe.members % 10, equals(0)); // Must be multiple of 10

          // Verify soldiers: 3 a cada 5
          expect(tribe.soldiers, equals((tribe.members * 3) ~/ 5));

          // Verify leaders: always 1
          expect(tribe.leaders, equals(1));

          // Verify religious: 1 a cada 100
          expect(tribe.religious, equals(tribe.members ~/ 100));

          // Verify special: 1 a cada 50
          expect(tribe.special, equals(tribe.members ~/ 50));
        }
      });
    });

    test('o sorteado sai das linhas da tabela', () {
      for (var i = 0; i < 30; i++) {
        expect(
          service.generateNest().owner,
          matches(
            RegExp(
              r'^\d+ (Águias? Gigantes?|Pégasos?|Wyverns?|Grifos?|Harpias?|Mantícoras?)$',
            ),
          ),
        );
        expect([
          'Paliçada',
          'Muro de terra',
          'Forte abandonado',
          'Torre de vigília',
          'Sem defesas',
        ], contains(service.generateCamp().defenses));
        for (final terreno in HexTerrain.values) {
          _verifyTribeMemberCalculations(service.generateTribe(terreno));
        }
      }
    });
  });
}

/// Tabela 4.24 (Guia Ermos p. 61): membros (mín., máx., múltiplo),
/// soldados (n a cada d), líder, religiosos (1 a cada r) e especiais.
const _table424 = {
  'Bugbear': (6, 36, 1, 2, 5, 1, 0, <String, int>{}),
  'Drakold': (40, 400, 10, 1, 10, 0, 100, <String, int>{}),
  'Gnoll': (20, 200, 10, 1, 5, 1, 0, <String, int>{}),
  'Goblin': (40, 400, 10, 1, 5, 1, 100, {'Batedor': 50}),
  'Hobgoblin': (
    20,
    200,
    10,
    1,
    5,
    1,
    0,
    {'Batedor': 20, 'Montado': 25, 'Campeão': 25},
  ),
  'Homem das Cavernas': (30, 300, 10, 1, 10, 1, 0, <String, int>{}),
  'Homem Lagarto': (10, 40, 10, 2, 5, 1, 20, {'Campeão': 10}),
  'Kobold': (40, 400, 10, 1, 10, 0, 100, <String, int>{}),
  'Ogro': (2, 20, 1, 3, 5, 1, 0, <String, int>{}),
  'Orc': (30, 300, 10, 3, 5, 1, 100, {'Batedor': 50}),
  'Sahuagin': (4, 24, 1, 2, 5, 1, 0, {'Campeão': 10}),
  'Sibilantes': (10, 60, 10, 2, 5, 1, 10, {'Campeão': 15}),
  'Trogloditas': (10, 40, 10, 2, 5, 1, 20, <String, int>{}),
};

void _verifyTribeMemberCalculations(Tribe tribe) {
  final row = _table424[tribe.type];
  expect(row, isNotNull, reason: 'Tipo fora da 4.24: ${tribe.type}');
  final (min, max, step, n, d, leaders, perReligious, specials) = row!;
  final m = tribe.members;
  expect(m, inInclusiveRange(min, max));
  expect(m % step, 0);
  expect(tribe.soldiers, (m * n) ~/ d);
  expect(tribe.leaders, leaders);
  expect(tribe.religious, perReligious == 0 ? 0 : m ~/ perReligious);
  var total = 0;
  for (final entry in specials.entries) {
    final count = m ~/ entry.value;
    total += count;
    // Especial zerado não aparece (tribo pequena não chega a nenhum).
    expect(
      tribe.specialDescription,
      count > 0
          ? contains('${entry.key}: $count')
          : isNot(contains('${entry.key}:')),
    );
  }
  expect(tribe.special, total);
}
