// tables/any_habitat_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.9 - Encontros em Qualquer Habitat
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 95.
///
/// Também usada nas células "Jogue na Tabela Qualquer I/II/III" (coluna I =
/// 1º-2º, II = 3º-5º, III = 6º+) e para Oceanos sem terreno vizinho.
class AnyHabitatTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.9 - Encontros em Qualquer Habitat';

  @override
  String get description => 'Tabela de encontros para qualquer habitat';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 95';

  @override
  TerrainType get terrainType => TerrainType.any;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry(MonsterType.drakold, '4d4'), // 1
      EncounterEntry(MonsterType.goblin, '1d6'), // 2
      EncounterEntry(MonsterType.orc, '2d4'), // 3
      EncounterEntry(MonsterType.hobgoblin, '1d6'), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.zombie, '2d4'), // 6
      EncounterEntry(MonsterType.ghoul, '1d6'), // 7
      EncounterEntry(MonsterType.inhumano, '1d6'), // 8
      EncounterEntry(MonsterType.shadow, '1d8'), // 9
      EncounterEntry(MonsterType.homunculus, '1d3'), // 10
      EncounterEntry(MonsterType.woodGolem, '1d4'), // 11
      EncounterEntry(MonsterType.youngShadowDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry(MonsterType.wereRat, '1d8'), // 1
      EncounterEntry(MonsterType.ogre, '1d6'), // 2
      EncounterEntry(MonsterType.gargoyle, '1d6'), // 3
      EncounterEntry(MonsterType.wereBoar, '1d4'), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.medusa, '1d3'), // 6
      EncounterEntry(MonsterType.wereCat, '1d4'), // 7
      EncounterEntry(MonsterType.apparition, '1d4'), // 8
      EncounterEntry(MonsterType.specter, '1d4'), // 9
      EncounterEntry(MonsterType.troll, '1d8'), // 10
      EncounterEntry(MonsterType.banshee), // 11
      EncounterEntry(MonsterType.shadowDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry(MonsterType.witch), // 1
      EncounterEntry(MonsterType.deathKnight), // 2
      EncounterEntry(MonsterType.boneGolem), // 3
      EncounterEntry(MonsterType.fleshGolem), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.ghost), // 6
      EncounterEntry(MonsterType.stoneGolem), // 7
      EncounterEntry(MonsterType.stormGiant), // 8
      EncounterEntry(MonsterType.ironGolem), // 9
      EncounterEntry(MonsterType.lich), // 10
      EncounterEntry(MonsterType.annihilationSphere), // 11
      EncounterEntry(MonsterType.oldShadowDragon), // 12
    ],
  ];
}
