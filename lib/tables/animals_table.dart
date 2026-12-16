// tables/animals_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.12 - Animais
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 97.
/// Rola-se 1d6 na coluna do terreno. O livro não traz número ao lado dos
/// animais; pela regra de "Número de Encontro" (p. 86) eles são solitários.
class AnimalsTable extends MonsterTable<EncounterEntry> {
  @override
  String get tableName => 'Tabela A13.12 - Animais';

  @override
  String get description => 'Tabela de animais por terreno';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 97';

  @override
  int get columnCount => 8;

  @override
  DifficultyLevel get difficultyLevel => DifficultyLevel.easy; // 1d6

  @override
  TerrainType get terrainType => TerrainType.subterranean; // Não aplicável

  /// Ordem das colunas no livro.
  static const List<TerrainType> terrains = [
    TerrainType.subterranean,
    TerrainType.plains,
    TerrainType.hills,
    TerrainType.mountains,
    TerrainType.swamps,
    TerrainType.glaciers,
    TerrainType.deserts,
    TerrainType.forests,
  ];

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Subterrâneo
    [
      EncounterEntry(MonsterType.bat),
      EncounterEntry(MonsterType.hunterSpiderGiant),
      EncounterEntry(MonsterType.rat),
      EncounterEntry(MonsterType.centipedeGiant),
      EncounterEntry(MonsterType.fireBeetleGiant),
      EncounterEntry(MonsterType.vampireBat),
    ],
    // Planície
    [
      EncounterEntry(MonsterType.buffalo),
      EncounterEntry(MonsterType.elephant),
      EncounterEntry(MonsterType.hyena),
      EncounterEntry(MonsterType.lion),
      EncounterEntry(MonsterType.rhinoceros),
      EncounterEntry(MonsterType.boar),
    ],
    // Colina
    [
      EncounterEntry(MonsterType.boar),
      EncounterEntry(MonsterType.fox),
      EncounterEntry(MonsterType.puma),
      EncounterEntry(MonsterType.bear),
      EncounterEntry(MonsterType.wolf),
      EncounterEntry(MonsterType.antGiant),
    ],
    // Montanha
    [
      EncounterEntry(MonsterType.eagle),
      EncounterEntry(MonsterType.cobraVenomous),
      EncounterEntry(MonsterType.puma),
      EncounterEntry(MonsterType.sabertooth),
      EncounterEntry(MonsterType.bearBlack),
      EncounterEntry(MonsterType.antGiant),
    ],
    // Pântano
    [
      EncounterEntry(MonsterType.buffalo),
      EncounterEntry(MonsterType.cobraConstrictor),
      EncounterEntry(MonsterType.crocodile),
      EncounterEntry(MonsterType.antGiant),
      EncounterEntry(MonsterType.flyGiant),
      EncounterEntry(MonsterType.blackSpiderGiant),
    ],
    // Geleira
    [
      EncounterEntry(MonsterType.carcaju),
      EncounterEntry(MonsterType.mammoth),
      EncounterEntry(MonsterType.bearPolar),
      EncounterEntry(MonsterType.carcaju),
      EncounterEntry(MonsterType.mammoth),
      EncounterEntry(MonsterType.bearPolar),
    ],
    // Desertos
    [
      EncounterEntry(MonsterType.camel),
      EncounterEntry(MonsterType.cobraSpitter),
      EncounterEntry(MonsterType.puma),
      EncounterEntry(MonsterType.cobraVenomous),
      EncounterEntry(MonsterType.camouflagedSpiderGiant),
      EncounterEntry(MonsterType.scorpionGiant),
    ],
    // Florestas
    [
      EncounterEntry(MonsterType.eagle),
      EncounterEntry(MonsterType.carcaju),
      EncounterEntry(MonsterType.wolf),
      EncounterEntry(MonsterType.boar),
      EncounterEntry(MonsterType.bear),
      EncounterEntry(MonsterType.blackSpiderGiant),
    ],
  ];

  /// Indica se a tabela tem coluna para o terreno.
  static bool hasTerrain(TerrainType terrain) => terrains.contains(terrain);

  /// Obtém o animal da coluna do [terrain] para o [roll] (1-6).
  EncounterEntry getByTerrain(TerrainType terrain, int roll) {
    final index = terrains.indexOf(terrain);
    if (index < 0) {
      throw ArgumentError(
        'A Tabela A13.12 não tem coluna para ${terrain.description}',
      );
    }
    return getColumnValue(index + 1, roll);
  }

  EncounterEntry getSubterranean(int roll) =>
      getByTerrain(TerrainType.subterranean, roll);
  EncounterEntry getPlains(int roll) => getByTerrain(TerrainType.plains, roll);
  EncounterEntry getHills(int roll) => getByTerrain(TerrainType.hills, roll);
  EncounterEntry getMountains(int roll) =>
      getByTerrain(TerrainType.mountains, roll);
  EncounterEntry getSwamps(int roll) => getByTerrain(TerrainType.swamps, roll);
  EncounterEntry getGlaciers(int roll) =>
      getByTerrain(TerrainType.glaciers, roll);
  EncounterEntry getDeserts(int roll) =>
      getByTerrain(TerrainType.deserts, roll);
  EncounterEntry getForests(int roll) =>
      getByTerrain(TerrainType.forests, roll);
}
