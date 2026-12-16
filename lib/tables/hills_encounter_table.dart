// tables/hills_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.3 - Encontros em Colinas
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 89.
class HillsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.3 - Encontros em Colinas';

  @override
  String get description =>
      'Tabela de encontros para colinas e terrenos elevados';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 89';

  @override
  TerrainType get terrainType => TerrainType.hills;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Iniciantes (1º e 2º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.kobold, '4d4'), // 2
      EncounterEntry(MonsterType.drakold, '4d4'), // 3
      EncounterEntry.roll(TableReference.anyTableI), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.hobgoblin, '1d6'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.bugbear, '2d4'), // 8
      EncounterEntry(MonsterType.hellhound, '2d4'), // 9
      EncounterEntry(MonsterType.ogre, '1d2'), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngGoldenDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.werewolf), // 2
      EncounterEntry(MonsterType.oniMage, '1d2'), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.cockatrice), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.basilisk), // 8
      EncounterEntry(MonsterType.griffon, '1d3'), // 9
      EncounterEntry(MonsterType.troll, '1d8'), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.goldenDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.boneGolem), // 2
      EncounterEntry(MonsterType.deathKnight), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.gorgon, '1d2'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.treant, '1d4'), // 8
      EncounterEntry(MonsterType.bulette), // 9
      EncounterEntry(MonsterType.ettin), // 10
      EncounterEntry(MonsterType.hillGiant, '1d4'), // 11
      EncounterEntry(MonsterType.oldGoldenDragon), // 12
    ],
  ];
}
