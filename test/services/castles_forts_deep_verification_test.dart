import 'package:test/test.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/exploration.dart';

void main() {
  late ExplorationService service;

  setUp(() => service = ExplorationService());

  CastleFort castle({
    HexTerrain terrain = HexTerrain.plain,
    int type = 1,
    int column = 1,
    int age = 1,
    int condition = 1,
    int occupants = 2,
    int lord = 1,
    int garrison = 1,
    int special = 1,
    int other = 1,
  }) => service.generateCastleFortWithRolls(
    terrain: terrain,
    typeRoll: type,
    columnRoll: column,
    ageRoll: age,
    conditionRoll: condition,
    occupantsRoll: occupants,
    lordRoll: lord,
    garrisonRoll: garrison,
    specialRoll: special,
    otherOccupantsRoll: other,
  );

  group('Tabela 4.30 - Castelos e Fortes (Guia Ermos p. 67)', () {
    test('coluna Tipo: 1 Paliçada, 2-3 Torre, 4-5 Forte, 6 Castelo', () {
      const expected = [
        CastleFortType.palisade,
        CastleFortType.tower,
        CastleFortType.tower,
        CastleFortType.fort,
        CastleFortType.fort,
        CastleFortType.castle,
      ];
      for (var roll = 1; roll <= 6; roll++) {
        expect(castle(type: roll).type, expected[roll - 1]);
      }
    });

    test('Paliçada: segundo 1d6 na própria coluna dá tamanho e torres', () {
      const sizes = [
        'Pequena',
        'Pequena',
        'Pequena',
        'Média',
        'Grande',
        'Grande',
      ];
      const defenses = [
        'Sem torres',
        '1 torre',
        '2 torres',
        '3 torres',
        '4 torres',
        '4 torres, 1 fosso',
      ];
      for (var roll = 1; roll <= 6; roll++) {
        final result = castle(type: 1, column: roll);
        expect(result.size, sizes[roll - 1]);
        expect(result.defenses, defenses[roll - 1]);
      }
    });

    test('Torre: andares da coluna, com dados já rolados', () {
      for (var roll = 1; roll <= 4; roll++) {
        expect(castle(type: 2, column: roll).size, '${roll + 1} andares');
      }
      for (var i = 0; i < 50; i++) {
        final five = int.parse(
          castle(type: 2, column: 5).size.split(' ').first,
        );
        final six = int.parse(castle(type: 2, column: 6).size.split(' ').first);
        expect(five, inInclusiveRange(4, 9));
        expect(six, inInclusiveRange(4, 13));
      }
    });

    test('Forte: linha 6 inclui muralha e cidadela', () {
      expect(castle(type: 4, column: 1).defenses, '1 torre');
      expect(
        castle(type: 4, column: 4).defenses,
        '3 torres, 1 balestra, 1 fosso',
      );
      final six = castle(type: 4, column: 6).defenses;
      expect(
        six,
        matches(
          RegExp(
            r'^4 torres, [2-4] balestras, 1 fosso, 1 muralha, 1 cidadela$',
          ),
        ),
      );
    });

    test('Castelo Grande: linha 6 tem 12 torres, 2 muralhas e 2 barbicões', () {
      final six = castle(type: 6, column: 6).defenses;
      expect(six, startsWith('12 torres, '));
      expect(six, contains('2 muralhas'));
      expect(six, contains('2 barbicões'));
      expect(six, isNot(matches(RegExp(r'\dd\d'))));
    });

    test('rumores: 3 = 1d3, 4-5 = 1d3+1, 6 = 1d4+1, demais nenhum', () {
      int rumors(int type) {
        final m = RegExp(r'^(\d+) rumor').firstMatch(castle(type: type).rumors);
        return m == null ? 0 : int.parse(m.group(1)!);
      }

      for (var i = 0; i < 50; i++) {
        expect(rumors(1), 0);
        expect(rumors(2), 0);
        expect(rumors(3), inInclusiveRange(1, 3));
        expect(rumors(4), inInclusiveRange(2, 4));
        expect(rumors(5), inInclusiveRange(2, 4));
        expect(rumors(6), inInclusiveRange(2, 5));
      }
    });
  });

  group('Tabela 4.31 - Detalhando Castelos e Fortes (Guia Ermos p. 68)', () {
    test('uma rolagem por coluna', () {
      final result = castle(
        age: 6,
        condition: 6,
        occupants: 3,
        lord: 1,
        garrison: 1,
        special: 2,
      );
      expect(
        result.age,
        matches(RegExp(r'^Construíd[oa] em eras ancestrais$')),
      );
      expect(result.condition, 'Em ruínas');
      expect(result.occupants, 'Humanos');
      expect(result.lord, 'Humano nobre');
      expect(result.garrison, matches(RegExp(r'^\d+ soldados$')));
      expect(result.special, 'Está sob cerco');
    });

    test('castelos abandonados não têm Lorde nem Guarnição', () {
      for (var roll = 1; roll <= 6; roll++) {
        final result = castle(occupants: 1, lord: roll, garrison: roll);
        expect(result.occupants, 'Abandonado');
        expect(result.lord, startsWith('Nenhum'));
        expect(result.garrison, startsWith('Nenhuma'));
      }
    });

    test('lorde com nível já rolado', () {
      for (var i = 0; i < 30; i++) {
        final lord = castle(lord: 4).lord;
        final level = int.parse(
          RegExp(r'de nível (\d+)').firstMatch(lord)!.group(1)!,
        );
        expect(lord, startsWith('Guerreiro'));
        expect(level, inInclusiveRange(11, 20));
      }
    });
  });

  group('Tabela 4.32 - Outros Ocupantes (Guia Ermos p. 68)', () {
    test('Ocupantes 6 usa a coluna do terreno, um só ocupante', () {
      const columns = {
        HexTerrain.plain: [
          'Humanos',
          'Elfos',
          'Sibilantes',
          'Gnoll',
          'Hobgoblin',
          'Kawamung',
        ],
        HexTerrain.forest: [
          'Humanos',
          'Elfos',
          'Sibilantes',
          'Gnoll',
          'Hobgoblin',
          'Kawamung',
        ],
        HexTerrain.hill: [
          'Humanos',
          'Anões',
          'Ogro',
          'Orc',
          'Kawamung',
          'Trogloditas',
        ],
        HexTerrain.mountain: [
          'Humanos',
          'Anões',
          'Ogro',
          'Orc',
          'Kawamung',
          'Trogloditas',
        ],
        HexTerrain.swamp: [
          'Humanos',
          'Elfos',
          'Goblin',
          'Hobgoblin',
          'Sibilantes',
          'Homem Lagarto',
        ],
        HexTerrain.desert: [
          'Humanos',
          'Goblin',
          'Orc',
          'Drakold',
          'Kawamung',
          'Sibilantes',
        ],
        HexTerrain.glacier: [
          'Humanos',
          'Anões',
          'Orc',
          'Goblin',
          'Ogro',
          'Hobgoblin',
        ],
        HexTerrain.ocean: [
          'Humanos',
          'Orc',
          'Hobgoblin',
          'Goblin',
          'Homem Lagarto',
          'Sahuagin',
        ],
      };
      for (final entry in columns.entries) {
        for (var roll = 1; roll <= 6; roll++) {
          final result = castle(terrain: entry.key, occupants: 6, other: roll);
          expect(result.occupants, entry.value[roll - 1]);
          expect(result.details, contains('Tabela 4.32'));
        }
      }
    });

    test('gerador aleatório respeita as colunas do terreno', () {
      const allowed = {
        'Abandonado',
        'Humanos',
        'Anões',
        'Orc',
        'Goblin',
        'Ogro',
        'Hobgoblin',
      };
      for (var i = 0; i < 200; i++) {
        final result = service.generateCastleFort(terrain: HexTerrain.glacier);
        expect(allowed, contains(result.occupants));
      }
    });
  });
}
