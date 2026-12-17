// services/dungeon_data_service.dart

import '../enums/table_enums.dart';
import '../data/monstros_lb3.dart';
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
    final (occupantI, occupantII, leader) = _getOccupants(
      [col10Roll, col11Roll, col12Roll],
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
    final (occupantI, occupantII, leader) = _getOccupants(
      [col10Roll, col11Roll, col12Roll],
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

  /// Ocupante I, Ocupante II e Líder (colunas 10, 11 e 12), com as
  /// rolagens de [rolls] na mesma ordem.
  ///
  /// Pelas tabelas A13 as três posições sorteiam na mesma tabela, então
  /// uma criatura que já saiu é sorteada de novo (até algumas vezes, para
  /// tabelas com pouca variedade): a Tabela 9.1 nunca repete, porque cada
  /// coluna tem suas criaturas.
  (DungeonOccupantRoll, DungeonOccupantRoll, DungeonOccupantRoll)
  _getOccupants(
    List<int> rolls,
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    bool useEncounterTables,
  ) {
    // Só as tabelas A13 sorteiam de novo; na 9.1 a rolagem é a mesma.
    final tentativas =
        useEncounterTables &&
            terrainType != null &&
            difficultyLevel != null &&
            partyLevel != null
        ? 10
        : 1;
    final saidos = <String>{};
    final escolhidos = <DungeonOccupantRoll>[];
    for (var i = 0; i < 3; i++) {
      var o = _getOccupant(
        10 + i,
        rolls[i],
        terrainType,
        difficultyLevel,
        partyLevel,
        useEncounterTables,
      );
      for (var t = 1; t < tentativas && saidos.contains(o.name); t++) {
        o = _getOccupant(
          10 + i,
          rolls[i],
          terrainType,
          difficultyLevel,
          partyLevel,
          useEncounterTables,
        );
      }
      saidos.add(o.name);
      escolhidos.add(o);
    }
    return (escolhidos[0], escolhidos[1], escolhidos[2]);
  }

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
      // O Líder é um só. Os ocupantes moram na masmorra, então vale o
      // número de covil da Quantidade de Encontro, o Y de "X (Y)" (LB3
      // p. 8).
      if (column == 12) return DungeonOccupantRoll(occupant.description);
      return DungeonOccupantRoll(
        occupant.description,
        lairQuantity(occupant.description),
      );
    }

    final sorteado = rollEncounterMonster(
      terrainType: terrainType,
      difficultyLevel: difficultyLevel,
      partyLevel: partyLevel,
    );
    // O Líder é um só também quando sai das tabelas A13: a quantidade da
    // célula é de um grupo errante, não do chefe da masmorra.
    return column == 12 ? DungeonOccupantRoll(sorteado.name) : sorteado;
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
    } else if (encounter.isGroup || encounter.quantityExpression == null) {
      quantity = '${encounter.quantity}';
    } else {
      // Encontro com monstros errantes: vale o número impresso na célula
      // da tabela A13 (LB3 p. 213, "Número de Encontro"), que muda com a
      // dificuldade e o nível e nem sempre é o X de "X (Y)" da entrada do
      // monstro. Serve ao Novo Monstro e aos ocupantes tirados das tabelas.
      quantity = rolagemVisivel(
        encounter.quantityExpression!,
        encounter.quantity,
      );
    }
    return DungeonOccupantRoll(encounter.monsterName, quantity);
  }

  /// Quantos vivem no covil, o Y de "X (Y)" do LB3, com a rolagem à
  /// mostra: "1d6 × 10: 40". Vazio quando o livro não tem a criatura (o
  /// Necromante) ou quando ela não costuma ter covil.
  String lairQuantity(String name) {
    final covil = entradaLb3(name)?.covil;
    if (covil == null || covil == '0') return '';
    return rolagemVisivel(covil, _encounterService.rollExpression(covil));
  }

  /// "3d6: 11", "1d6 × 10: 40"; um número fixo fica só o número.
  static String rolagemVisivel(String expression, int value) =>
      int.tryParse(expression) != null
      ? '$value'
      : '${EncounterGenerationService.expressaoLegivel(expression)}: $value';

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

/// Um grupo da masmorra: o nome do monstro e a quantidade com a rolagem
/// ("3d10: 17", "solitário"); vazia para o Líder da Tabela 9.1.
class DungeonOccupantRoll {
  final String name;
  final String quantity;

  const DungeonOccupantRoll(this.name, [this.quantity = '']);

  /// Ex.: "Orcs, 1d6 × 10: 40", "Lobo (solitário)" ou só "Trolls".
  String get label => Dungeon.withQuantity(name, quantity);
}
