// tables/plains_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.2 - Encontros em Planícies
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 88.
class PlainsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.2 - Encontros em Planícies';

  @override
  String get description =>
      'Tabela de encontros para planícies e campos abertos';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 88';

  @override
  TerrainType get terrainType => TerrainType.plains;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.gnoll, '1d6'), // 2
      EncounterEntry(MonsterType.goblin, '1d6'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.lizardMan, '2d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.orc, '2d4'), // 8
      EncounterEntry(MonsterType.hellhound, '2d4'), // 9
      EncounterEntry(MonsterType.ogre, '1d6'), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngBlueDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.hellhound, '2d4'), // 2
      EncounterEntry(MonsterType.insectSwarm), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.oniMage, '1d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.troll, '1d3'), // 8
      EncounterEntry(MonsterType.basilisk), // 9
      EncounterEntry(MonsterType.gorgon, '1d2'), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.blueDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.troll, '1d6'), // 2
      EncounterEntry(MonsterType.gorgon, '1d2'), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.treant, '1d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.chimera), // 8
      EncounterEntry(MonsterType.bulette), // 9
      EncounterEntry(MonsterType.sphinx), // 10
      EncounterEntry(MonsterType.cyclops), // 11
      EncounterEntry(MonsterType.oldBlueDragon), // 12
    ],
  ];
}
