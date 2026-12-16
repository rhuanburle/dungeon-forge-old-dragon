// tables/swamps_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.5 - Encontros em Pântanos
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 91.
class SwampsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.5 - Encontros em Pântanos';

  @override
  String get description => 'Tabela de encontros para pântanos e áreas úmidas';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 91';

  @override
  TerrainType get terrainType => TerrainType.swamps;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.pygmyFungus, '2d6'), // 2
      EncounterEntry(MonsterType.stirge, '1d10'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.lizardMan, '2d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.violetFungus, '1d4'), // 8
      EncounterEntry(MonsterType.sibilant, '2d4'), // 9
      EncounterEntry.hydra('5'), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngBlackDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.sibilant, '4d4'), // 2
      EncounterEntry(MonsterType.medusa), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.lizardGiant), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.troll, '1d8'), // 8
      EncounterEntry(MonsterType.giantViper), // 9
      EncounterEntry.hydra('5+1d3'), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.blackDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.giantViper, '1d2'), // 2
      EncounterEntry(MonsterType.troll, '4d4'), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.fleshGolem), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.witch), // 8
      EncounterEntry(MonsterType.blackNaga), // 9
      EncounterEntry.hydra('8+1d4'), // 10
      EncounterEntry(MonsterType.willOWisp), // 11
      EncounterEntry(MonsterType.oldBlackDragon), // 12
    ],
  ];
}
