// tables/table_manager.dart

import '../enums/table_enums.dart';
import 'base_table.dart';
import 'dungeon_table.dart';
import 'room_table.dart';
import 'subterranean_encounter_table.dart';
import 'plains_encounter_table.dart';
import 'hills_encounter_table.dart';
import 'mountains_encounter_table.dart';
import 'swamps_encounter_table.dart';
import 'glaciers_encounter_table.dart';
import 'deserts_encounter_table.dart';
import 'forests_encounter_table.dart';
import 'animals_table.dart';
import 'humans_table.dart';
import 'extraplanar_table.dart';
import 'any_habitat_table.dart';

/// Gerenciador centralizado de tabelas
///
/// Esta classe fornece acesso unificado a todas as tabelas do sistema,
/// facilitando a manutenção e adição de novas tabelas.
class TableManager {
  static final TableManager _instance = TableManager._internal();
  factory TableManager() => _instance;
  TableManager._internal();

  // Instâncias das tabelas
  final DungeonTable _dungeonTable = DungeonTable();
  final RoomTable _roomTable = RoomTable();
  final SubterraneanEncounterTable _subterraneanEncounterTable =
      SubterraneanEncounterTable();
  final PlainsEncounterTable _plainsEncounterTable = PlainsEncounterTable();
  final HillsEncounterTable _hillsEncounterTable = HillsEncounterTable();
  final MountainsEncounterTable _mountainsEncounterTable =
      MountainsEncounterTable();
  final SwampsEncounterTable _swampsEncounterTable = SwampsEncounterTable();
  final GlaciersEncounterTable _glaciersEncounterTable =
      GlaciersEncounterTable();
  final DesertsEncounterTable _desertsEncounterTable = DesertsEncounterTable();
  final ForestsEncounterTable _forestsEncounterTable = ForestsEncounterTable();
  final AnimalsTable _animalsTable = AnimalsTable();
  final HumansTable _humansTable = HumansTable();
  final ExtraplanarTable _extraplanarTable = ExtraplanarTable();
  final AnyHabitatTable _anyHabitatTable = AnyHabitatTable();

  /// Obtém a tabela de masmorras (Tabela 9.1)
  DungeonTable get dungeonTable => _dungeonTable;

  /// Obtém a tabela de salas (Tabela 9.2)
  RoomTable get roomTable => _roomTable;

  /// Obtém a tabela de encontros subterrâneos (Tabela A13.1)
  SubterraneanEncounterTable get subterraneanEncounterTable =>
      _subterraneanEncounterTable;

  /// Obtém a tabela de encontros em planícies (Tabela A13.2)
  PlainsEncounterTable get plainsEncounterTable => _plainsEncounterTable;

  /// Obtém a tabela de encontros em colinas (Tabela A13.3)
  HillsEncounterTable get hillsEncounterTable => _hillsEncounterTable;

  /// Obtém a tabela de encontros em montanhas (Tabela A13.4)
  MountainsEncounterTable get mountainsEncounterTable =>
      _mountainsEncounterTable;

  /// Obtém a tabela de encontros em pântanos (Tabela A13.5)
  SwampsEncounterTable get swampsEncounterTable => _swampsEncounterTable;

  /// Obtém a tabela de encontros em geleiras (Tabela A13.6)
  GlaciersEncounterTable get glaciersEncounterTable => _glaciersEncounterTable;

  /// Obtém a tabela de encontros em desertos (Tabela A13.7)
  DesertsEncounterTable get desertsEncounterTable => _desertsEncounterTable;

  /// Obtém a tabela de encontros em florestas (Tabela A13.8)
  ForestsEncounterTable get forestsEncounterTable => _forestsEncounterTable;

  /// Obtém a tabela de animais (Tabela A13.12)
  AnimalsTable get animalsTable => _animalsTable;

  /// Obtém a tabela de humanos e semi-humanos (Tabela A13.11)
  HumansTable get humansTable => _humansTable;

  /// Obtém a tabela de encontros extraplanares (Tabela A13.10)
  ExtraplanarTable get extraplanarTable => _extraplanarTable;

  /// Obtém a tabela de encontros em qualquer habitat (Tabela A13.9)
  AnyHabitatTable get anyHabitatTable => _anyHabitatTable;

  /// Tabela de encontros (A13.1 a A13.10) usada para um terreno.
  ///
  /// Oceanos não têm tabela própria: o Guia Ermos (p. 86) manda usar o
  /// terreno vizinho ou a A13.9, então aqui retorna a A13.9.
  LeveledEncounterTable encounterTableFor(TerrainType terrain) {
    switch (terrain) {
      case TerrainType.subterranean:
        return _subterraneanEncounterTable;
      case TerrainType.plains:
        return _plainsEncounterTable;
      case TerrainType.hills:
        return _hillsEncounterTable;
      case TerrainType.mountains:
        return _mountainsEncounterTable;
      case TerrainType.swamps:
        return _swampsEncounterTable;
      case TerrainType.glaciers:
        return _glaciersEncounterTable;
      case TerrainType.deserts:
        return _desertsEncounterTable;
      case TerrainType.forests:
        return _forestsEncounterTable;
      case TerrainType.any:
      case TerrainType.oceans:
        return _anyHabitatTable;
      case TerrainType.extraplanar:
        return _extraplanarTable;
    }
  }

  /// Lista todas as tabelas disponíveis
  List<BaseTable> get allTables => [
    _dungeonTable,
    _roomTable,
    _subterraneanEncounterTable,
    _plainsEncounterTable,
    _hillsEncounterTable,
    _mountainsEncounterTable,
    _swampsEncounterTable,
    _glaciersEncounterTable,
    _desertsEncounterTable,
    _forestsEncounterTable,
    _animalsTable,
    _humansTable,
    _extraplanarTable,
    _anyHabitatTable,
  ];

  /// Obtém uma tabela pelo nome
  BaseTable? getTableByName(String tableName) {
    for (final table in allTables) {
      if (table.tableName == tableName) {
        return table;
      }
    }
    return null;
  }

  /// Obtém informações de todas as tabelas
  String getAllTablesInfo() {
    final buffer = StringBuffer();
    buffer.writeln('=== TABELAS DISPONÍVEIS ===\n');

    for (final table in allTables) {
      buffer.writeln(table.getTableInfo());
      buffer.writeln('---');
    }

    return buffer.toString();
  }

  /// Verifica se uma tabela existe pelo nome
  bool hasTable(String tableName) {
    return getTableByName(tableName) != null;
  }

  /// Obtém a lista de nomes de todas as tabelas
  List<String> get tableNames =>
      allTables.map((table) => table.tableName).toList();
}
