// services/dungeon_data_service.dart

import '../enums/table_enums.dart';
import '../models/dungeon.dart';
import '../models/dto/dungeon_generation_dto.dart';
import '../tables/table_manager.dart';
import '../models/encounter_generation.dart';
import 'encounter_generation_service.dart';
import '../utils/dice_roller.dart';

/// Serviço responsável por gerar dados da masmorra usando a Tabela 9.1
/// (OD2 Livro I – Regras Básicas, pp. 142-143): 2d6 em cada coluna.
class DungeonDataService {
  final TableManager _tableManager = TableManager();
  final DiceRoller _dice;

  DungeonDataService({DiceRoller? dice})
    : _dice = dice ?? DiceRoller(),
      _encounterService = EncounterGenerationService(diceRoller: dice);
  final EncounterGenerationService _encounterService;

  /// Gera os dados da masmorra usando a Tabela 9.1
  DungeonGenerationDto generateDungeonData({
    int? level,
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    bool useEncounterTables = false,
  }) {
    final dungeonTable = _tableManager.dungeonTable;

    // Rolagem de 2d6 para cada coluna da Tabela 9.1
    final col1Roll = _dice.rollDice(2, 6);
    final col2Roll = _dice.rollDice(2, 6);
    final col3Roll = _dice.rollDice(2, 6);
    final col4Roll = _dice.rollDice(2, 6);
    final col5Roll = _dice.rollDice(2, 6);
    final col6Roll = _dice.rollDice(2, 6);
    final col7Roll = _dice.rollDice(2, 6);
    final col8Roll = _dice.rollDice(2, 6);
    final col9Roll = _dice.rollDice(2, 6);
    final col10Roll = _dice.rollDice(2, 6);
    final col11Roll = _dice.rollDice(2, 6);
    final col12Roll = _dice.rollDice(2, 6);
    final col13Roll = _dice.rollDice(2, 6);
    final col14Roll = _dice.rollDice(2, 6);
    final col15Roll = _dice.rollDice(2, 6);

    // Obtém os valores das tabelas
    final type = dungeonTable.getColumn1(col1Roll);
    final builderOrInhabitant = dungeonTable.getColumn2(col2Roll);
    final status = dungeonTable.getColumn3(col3Roll);
    final objective = dungeonTable.getColumn4(col4Roll);
    final target = dungeonTable.getColumn5(col5Roll);
    final targetStatus = dungeonTable.getColumn6(col6Roll);
    final location = dungeonTable.getColumn7(col7Roll);
    final entry = dungeonTable.getColumn8(col8Roll);
    final sizeFormula = dungeonTable.getColumn9(col9Roll);

    // Obtém ocupantes - usa tabelas A13 se solicitado
    final occupantI = _getOccupant(
      10,
      col10Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      useEncounterTables,
    );
    final occupantII = _getOccupant(
      11,
      col11Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      useEncounterTables,
    );
    final leader = _getOccupant(
      12,
      col12Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      useEncounterTables,
    );

    final rumorSubject = dungeonTable.getColumn13(col13Roll);
    final rumorAction = dungeonTable.getColumn14(col14Roll);
    final rumorLocation = dungeonTable.getColumn15(col15Roll);

    // Armazena os dados atuais para regeneração
    _currentDungeonData = DungeonGenerationDto(
      type: type,
      builderOrInhabitant: builderOrInhabitant,
      status: status,
      objective: objective,
      target: target,
      targetStatus: targetStatus,
      location: location,
      entry: entry,
      sizeFormula: sizeFormula,
      occupantI: occupantI.name,
      occupantII: occupantII.name,
      leader: leader.name,
      occupantIQuantity: occupantI.quantity,
      occupantIIQuantity: occupantII.quantity,
      leaderQuantity: leader.quantity,
      rumorSubject: rumorSubject,
      rumorAction: rumorAction,
      rumorLocation: rumorLocation,
    );

    return _currentDungeonData!;
  }

