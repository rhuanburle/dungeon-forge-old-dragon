// test/services/tables/encounter_tables_book_test.dart
//
// Confere célula a célula as tabelas A13 com o texto impresso no
// OD2 Guia de Campanha: Ermos, Apêndice C (pp. 86-97).

import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/tables/animals_table.dart';
import 'package:dungeon_forge/tables/base_table.dart';
import 'package:dungeon_forge/tables/extraplanar_table.dart';
import 'package:dungeon_forge/tables/humans_table.dart';
import 'package:dungeon_forge/tables/subterranean_encounter_table.dart';
import 'package:dungeon_forge/tables/plains_encounter_table.dart';
import 'package:dungeon_forge/tables/hills_encounter_table.dart';
import 'package:dungeon_forge/tables/mountains_encounter_table.dart';
import 'package:dungeon_forge/tables/swamps_encounter_table.dart';
import 'package:dungeon_forge/tables/glaciers_encounter_table.dart';
import 'package:dungeon_forge/tables/deserts_encounter_table.dart';
import 'package:dungeon_forge/tables/forests_encounter_table.dart';
import 'package:dungeon_forge/tables/any_habitat_table.dart';
import 'package:test/test.dart';

/// [rows] = 12 linhas x [1º-2º, 3º-5º, 6º+], texto como no livro.
void checkTerrainTable(
  String name,
  LeveledEncounterTable table,
  List<List<String>> rows,
) {
  group(name, () {
    test('tem 12 linhas e 3 colunas (1d12)', () {
      expect(table.columnCount, 3);
      expect(table.minRoll, 1);
      expect(table.maxRoll, 12);
      for (final column in table.columns) {
        expect(column.length, 12);
      }
    });

    for (var level = 0; level < 3; level++) {
      final partyLevel = PartyLevel.values[level];
      test('coluna ${partyLevel.levelRange} igual ao livro', () {
        for (var roll = 1; roll <= 12; roll++) {
          expect(
            table.getByPartyLevel(partyLevel, roll).label,
            rows[roll - 1][level],
            reason: 'linha $roll',
          );
        }
      });
    }
  });
}

