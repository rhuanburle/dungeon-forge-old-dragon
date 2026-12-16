// tables/mountains_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.4 - Encontros em Montanhas
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 90.
class MountainsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.4 - Encontros em Montanhas';

  @override
  String get description =>
      'Tabela de encontros para montanhas e picos elevados';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 90';

  @override
  TerrainType get terrainType => TerrainType.mountains;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.kobold, '4d4'), // 2
      EncounterEntry(MonsterType.goblin, '1d6'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.troglodyte, '1d8'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.thoul, '1d6'), // 8
      EncounterEntry(MonsterType.bugbear, '2d4'), // 9
      EncounterEntry(MonsterType.giantEagle), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngRedDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.ogre, '1d6'), // 2
      EncounterEntry(MonsterType.refractoryBeast, '1d4'), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.griffon, '1d3'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.troll, '1d6'), // 8
      EncounterEntry(MonsterType.manticore, '1d2'), // 9
      EncounterEntry(MonsterType.wyvern, '1d2'), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.redDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.harpy, '1d6'), // 2
      EncounterEntry(MonsterType.chimera), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.deathKnight), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.ettin), // 8
      EncounterEntry(MonsterType.boneDragon), // 9
      EncounterEntry(MonsterType.hillGiant, '1d4'), // 10
      EncounterEntry(MonsterType.fireGiant), // 11
      EncounterEntry(MonsterType.oldRedDragon), // 12
    ],
  ];
}
