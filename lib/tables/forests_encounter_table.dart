// tables/forests_encounter_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.8 - Encontros em Florestas
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 94.
///
/// O livro imprime "TABELA A13.6" nesta página (repetindo o número de
/// Geleiras). Pela sequência (A13.7 Deserto, A13.9 Qualquer), é a A13.8.
class ForestsEncounterTable extends TerrainEncounterTable {
  @override
  String get tableName => 'Tabela A13.8 - Encontros em Florestas';

  @override
  String get description => 'Tabela de encontros para florestas';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 94';

  @override
  TerrainType get terrainType => TerrainType.forests;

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
      EncounterEntry(MonsterType.violetFungus, '1d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableI), // 7
      EncounterEntry(MonsterType.thoul, '1d6'), // 8
      EncounterEntry(MonsterType.worg, '1d3'), // 9
      EncounterEntry(MonsterType.blackSpiderGiant), // 10
      EncounterEntry.roll(TableReference.anyTableII), // 11
      EncounterEntry(MonsterType.youngGreenDragon), // 12
    ],
    // Heroicos (3º a 5º nível)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.hunterSpiderGiant), // 2
      EncounterEntry(MonsterType.antGiant), // 3
      EncounterEntry.roll(TableReference.anyTableII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.owlbear, '1d4'), // 6
      EncounterEntry.roll(TableReference.extraplanarTableII), // 7
      EncounterEntry(MonsterType.basilisk), // 8
      EncounterEntry(MonsterType.deadlyVine), // 9
      EncounterEntry(MonsterType.wyvern, '1d2'), // 10
      EncounterEntry.roll(TableReference.anyTableIII), // 11
      EncounterEntry(MonsterType.greenDragon), // 12
    ],
    // Avançado (6º nível ou maior)
    [
      EncounterEntry.roll(TableReference.animalsTable), // 1
      EncounterEntry(MonsterType.blackSpiderGiant, '3d6'), // 2
      EncounterEntry(MonsterType.harpy, '2d4'), // 3
      EncounterEntry.roll(TableReference.anyTableIII), // 4
      EncounterEntry.roll(TableReference.humansTable), // 5
      EncounterEntry(MonsterType.witch), // 6
      EncounterEntry.roll(TableReference.extraplanarTableIII), // 7
      EncounterEntry(MonsterType.cursedTree, '1d3'), // 8
      EncounterEntry(MonsterType.owlbear, '2d4'), // 9
      EncounterEntry(MonsterType.treant, '1d4'), // 10
      EncounterEntry(MonsterType.werebear, '1d3'), // 11
      EncounterEntry(MonsterType.oldGreenDragon), // 12
    ],
  ];
}
