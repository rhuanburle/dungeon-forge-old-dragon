// tables/glaciers_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.6 - Encontros em Geleiras
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 92.
class GlaciersEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.6 - Encontros em Geleiras';

  @override
  String get description => 'Tabela de encontros para geleiras e áreas geladas';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 92';

  @override
  TerrainType get terrainType => TerrainType.glaciers;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.goblin, '1d6'), // 2
      EncounterEntry(MonsterType.orc, '2d4'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.hobgoblin, '1d6'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.goblin, '2d6'), // 8
      EncounterEntry(MonsterType.hobgoblin, '2d6'), // 9
      EncounterEntry(MonsterType.ogre), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngWhiteDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.ogre, '1d6'), // 2
      EncounterEntry(MonsterType.orc, '6d6'), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.troll, '1d8'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry.roll(TableReference.anyTableII), // 8
      EncounterEntry(MonsterType.werebear), // 9
      EncounterEntry(MonsterType.iceGolem), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.whiteDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.troll, '2d6'), // 2
      EncounterEntry(MonsterType.deathKnight), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.werebear, '1d3'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry.roll(TableReference.anyTableIII), // 8
      EncounterEntry(MonsterType.iceGolem, '1d3'), // 9
      EncounterEntry(MonsterType.iceGiant), // 10
      EncounterEntry(MonsterType.remorhaz), // 11
      EncounterEntry(MonsterType.oldWhiteDragon), // 12
    ],
  ];
}
