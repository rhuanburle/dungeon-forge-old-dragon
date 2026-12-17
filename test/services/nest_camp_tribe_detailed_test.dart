import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';

void main() {
  group('Detailed Nest, Camp, and Tribe Tables Tests', () {
    late ExplorationService service;

    setUp(() {
      service = ExplorationService();
    });

    group('Table 4.21 - Ninhos Detailed Tests', () {
      test('Roll 1: Águia Gigante (1d6) + Plataforma rochosa', () {
        final nest = service.generateNestWithRoll(1);

        expect(nest.owner, matches(RegExp(r'\d+ Águias? Gigantes?')));
        expect(nest.characteristic, equals('Plataforma rochosa'));

        final number = int.parse(nest.owner.split(' ')[0]);
        expect(number, greaterThanOrEqualTo(1));
        expect(number, lessThanOrEqualTo(6));

      });

      test('Roll 2: Pégaso (1d6) + Oco no topo de árvores', () {
        final nest = service.generateNestWithRoll(2);

        expect(nest.owner, matches(RegExp(r'\d+ Pégasos?')));
        expect(nest.characteristic, equals('Oco no topo de árvores'));

        final number = int.parse(nest.owner.split(' ')[0]);
        expect(number, greaterThanOrEqualTo(1));
        expect(number, lessThanOrEqualTo(6));

      });

      test('Roll 3: Wyvern (1d4) + Grutas de pedra', () {
        final nest = service.generateNestWithRoll(3);

        expect(nest.owner, matches(RegExp(r'\d+ Wyverns?')));
        expect(nest.characteristic, equals('Grutas de pedra'));

        final number = int.parse(nest.owner.split(' ')[0]);
        expect(number, greaterThanOrEqualTo(1));
        expect(number, lessThanOrEqualTo(4));

      });

      test('Roll 4: Grifo (1d4) + Ninho de gravetos', () {
        final nest = service.generateNestWithRoll(4);

        expect(nest.owner, matches(RegExp(r'\d+ Grifos?')));
        expect(nest.characteristic, equals('Ninho de gravetos'));

        final number = int.parse(nest.owner.split(' ')[0]);
        expect(number, greaterThanOrEqualTo(1));
        expect(number, lessThanOrEqualTo(4));

      });

      test('Roll 5: Harpia (1d4) + Contém 1d3 ovos', () {
        final nest = service.generateNestWithRoll(5);

        expect(nest.owner, matches(RegExp(r'\d+ Harpias?')));
        expect(nest.characteristic, matches(RegExp(r'Contém \d+ ovos?')));

        final ownerNumber = int.parse(nest.owner.split(' ')[0]);
        expect(ownerNumber, greaterThanOrEqualTo(1));
        expect(ownerNumber, lessThanOrEqualTo(4));

        final eggNumber = int.parse(nest.characteristic.split(' ')[1]);
        expect(eggNumber, greaterThanOrEqualTo(1));
        expect(eggNumber, lessThanOrEqualTo(3));

      });

      test('Roll 6: Mantícora (1d4) + Contém 1d2 filhotes', () {
        final nest = service.generateNestWithRoll(6);

        expect(nest.owner, matches(RegExp(r'\d+ Mantícoras?')));
        expect(nest.characteristic, matches(RegExp(r'Contém \d+ filhotes?')));

        final ownerNumber = int.parse(nest.owner.split(' ')[0]);
        expect(ownerNumber, greaterThanOrEqualTo(1));
        expect(ownerNumber, lessThanOrEqualTo(4));

        final babyNumber = int.parse(nest.characteristic.split(' ')[1]);
        expect(babyNumber, greaterThanOrEqualTo(1));
        expect(babyNumber, lessThanOrEqualTo(2));

      });
    });

    group('Table 4.22 - Acampamentos Detailed Tests', () {
      test('Roll 1: Bandidos (2d4 x 10) + Elfos + Paliçada', () {
        final camp = service.generateCampWithRolls(1, 1, 1, 1, 1);
        // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
        final special = service.generateCampWithRolls(6, 1, 1, 1, 1).special;
        expect(camp.special, startsWith('Não se aplica'));

        expect(camp.type, matches(RegExp(r'\d+ bandidos')));
        expect(special, matches(RegExp(r'\d+ elfos')));
        expect(camp.tents, equals('1 a cada 25 membros'));
        expect(camp.watch, equals('Guardas dormindo'));
        expect(camp.defenses, equals('Paliçada'));

        final banditNumber = int.parse(camp.type.split(' ')[0]);
        expect(banditNumber, greaterThanOrEqualTo(20));
        expect(banditNumber, lessThanOrEqualTo(80));

        final elfNumber = int.parse(special.split(' ')[0]);
        expect(elfNumber, greaterThanOrEqualTo(20));
        expect(elfNumber, lessThanOrEqualTo(200));

      });

      test('Roll 2: Bárbaros (3d10 x 10) + Anões + Muro de terra', () {
        final camp = service.generateCampWithRolls(2, 2, 2, 2, 2);
        // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
        final special = service.generateCampWithRolls(6, 2, 2, 2, 2).special;
        expect(camp.special, startsWith('Não se aplica'));

        expect(camp.type, matches(RegExp(r'\d+ bárbaros')));
        expect(special, matches(RegExp(r'\d+ anões')));
        expect(camp.tents, equals('1 a cada 10 membros'));
        expect(camp.watch, equals('Sentinelas alertas'));
        expect(camp.defenses, equals('Muro de terra'));

        final barbarianNumber = int.parse(camp.type.split(' ')[0]);
        expect(barbarianNumber, greaterThanOrEqualTo(30));
        expect(barbarianNumber, lessThanOrEqualTo(300));

        final dwarfNumber = int.parse(special.split(' ')[0]);
        expect(dwarfNumber, greaterThanOrEqualTo(40));
        expect(dwarfNumber, lessThanOrEqualTo(400));

      });

      test(
        'Roll 3: Cultistas (2d4) + Jogue na tabela 4.23 + Forte abandonado',
        () {
          final camp = service.generateCampWithRolls(3, 3, 3, 3, 3);
          // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
          final special = service.generateCampWithRolls(6, 3, 3, 3, 3).special;
          expect(camp.special, startsWith('Não se aplica'));

          expect(camp.type, matches(RegExp(r'\d+ cultistas')));
          expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
          expect(camp.tents, equals('1 a cada 5 membros'));
          expect(camp.watch, equals('Vigias em ronda'));
          expect(camp.defenses, equals('Forte abandonado'));

          final cultistNumber = int.parse(camp.type.split(' ')[0]);
          expect(cultistNumber, greaterThanOrEqualTo(2));
          expect(cultistNumber, lessThanOrEqualTo(8));

        },
      );

      test(
        'Roll 4: Mercenários (7d6) + Jogue na tabela 4.23 + Torre de vigília',
        () {
          final camp = service.generateCampWithRolls(4, 4, 4, 4, 4);
          // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
          final special = service.generateCampWithRolls(6, 4, 4, 4, 4).special;
          expect(camp.special, startsWith('Não se aplica'));

          expect(camp.type, matches(RegExp(r'\d+ mercenários')));
          expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
          expect(camp.tents, equals('Apenas uma grande tenda'));
          expect(camp.watch, equals('Cães de guarda'));
          expect(camp.defenses, equals('Torre de vigília'));

          final mercenaryNumber = int.parse(camp.type.split(' ')[0]);
          expect(mercenaryNumber, greaterThanOrEqualTo(7));
          expect(mercenaryNumber, lessThanOrEqualTo(42));

        },
      );

      test('Roll 5: Patrulha (2d6) + Jogue na tabela 4.23 + Sem defesas', () {
        final camp = service.generateCampWithRolls(5, 5, 5, 5, 5);
        // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
        final special = service.generateCampWithRolls(6, 5, 5, 5, 5).special;
        expect(camp.special, startsWith('Não se aplica'));

        expect(camp.type, matches(RegExp(r'^uma patrulha de \d+ membros?$')));
        expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
        expect(camp.tents, equals('Não há tendas'));
        expect(camp.watch, equals('Patrulha montada'));
        expect(camp.defenses, equals('Sem defesas'));

        final patrolNumber = int.parse(camp.type.split(' ')[3]);
        expect(patrolNumber, greaterThanOrEqualTo(2));
        expect(patrolNumber, lessThanOrEqualTo(12));

      });

      test('Roll 6: Especial + Jogue na tabela 4.23 + Sem defesas', () {
        final camp = service.generateCampWithRolls(6, 6, 6, 6, 6);
        // A coluna Especial só vale para o tipo 6 "Especial…" (Guia Ermos p. 60).
        final special = service.generateCampWithRolls(6, 6, 6, 6, 6).special;

        expect(camp.type, equals(camp.special));
        expect(special, isNot(contains('tabela'))); // povo da 4.23, p. 56
        expect(camp.tents, equals('Não há tendas'));
        expect(camp.watch, equals('Sem vigília'));
        expect(camp.defenses, equals('Sem defesas'));

      });
    });

    group('Table 4.23 - Tribos Detailed Tests', () {
      test('Subterranean - Roll 1: Orc', () {
        final tribe = service.generateTribeWithRoll(HexTerrain.ocean, 1);

        expect(tribe.type, equals('Orc'));
        expect(tribe.members, greaterThanOrEqualTo(30));
        expect(tribe.members, lessThanOrEqualTo(300));
        expect(tribe.soldiers, greaterThanOrEqualTo(18));
        expect(tribe.soldiers, lessThanOrEqualTo(180));
        expect(tribe.leaders, equals(1));
        expect(tribe.religious, greaterThanOrEqualTo(0));
        expect(tribe.religious, lessThanOrEqualTo(3));
        expect(tribe.special, greaterThanOrEqualTo(0));
        expect(tribe.special, lessThanOrEqualTo(6));

      });

      test('Forests - Roll 1: Orc', () {
        final tribe = service.generateTribeWithRoll(HexTerrain.forest, 1);

        expect(tribe.type, equals('Orc'));
        expect(tribe.members, greaterThanOrEqualTo(30));
        expect(tribe.members, lessThanOrEqualTo(300));
        expect(tribe.soldiers, greaterThanOrEqualTo(18));
        expect(tribe.soldiers, lessThanOrEqualTo(180));
        expect(tribe.leaders, equals(1));
        expect(tribe.religious, greaterThanOrEqualTo(0));
        expect(tribe.religious, lessThanOrEqualTo(3));
        expect(tribe.special, greaterThanOrEqualTo(0));
        expect(tribe.special, lessThanOrEqualTo(6));

      });

      test('Deserts - Roll 1: Ogro', () {
        final tribe = service.generateTribeWithRoll(HexTerrain.desert, 1);

        expect(tribe.type, equals('Ogro'));
        expect(tribe.members, greaterThanOrEqualTo(2));
        expect(tribe.members, lessThanOrEqualTo(20));
        expect(tribe.soldiers, greaterThanOrEqualTo(1));
        expect(tribe.soldiers, lessThanOrEqualTo(12));
        expect(tribe.leaders, equals(1));
        expect(tribe.religious, equals(0));
        expect(tribe.special, equals(0));

      });

      test('Hills - Roll 1: Goblin', () {
        final tribe = service.generateTribeWithRoll(HexTerrain.hill, 1);

        expect(tribe.type, equals('Goblin'));
        expect(tribe.members, greaterThanOrEqualTo(40));
        expect(tribe.members, lessThanOrEqualTo(400));
        // Tabela 4.24 (Guia Ermos p. 61): 1 soldado a cada 5 goblins.
        expect(tribe.soldiers, equals(tribe.members ~/ 5));
        expect(tribe.soldiers, greaterThanOrEqualTo(8));
        expect(tribe.soldiers, lessThanOrEqualTo(80));
        expect(tribe.leaders, equals(1));
        expect(tribe.religious, greaterThanOrEqualTo(0));
        expect(tribe.religious, lessThanOrEqualTo(4));
        expect(tribe.special, greaterThanOrEqualTo(0));
        expect(tribe.special, lessThanOrEqualTo(8));

      });

      test('Mountains - Roll 1: Ogro', () {
        final tribe = service.generateTribeWithRoll(HexTerrain.mountain, 1);

        expect(tribe.type, equals('Ogro'));
        expect(tribe.members, greaterThanOrEqualTo(2));
        expect(tribe.members, lessThanOrEqualTo(20));
        expect(tribe.soldiers, greaterThanOrEqualTo(1));
        expect(tribe.soldiers, lessThanOrEqualTo(12));
        expect(tribe.leaders, equals(1));
        expect(tribe.religious, equals(0));
        expect(tribe.special, equals(0));

      });
    });
  });
}
