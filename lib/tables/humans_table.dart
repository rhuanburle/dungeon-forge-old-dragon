// tables/humans_table.dart

import '../enums/table_enums.dart';
import 'base_table.dart';

/// Tabela A13.11 - Humanos e Semi-Humanos
///
/// Fonte: OD2 Guia de Campanha: Ermos, Apêndice C, p. 96. Dado 2d6
/// (resultados 2 a 12). Nas colunas por nível, 2 e 12 mandam rolar de novo
/// (2d6) na coluna Especial.
///
/// A tabela não traz número ao lado dos grupos; o tamanho de cada grupo é
/// descrito no Livro de Monstros & Inimigos (LB3).
class HumansTable extends LeveledEncounterTable {
  @override
  String get tableName => 'Tabela A13.11 - Humanos e Semi-Humanos';

  @override
  String get description => 'Tabela de humanos e semi-humanos por nível';

  @override
  String get source => 'Guia de Campanha: Ermos, p. 96';

  @override
  int get columnCount => 4;

  @override
  DifficultyLevel get difficultyLevel => DifficultyLevel.custom2d6;

  @override
  TerrainType get terrainType => TerrainType.any; // Não aplicável

  @override
  int get minRoll => 2;

  @override
  int get maxRoll => 12;

  @override
  String get diceNotation => '2d6';

  static const _special = EncounterEntry.roll(
    TableReference.humansSpecialColumn,
  );

  @override
  List<List<EncounterEntry>> get columns => _columns;

  static const List<List<EncounterEntry>> _columns = [
    // 1º e 2º nível (2 a 12)
    [
      _special,
      EncounterEntry(MonsterType.cultists),
      EncounterEntry(MonsterType.noviceAdventurers),
      EncounterEntry(MonsterType.mercenaries),
      EncounterEntry(MonsterType.patrols),
      EncounterEntry(MonsterType.commonMen),
      EncounterEntry(MonsterType.merchants),
      EncounterEntry(MonsterType.bandits),
      EncounterEntry(MonsterType.nobles),
      EncounterEntry(MonsterType.nomads),
      _special,
    ],
    // 3º a 5º nível
    [
      _special,
      EncounterEntry(MonsterType.cultists),
      EncounterEntry(MonsterType.experiencedAdventurers),
      EncounterEntry(MonsterType.mercenaries),
      EncounterEntry(MonsterType.patrols),
      EncounterEntry(MonsterType.commonMen),
      EncounterEntry(MonsterType.merchants),
      EncounterEntry(MonsterType.bandits),
      EncounterEntry(MonsterType.nobles),
      EncounterEntry(MonsterType.nomads),
      _special,
    ],
    // 6º nível ou maior
    [
      _special,
      EncounterEntry(MonsterType.cultists),
      EncounterEntry(MonsterType.experiencedAdventurers),
      EncounterEntry(MonsterType.mercenaries),
      EncounterEntry(MonsterType.patrols),
      EncounterEntry(MonsterType.commonMen),
      EncounterEntry(MonsterType.merchants),
      EncounterEntry(MonsterType.bandits),
      EncounterEntry(MonsterType.nobles),
      EncounterEntry(MonsterType.nomads),
      _special,
    ],
    // Especial
    [
      EncounterEntry(MonsterType.caveMen),
      EncounterEntry(MonsterType.halflings),
      EncounterEntry(MonsterType.elves),
      EncounterEntry(MonsterType.elves),
      EncounterEntry(MonsterType.fanatics),
      EncounterEntry(MonsterType.fanatics),
      EncounterEntry(MonsterType.berserkers),
      EncounterEntry(MonsterType.berserkers),
      EncounterEntry(MonsterType.dwarves),
      EncounterEntry(MonsterType.dwarves),
      EncounterEntry(MonsterType.gnomes),
    ],
  ];

  /// Obtém o resultado da coluna Especial (2d6).
  EncounterEntry getSpecial(int roll) => getColumnValue(4, roll);
}