void main() {
  // Tabela A13.1 - Guia Ermos p. 87 (PDF 89)
  checkTerrainTable(
    'A13.1 (Guia Ermos p. 87)',
    SubterraneanEncounterTable(),
    const [
      [
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
      ],
      ['Rato Gigante (3d6)', 'Troglodita (1d8)', 'Fungo Gritador (2d4)'],
      ['Kobold (4d4)', 'Thoul (1d6)', 'Gosma Ocre'],
      [
        'Jogue na Tabela Qualquer I',
        'Jogue na Tabela Qualquer II',
        'Monstro Ferrugem',
      ],
      [
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
      ],
      ['Fungo Pigmeu (2d6)', 'Derro (2d4)', 'Lesma Mangual'],
      [
        'Jogue na Tabela Extraplanar I',
        'Jogue na Tabela Extraplanar II',
        'Jogue na Tabela Extraplanar III',
      ],
      ['Fungo Violeta (1d4)', 'Limo Cinzento', 'Drider (1d3)'],
      ['Elfo Drow (2d4)', 'Verme da Carcaça', 'Devorador de Cérebro (1d4)'],
      ['Bugbear (2d4)', 'Cubo Gelatinoso', 'Roper'],
      ['Otyugh', 'Jogue na Tabela Qualquer III', 'Observador'],
      ['Dragão de Ossos Jovem', 'Dragão de Ossos', 'Dragão de Ossos Velho'],
    ],
  );

  // Tabela A13.2 - Guia Ermos p. 88 (PDF 90)
  checkTerrainTable('A13.2 (Guia Ermos p. 88)', PlainsEncounterTable(), const [
    [
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
    ],
    ['Gnoll (1d6)', 'Cão Infernal (2d4)', 'Troll (1d6)'],
    ['Goblin (1d6)', 'Enxame de Insetos', 'Górgon (1d2)'],
    [
      'Jogue na Tabela Qualquer I',
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
    ],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    ['Homem Lagarto (2d4)', 'Oni Mago (1d4)', 'Treant (1d4)'],
    [
      'Jogue na Tabela Extraplanar I',
      'Jogue na Tabela Extraplanar II',
      'Jogue na Tabela Extraplanar III',
    ],
    ['Orc (2d4)', 'Troll (1d3)', 'Quimera'],
    ['Cão Infernal (2d4)', 'Basilisco', 'Bulette'],
    ['Ogro (1d6)', 'Górgon (1d2)', 'Esfinge'],
    ['Jogue na Tabela Qualquer II', 'Jogue na Tabela Qualquer III', 'Ciclope'],
    ['Dragão Azul Jovem', 'Dragão Azul', 'Dragão Azul Velho'],
  ]);

  // Tabela A13.3 - Guia Ermos p. 89 (PDF 91)
  checkTerrainTable('A13.3 (Guia Ermos p. 89)', HillsEncounterTable(), const [
    [
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
    ],
    ['Kobold (4d4)', 'Licantropo, Homem-Lobo', 'Golem de Ossos'],
    ['Drakold (4d4)', 'Oni Mago (1d2)', 'Cavaleiro da Morte'],
    [
      'Jogue na Tabela Qualquer I',
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
    ],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    ['Hobgoblin (1d6)', 'Cocatriz', 'Górgon (1d2)'],
    [
      'Jogue na Tabela Extraplanar I',
      'Jogue na Tabela Extraplanar II',
      'Jogue na Tabela Extraplanar III',
    ],
    ['Bugbear (2d4)', 'Basilisco', 'Treant (1d4)'],
    ['Cão Infernal (2d4)', 'Grifo (1d3)', 'Bulette'],
    ['Ogro (1d2)', 'Troll (1d8)', 'Ettin'],
    [
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
      'Gigante da Colina (1d4)',
    ],
    ['Dragão Dourado Jovem', 'Dragão Dourado', 'Dragão Dourado Velho'],
  ]);

  // Tabela A13.4 - Guia Ermos p. 90 (PDF 92)
  checkTerrainTable(
    'A13.4 (Guia Ermos p. 90)',
    MountainsEncounterTable(),
    const [
      [
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
      ],
      ['Kobold (4d4)', 'Ogro (1d6)', 'Harpia (1d6)'],
      // O livro imprime "Ferra Refratora"; o app usa o nome do LB3, p. 81.
      ['Goblin (1d6)', 'Fera Refratora (1d4)', 'Quimera'],
      [
        'Jogue na Tabela Qualquer I',
        'Jogue na Tabela Qualquer II',
        'Jogue na Tabela Qualquer III',
      ],
      [
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
      ],
      ['Troglodita (1d8)', 'Grifo (1d3)', 'Cavaleiro da Morte'],
      [
        'Jogue na Tabela Extraplanar I',
        'Jogue na Tabela Extraplanar II',
        'Jogue na Tabela Extraplanar III',
      ],
      ['Thoul (1d6)', 'Troll (1d6)', 'Ettin'],
      ['Bugbear (2d4)', 'Mantícora (1d2)', 'Dragão de Ossos'],
      ['Águia Gigante', 'Wyvern (1d2)', 'Gigante da Colina (1d4)'],
      [
        'Jogue na Tabela Qualquer II',
        'Jogue na Tabela Qualquer III',
        'Gigante do Fogo',
      ],
      ['Dragão Vermelho Jovem', 'Dragão Vermelho', 'Dragão Vermelho Velho'],
    ],
  );

  // Tabela A13.5 - Guia Ermos p. 91 (PDF 93)
  checkTerrainTable('A13.5 (Guia Ermos p. 91)', SwampsEncounterTable(), const [
    [
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
    ],
    ['Fungo Pigmeu (2d6)', 'Sibilante (4d4)', 'Víbora Gigante (1d2)'],
    ['Stirge (1d10)', 'Medusa', 'Troll (4d4)'],
    [
      'Jogue na Tabela Qualquer I',
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
    ],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    ['Homem Lagarto (2d4)', 'Lagarto Gigante', 'Golem de Carne'],
    [
      'Jogue na Tabela Extraplanar I',
      'Jogue na Tabela Extraplanar II',
      'Jogue na Tabela Extraplanar III',
    ],
    ['Fungo Violeta (1d4)', 'Troll (1d8)', 'Bruxa'],
    ['Sibilante (2d4)', 'Víbora Gigante', 'Naga Negra'],
    ['Hidra (5 cabeças)', 'Hidra (5+1d3 cabeças)', 'Hidra (8+1d4 cabeças)'],
    [
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
      'Fogo Fátuo',
    ],
    ['Dragão Negro Jovem', 'Dragão Negro', 'Dragão Negro Velho'],
  ]);

  // Tabela A13.6 - Guia Ermos p. 92 (PDF 94)
  checkTerrainTable(
    'A13.6 (Guia Ermos p. 92)',
    GlaciersEncounterTable(),
    const [
      [
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
        'Jogue na Tabela de Animais',
      ],
      ['Goblin (1d6)', 'Ogro (1d6)', 'Troll (2d6)'],
      ['Orc (2d4)', 'Orc (6d6)', 'Cavaleiro da Morte'],
      [
        'Jogue na Tabela Qualquer I',
        'Jogue na Tabela Qualquer II',
        'Jogue na Tabela Qualquer III',
      ],
      [
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
        'Jogue na Tabela de Humanos e Semi-Humanos',
      ],
      ['Hobgoblin (1d6)', 'Troll (1d8)', 'Licantropo, Homem-Urso (1d3)'],
      [
        'Jogue na Tabela Extraplanar I',
        'Jogue na Tabela Extraplanar II',
        'Jogue na Tabela Extraplanar III',
      ],
      [
        'Goblin (2d6)',
        'Jogue na Tabela Qualquer II',
        'Jogue na Tabela Qualquer III',
      ],
      ['Hobgoblin (2d6)', 'Licantropo, Homem-Urso', 'Golem de Gelo (1d3)'],
      // O livro imprime "Gigante de Gelo"; o app usa o nome do LB3, p. 94.
      ['Ogro', 'Golem de Gelo', 'Gigante do Gelo'],
      [
        'Jogue na Tabela Qualquer II',
        'Jogue na Tabela Qualquer III',
        'Remorhaz',
      ],
      ['Dragão Branco Jovem', 'Dragão Branco', 'Dragão Branco Velho'],
    ],
  );

  // Tabela A13.7 - Guia Ermos p. 93 (PDF 95)
  checkTerrainTable('A13.7 (Guia Ermos p. 93)', DesertsEncounterTable(), const [
    [
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
    ],
    ['Drakold (4d4)', 'Sibilante (4d4)', 'Escorpião Gigante (2d4)'],
    ['Sibilante (2d4)', 'Múmia (1d4)', 'Orc (10d4)'],
    [
      'Jogue na Tabela Qualquer I',
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
    ],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    ['Aranha Camufladora Gigante', 'Lagarto Gigante', 'Verme Escarlate (1d3)'],
    [
      'Jogue na Tabela Extraplanar I',
      'Jogue na Tabela Extraplanar II',
      'Jogue na Tabela Extraplanar III',
    ],
    ['Medusa', 'Basilisco', 'Múmia (2d4)'],
    ['Ogro', 'Ogro (1d6)', 'Bulette'],
    ['Múmia', 'Verme Escarlate', 'Esfinge'],
    [
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
      'Golem de Pedra',
    ],
    ['Dragão Azul Jovem', 'Dragão Azul', 'Dragão Azul Velho'],
  ]);

  // Tabela A13.8 - Guia Ermos p. 94 (PDF 96)
  checkTerrainTable('A13.8 (Guia Ermos p. 94)', ForestsEncounterTable(), const [
    [
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
      'Jogue na Tabela de Animais',
    ],
    [
      'Fungo Pigmeu (2d6)',
      'Aranha Caçadora Gigante',
      'Aranha Negra Gigante (3d6)',
    ],
    ['Stirge (1d10)', 'Formiga Gigante', 'Harpia (2d4)'],
    [
      'Jogue na Tabela Qualquer I',
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
    ],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    // "Urso-Coruja" com hífen, como no LB3 (p. 169 e Tabela A13.8).
    ['Fungo Violeta (1d4)', 'Urso-Coruja (1d4)', 'Bruxa'],
    [
      'Jogue na Tabela Extraplanar I',
      'Jogue na Tabela Extraplanar II',
      'Jogue na Tabela Extraplanar III',
    ],
    ['Thoul (1d6)', 'Basilisco', 'Árvore Maldita (1d3)'],
    ['Worg (1d3)', 'Vinha Mortal', 'Urso-Coruja (2d4)'],
    ['Aranha Negra Gigante', 'Wyvern (1d2)', 'Treant (1d4)'],
    [
      'Jogue na Tabela Qualquer II',
      'Jogue na Tabela Qualquer III',
      'Licantropo, Homem-Urso (1d3)',
    ],
    ['Dragão Verde Jovem', 'Dragão Verde', 'Dragão Verde Velho'],
  ]);

  // Tabela A13.9 - Guia Ermos p. 95 (PDF 97)
  checkTerrainTable('A13.9 (Guia Ermos p. 95)', AnyHabitatTable(), const [
    ['Drakold (4d4)', 'Licantropo, Homem-Rato (1d8)', 'Bruxa'],
    ['Goblin (1d6)', 'Ogro (1d6)', 'Cavaleiro da Morte'],
    ['Orc (2d4)', 'Gárgula (1d6)', 'Golem de Ossos'],
    ['Hobgoblin (1d6)', 'Licantropo, Homem-Javali (1d4)', 'Golem de Carne'],
    [
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
      'Jogue na Tabela de Humanos e Semi-Humanos',
    ],
    ['Zumbi (2d4)', 'Medusa (1d3)', 'Fantasma'],
    ['Ghoul (1d6)', 'Licantropo, Homem-Gato (1d4)', 'Golem de Pedra'],
    ['Inumano (1d6)', 'Aparição (1d4)', 'Gigante da Tempestade'],
    ['Sombra (1d8)', 'Espectro (1d4)', 'Golem de Ferro'],
    ['Homúnculo (1d3)', 'Troll (1d8)', 'Lich'],
    ['Golem de Madeira (1d4)', 'Banshee', 'Esfera da Aniquilação'],
    [
      'Dragão das Sombras Jovem',
      'Dragão das Sombras',
      'Dragão das Sombras Velho',
    ],
  ]);

  // Tabela A13.10 - Guia Ermos p. 96 (PDF 98)
  group('A13.10 Extraplanar (Guia Ermos p. 96)', () {
    final table = ExtraplanarTable();
    const rows = [
      ['Diabrete', 'Homem Esguio', 'Caçador Invisível'],
      ['Traag', 'Pólipo Voador', 'Efreeti'],
      [
        'Elemental da Água Menor',
        'Elemental da Água',
        'Elemental da Água Maior',
      ],
      [
        'Elemental da Terra Menor',
        'Elemental da Terra',
        'Elemental da Terra Maior',
      ],
      ['Elemental do Ar Menor', 'Elemental do Ar', 'Elemental do Ar Maior'],
      [
        'Elemental do Fogo Menor',
        'Elemental do Fogo',
        'Elemental do Fogo Maior',
      ],
      ['Doppelganger', 'Gênio', 'Shoggoth'],
      ['Homem Esguio', 'Caçador Invisível', 'Cérbero'],
    ];

    test('usa 1d8', () {
      expect(table.minRoll, 1);
      expect(table.maxRoll, 8);
      expect(table.diceNotation, '1d8');
    });

    test('células iguais ao livro e todas solitárias', () {
      for (var roll = 1; roll <= 8; roll++) {
        for (var col = 1; col <= 3; col++) {
          final entry = table.getColumnValue(col, roll);
          expect(entry.label, rows[roll - 1][col - 1], reason: 'linha $roll');
          expect(entry.isSolitary, isTrue);
        }
      }
    });
  });

  // Tabela A13.11 - Guia Ermos p. 96 (PDF 98)
  group('A13.11 Humanos e Semi-Humanos (Guia Ermos p. 96)', () {
    final table = HumansTable();
    const special = 'Jogue na Coluna Especial';
    const rows = [
      [special, special, special, 'Homens das Cavernas'], // 2
      ['Cultistas', 'Cultistas', 'Cultistas', 'Halflings'], // 3
      [
        'Aventureiros Iniciantes',
        'Aventureiros Experientes',
        'Aventureiros Experientes',
        'Elfos',
      ], // 4
      ['Mercenários', 'Mercenários', 'Mercenários', 'Elfos'], // 5
      ['Patrulhas', 'Patrulhas', 'Patrulhas', 'Fanáticos'], // 6
      ['Homens Comuns', 'Homens Comuns', 'Homens Comuns', 'Fanáticos'], // 7
      ['Mercadores', 'Mercadores', 'Mercadores', 'Berserkers'], // 8
      ['Bandidos', 'Bandidos', 'Bandidos', 'Berserkers'], // 9
      ['Nobres', 'Nobres', 'Nobres', 'Anões'], // 10
      ['Nômades', 'Nômades', 'Nômades', 'Anões'], // 11
      [special, special, special, 'Gnomos'], // 12
    ];

    test('usa 2d6 (2 a 12) e cada coluna tem 11 linhas', () {
      expect(table.minRoll, 2);
      expect(table.maxRoll, 12);
      expect(table.diceNotation, '2d6');
      for (final column in table.columns) {
        expect(column.length, 11);
      }
    });

    test('resultados 7 a 12 não lançam erro (antes quebrava)', () {
      for (var roll = 2; roll <= 12; roll++) {
        for (final level in PartyLevel.values) {
          expect(() => table.getByPartyLevel(level, roll), returnsNormally);
        }
      }
    });

    test('rejeita 1 e 13', () {
      expect(() => table.getSpecial(1), throwsArgumentError);
      expect(() => table.getSpecial(13), throwsArgumentError);
    });

    test('células iguais ao livro', () {
      for (var roll = 2; roll <= 12; roll++) {
        for (var col = 1; col <= 4; col++) {
          expect(
            table.getColumnValue(col, roll).label,
            rows[roll - 2][col - 1],
            reason: 'linha $roll, coluna $col',
          );
        }
      }
    });
  });

  // Tabela A13.12 - Guia Ermos p. 97 (PDF 99)
  group('A13.12 Animais (Guia Ermos p. 97)', () {
    final table = AnimalsTable();
    const byTerrain = {
      TerrainType.subterranean: [
        'Morcego',
        'Aranha Caçadora Gigante',
        'Rato',
        'Centopeia Gigante',
        'Besouro de Fogo Gigante',
        'Morcego Vampiro',
      ],
      TerrainType.plains: [
        'Búfalo',
        'Elefante',
        'Hiena',
        'Leão',
        'Rinoceronte',
        'Javali',
      ],
      TerrainType.hills: [
        'Javali',
        'Raposa',
        'Puma',
        'Urso Pardo',
        'Lobo',
        'Formiga Gigante',
      ],
      TerrainType.mountains: [
        'Águia',
        'Cobra Venenosa',
        'Puma',
        'Dente-de-Sabre',
        'Urso Negro',
        'Formiga Gigante',
      ],
      TerrainType.swamps: [
        'Búfalo',
        'Cobra Constritora',
        'Crocodilo',
        'Formiga Gigante',
        'Mosca Gigante',
        'Aranha Negra Gigante',
      ],
      TerrainType.glaciers: [
        'Carcaju',
        'Mamute',
        'Urso Polar',
        'Carcaju',
        'Mamute',
        'Urso Polar',
      ],
      TerrainType.deserts: [
        'Camelo',
        'Cobra Cuspidora',
        'Puma',
        'Cobra Venenosa',
        'Aranha Camufladora Gigante',
        'Escorpião Gigante',
      ],
      TerrainType.forests: [
        'Águia',
        'Carcaju',
        'Lobo',
        'Javali',
        'Urso Pardo',
        'Aranha Negra Gigante',
      ],
    };

    test('nome da tabela é A13.12', () {
      expect(table.tableName, 'Tabela A13.12 - Animais');
    });

    test('usa 1d6 e tem 8 colunas', () {
      expect(table.minRoll, 1);
      expect(table.maxRoll, 6);
      expect(table.columnCount, 8);
    });

    for (final terrain in byTerrain.keys) {
      test('coluna ${terrain.description} igual ao livro', () {
        for (var roll = 1; roll <= 6; roll++) {
          expect(
            table.getByTerrain(terrain, roll).label,
            byTerrain[terrain]![roll - 1],
            reason: 'linha $roll',
          );
        }
      });
    }

    test('não tem coluna para Qualquer Habitat, Extraplanar ou Oceanos', () {
      expect(AnimalsTable.hasTerrain(TerrainType.any), isFalse);
      expect(AnimalsTable.hasTerrain(TerrainType.extraplanar), isFalse);
      expect(AnimalsTable.hasTerrain(TerrainType.oceans), isFalse);
      expect(
        () => table.getByTerrain(TerrainType.oceans, 1),
        throwsArgumentError,
      );
    });
  });
}
