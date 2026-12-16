// tables/deserts_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.7 - Encontros em Desertos
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 93.
class DesertsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.7 - Encontros em Desertos';

  @override
  String get description => 'Tabela de encontros para desertos e áreas áridas';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 93';

  @override
  TerrainType get terrainType => TerrainType.deserts;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.drakold, '4d4'), // 2
      EncounterEntry(MonsterType.sibilant, '2d4'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.camouflagedSpiderGiant), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.medusa), // 8
      EncounterEntry(MonsterType.ogre), // 9
      EncounterEntry(MonsterType.mummy), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngBlueDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.sibilant, '4d4'), // 2
      EncounterEntry(MonsterType.mummy, '1d4'), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.lizardGiant), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.basilisk), // 8
      EncounterEntry(MonsterType.ogre, '1d6'), // 9
      EncounterEntry(MonsterType.scarletWorm), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.blueDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.scorpionGiant, '2d4'), // 2
      EncounterEntry(MonsterType.orc, '10d4'), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.scarletWorm, '1d3'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.mummy, '2d4'), // 8
      EncounterEntry(MonsterType.bulette), // 9
      EncounterEntry(MonsterType.sphinx), // 10
      EncounterEntry(MonsterType.stoneGolem), // 11
      EncounterEntry(MonsterType.oldBlueDragon), // 12
    ],
  ];
}