  /// Regenera apenas os ocupantes da masmorra usando tabelas A13
  void regenerateOccupants({
    required TerrainType terrainType,
    required DifficultyLevel difficultyLevel,
    required PartyLevel partyLevel,
  }) {
    // Gera novos dados de ocupantes
    final col10Roll = _dice.rollDice(2, 6);
    final col11Roll = _dice.rollDice(2, 6);
    final col12Roll = _dice.rollDice(2, 6);

    // Obtém ocupantes usando tabelas A13
    final occupantI = _getOccupant(
      10,
      col10Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      true, // useEncounterTables = true
    );
    final occupantII = _getOccupant(
      11,
      col11Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      true, // useEncounterTables = true
    );
    final leader = _getOccupant(
      12,
      col12Roll,
      terrainType,
      difficultyLevel,
      partyLevel,
      true, // useEncounterTables = true
    );

    // Atualiza os dados da masmorra
    _currentDungeonData = _currentDungeonData?.copyWith(
      occupantI: occupantI.name,
      occupantII: occupantII.name,
      leader: leader.name,
      occupantIQuantity: occupantI.quantity,
      occupantIIQuantity: occupantII.quantity,
      leaderQuantity: leader.quantity,
    );
  }

  /// Dados atuais da masmorra (para regeneração de ocupantes)
  DungeonGenerationDto? _currentDungeonData;

  /// Obtém ocupante usando tabela A13 ou a [column] (10 = Ocupante I,
  /// 11 = Ocupante II, 12 = Líder) da Tabela 9.1.
  DungeonOccupantRoll _getOccupant(
    int column,
    int roll,
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    bool useEncounterTables,
  ) {
    // Se não usar tabelas de encontro, usa a tabela padrão da masmorra
    if (!useEncounterTables ||
        terrainType == null ||
        difficultyLevel == null ||
        partyLevel == null) {
      final dungeonTable = _tableManager.dungeonTable;
      final occupant = column == 12
          ? dungeonTable.getColumn12(roll)
          : column == 11
          ? dungeonTable.getColumn11(roll)
          : dungeonTable.getColumn10(roll);
      return DungeonOccupantRoll(occupant.description);
    }

    return rollEncounterMonster(
      terrainType: terrainType,
      difficultyLevel: difficultyLevel,
      partyLevel: partyLevel,
    );
  }

  /// Um monstro das tabelas A13 (Guia de Campanha: Ermos, Apêndice C),
  /// seguindo as instruções "Jogue na Tabela ..." até chegar a um monstro,
  /// com a quantidade sorteada.
  DungeonOccupantRoll rollEncounterMonster({
    required TerrainType terrainType,
    required DifficultyLevel difficultyLevel,
    required PartyLevel partyLevel,
  }) {
    final encounter = _encounterService.generateEncounter(
      EncounterGenerationRequest(
        terrainType: terrainType,
        difficultyLevel: difficultyLevel,
        partyLevel: partyLevel,
      ),
    );
    final String quantity;
    if (encounter.isSolitary) {
      quantity = DungeonGenerationDto.ehFeminino(encounter.monsterName)
          ? 'solitária'
          : 'solitário';
    } else if (encounter.quantityUnspecified) {
      quantity = 'grupo, tamanho no LB3';
    } else {
      quantity = '${encounter.quantity}';
    }
    return DungeonOccupantRoll(encounter.monsterName, quantity);
  }

  /// Resolve referências de ocupantes nos rumores
  String resolveOccupantReferences(
    String text,
    String occupantI,
    String occupantII,
    String leader,
  ) {
    return text
        .replaceAll('[coluna 10]', occupantI)
        .replaceAll('[coluna 11]', occupantII)
        .replaceAll('[coluna 12]', leader);
  }

  /// Obtém informações sobre a tabela de masmorras
  String getDungeonTableInfo() {
    return _tableManager.dungeonTable.getTableInfo();
  }
}

/// Um grupo da masmorra: o nome do monstro e, quando vem das tabelas de
/// encontro, a quantidade ("5", "solitário").
class DungeonOccupantRoll {
  final String name;
  final String quantity;

  const DungeonOccupantRoll(this.name, [this.quantity = '']);

  /// Ex.: "Orc (5)", "Lobo (solitário)" ou só "Trolls".
  String get label => Dungeon.withQuantity(name, quantity);
}
