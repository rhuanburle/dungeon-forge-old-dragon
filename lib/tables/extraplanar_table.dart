// tables/extraplanar_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.10 - Encontros Extraplanares
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 96. Dado fixo 1d8.
/// Sem números na tabela: todos os resultados são solitários (p. 86).
class ExtraplanarTable extends LeveledEncounterTable {
  @override
  String get tableName => 'Tabela A13.10 - Encontros Extraplanares';

  @override
  String get description => 'Tabela de encontros extraplanares';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 96';

  @override
  DifficultyLevel get difficultyLevel => DifficultyLevel.custom8; // 1d8

  @override
  TerrainType get terrainType => TerrainType.extraplanar;

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // Extraplanar I
    [
      EncounterEntry(MonsterType.imp),
      EncounterEntry(MonsterType.traag),
      EncounterEntry(MonsterType.waterElementalLesser),
      EncounterEntry(MonsterType.earthElementalLesser),
      EncounterEntry(MonsterType.airElementalLesser),
      EncounterEntry(MonsterType.fireElementalLesser),
      EncounterEntry(MonsterType.doppelganger),
      EncounterEntry(MonsterType.slenderMan),
    ],
    // Extraplanar II
    [
      EncounterEntry(MonsterType.slenderMan),
      EncounterEntry(MonsterType.flyingPolyp),
      EncounterEntry(MonsterType.waterElemental),
      EncounterEntry(MonsterType.earthElemental),
      EncounterEntry(MonsterType.airElemental),
      EncounterEntry(MonsterType.fireElemental),
      EncounterEntry(MonsterType.genie),
      EncounterEntry(MonsterType.invisibleHunter),
    ],
    // Extraplanar III
    [
      EncounterEntry(MonsterType.invisibleHunter),
      EncounterEntry(MonsterType.efreeti),
      EncounterEntry(MonsterType.waterElementalGreater),
      EncounterEntry(MonsterType.earthElementalGreater),
      EncounterEntry(MonsterType.airElementalGreater),
      EncounterEntry(MonsterType.fireElementalGreater),
      EncounterEntry(MonsterType.shoggoth),
      EncounterEntry(MonsterType.cerberus),
    ],
  ];

  /// Obtém o resultado para Extraplanar I (Iniciantes)
  EncounterEntry getExtraplanarI(int roll) => getColumnValue(1, roll);

  /// Obtém o resultado para Extraplanar II (Heroicos)
  EncounterEntry getExtraplanarII(int roll) => getColumnValue(2, roll);

  /// Obtém o resultado para Extraplanar III (Avançado)
  EncounterEntry getExtraplanarIII(int roll) => getColumnValue(3, roll);
}
