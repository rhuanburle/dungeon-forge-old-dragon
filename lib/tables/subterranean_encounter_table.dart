// tables/subterranean_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.1 - Encontros no Subterrâneo
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 87.
class SubterraneanEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.1 - Encontros no Subterrâneo';

  @override
  String get description => 'Tabela de encontros para masmorras e cavernas';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 87';

  @override
  TerrainType get terrainType => TerrainType.subterranean;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.giantRat, '3d6'), // 2
      EncounterEntry(MonsterType.kobold, '4d4'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.pygmyFungus, '2d6'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.violetFungus, '1d4'), // 8
      EncounterEntry(MonsterType.drowElf, '2d4'), // 9
      EncounterEntry(MonsterType.bugbear, '2d4'), // 10
      EncounterEntry(MonsterType.otyugh), // 11
      EncounterEntry(MonsterType.youngBoneDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.troglodyte, '1d8'), // 2
      EncounterEntry(MonsterType.thoul, '1d6'), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.derro, '2d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.grayOoze), // 8
      EncounterEntry(MonsterType.carrionWorm), // 9
      EncounterEntry(MonsterType.gelatinousCube), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.boneDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.shriekerFungus, '2d4'), // 2
      EncounterEntry(MonsterType.ochreJelly), // 3
      EncounterEntry(MonsterType.rustMonster), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.maceTail), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.drider, '1d3'), // 8
      EncounterEntry(MonsterType.brainDevourer, '1d4'), // 9
      EncounterEntry(MonsterType.roper), // 10
      EncounterEntry(MonsterType.beholder), // 11
      EncounterEntry(MonsterType.oldBoneDragon), // 12
    ],
  ];
}
