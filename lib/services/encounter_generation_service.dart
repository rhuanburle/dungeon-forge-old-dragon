// services/encounter_generation_service.dart

import '../data/monstros_lb3.dart';
import '../enums/table_enums.dart';
import '../models/aproximacao.dart';
import '../models/encounter_generation.dart';
import '../tables/animals_table.dart';
import '../tables/base_table.dart';
import '../tables/table_manager.dart';
import '../utils/dice_roller.dart';
import '../utils/formula.dart';
import '../utils/tipos_de_tesouro.dart';

/// Gera encontros com as tabelas A13 do OD2 Guia de Campanha: Ermos
/// (Apêndice C, pp. 86-97) e faz o teste de encontro da Tabela 3.1 (p. 38).
class EncounterGenerationService {
  final TableManager _tableManager;
  final DiceRoller _diceRoller;

  /// Limite de segurança para cadeias "Jogue na Tabela ...". A maior cadeia
  /// possível no livro tem 4 tabelas (Terreno → Qualquer → Humanos → Especial).
  static const int _maxChain = 6;

  EncounterGenerationService({
    TableManager? tableManager,
    DiceRoller? diceRoller,
  }) : _tableManager = tableManager ?? TableManager(),
       _diceRoller = diceRoller ?? DiceRoller();

  // ---------------------------------------------------------------------------
  // Geração de encontro (tabelas A13)
  // ---------------------------------------------------------------------------

  /// Gera um encontro, seguindo as instruções "Jogue na Tabela ..." até
  /// chegar a um monstro e rolando a quantidade impressa na célula.
  EncounterGeneration generateEncounter(EncounterGenerationRequest request) {
    final tableTerrain = resolveTableTerrain(
      request.terrainType,
      neighborTerrain: request.neighborTerrain,
    );
    final chain = <EncounterStep>[];

    // 1. Tabela do terreno.
    final table = _tableManager.encounterTableFor(tableTerrain);
    final topSides = tableTerrain == TerrainType.extraplanar
        ? table
              .diceSides // A13.10 usa sempre 1d8
        : request.difficultyLevel.diceSides;
    final topRoll = _rollDie(topSides);
    var entry = table.getByPartyLevel(request.partyLevel, topRoll);
    chain.add(_step(table, _shortName(table), '1d$topSides', topRoll, entry));

    // 2. Segue as referências para subtabelas.
    var fromHumans = false;
    while (entry.isReference) {
      if (chain.length >= _maxChain) {
        throw StateError('Cadeia de tabelas longa demais: $chain');
      }
      final reference = entry.reference!;
      switch (reference) {
        case TableReference.animalsTable:
          final animals = _tableManager.animalsTable;
          if (!AnimalsTable.hasTerrain(tableTerrain)) {
            throw StateError(
              'A Tabela A13.12 não tem coluna para ${tableTerrain.description}',
            );
          }
          final roll = _rollDie(6);
          entry = animals.getByTerrain(tableTerrain, roll);
          chain.add(_step(animals, 'Animais', '1d6', roll, entry));
        case TableReference.anyTableI:
        case TableReference.anyTableII:
        case TableReference.anyTableIII:
          // A A13.9 também segue a dificuldade escolhida (Guia Ermos p. 86).
          final any = _tableManager.anyHabitatTable;
          final sides = request.difficultyLevel.diceSides;
          final roll = _rollDie(sides);
          final column = reference.index - TableReference.anyTableI.index + 1;
          entry = any.getColumnValue(column, roll);
          chain.add(
            _step(any, 'Qualquer ${_roman(column)}', '1d$sides', roll, entry),
          );
        case TableReference.humansTable:
          // A coluna da A13.11 é a do nível do grupo.
          final humans = _tableManager.humansTable;
          final roll = _roll2d6();
          entry = humans.getByPartyLevel(request.partyLevel, roll);
          chain.add(_step(humans, 'Humanos', '2d6', roll, entry));
          fromHumans = true;
        case TableReference.humansSpecialColumn:
          final humans = _tableManager.humansTable;
          final roll = _roll2d6();
          entry = humans.getSpecial(roll);
          chain.add(_step(humans, 'Humanos (Especial)', '2d6', roll, entry));
          fromHumans = true;
        case TableReference.extraplanarTableI:
        case TableReference.extraplanarTableII:
        case TableReference.extraplanarTableIII:
          final extra = _tableManager.extraplanarTable;
          final roll = _rollDie(8);
          final column =
              reference.index - TableReference.extraplanarTableI.index + 1;
          entry = extra.getColumnValue(column, roll);
          chain.add(
            _step(extra, 'Extraplanar ${_roman(column)}', '1d8', roll, entry),
          );
      }
    }

    // 3. Quantidade da célula final. Grupos de humanos não têm número na
    // A13.11: o tamanho vem do LB3, Apêndice VI (pp. 180-191).
    final grupoLb3 = fromHumans ? gruposLb3[entry.monster] : null;
    final group = grupoLb3 != null
        ? _rollGroup(grupoLb3)
        : const <GroupMember>[];
    final quantityUnspecified = fromHumans && grupoLb3 == null;
    final isSolitary = entry.isSolitary && !fromHumans;
    final quantity = group.isNotEmpty
        ? group.fold(0, (soma, m) => m.included ? soma : soma + m.quantity)
        : entry.quantity != null
        ? rollExpression(entry.quantity!)
        : 1;
    final heads = entry.heads != null ? rollExpression(entry.heads!) : null;

    return EncounterGeneration(
      terrainType: request.terrainType,
      tableTerrain: tableTerrain,
      difficultyLevel: request.difficultyLevel,
      partyLevel: request.partyLevel,
      roll: topRoll,
      monsterType: entry.monster!,
      quantity: quantity,
      isSolitary: isSolitary,
      quantityExpression: entry.quantity,
      quantityUnspecified: quantityUnspecified,
      chain: List.unmodifiable(chain),
      hydraHeadsExpression: entry.heads,
      hydraHeads: heads,
      quantityAdjustment: request.quantityAdjustment,
      group: group,
      groupCamp: grupoLb3?.acampamento,
    );
  }

  /// Tesouro que as criaturas do encontro carregam (LB3 p. 8; Tabela 9.5
  /// do Livro I), um por criatura e somado. Alguns grupos têm um tesouro
  /// só, ou só uma parte o carrega ([GrupoLb3.tesouroUnico] e
  /// [GrupoLb3.tesouroDe]). Nulo quando a ficha não traz tesouro carregado.
  String? rollCarriedTreasure(EncounterGeneration e) {
    final codigo = monstrosLb3[e.monsterType]?.tesouroCarregado;
    if (codigo == null) return null;
    if (codigo.toLowerCase().contains('especial')) {
      return 'especial, ver a ficha';
    }
    final grupo = gruposLb3[e.monsterType];
    final vezes = switch (grupo) {
      GrupoLb3(tesouroUnico: true) => 1,
      GrupoLb3(tesouroDe: final quem?) =>
        e.group.where((m) => m.name == quem).fold(0, (n, m) => n + m.quantity),
      _ => e.adjustedQuantity,
    };
    if (vezes == 0) return null;
    return TiposDeTesouro.sortear(codigo, vezes: vezes, dice: _diceRoller);
  }

  /// Rola a composição de um grupo de humanos pelo LB3: cada parte, as
  /// chances de presença e as variações "a cada N, um deles será ...".
  List<GroupMember> _rollGroup(GrupoLb3 grupo) {
    final membros = <GroupMember>[];
    var primeira = 0;
    for (var i = 0; i < grupo.partes.length; i++) {
      final parte = grupo.partes[i];
      final int n;
      final String detalhe;
      if (parte.chance > 0) {
        final dado = _rollDie(6);
        final chances = parte.chance == 1 ? '1' : '1-${parte.chance}';
        if (dado > parte.chance) {
          membros.add(
            GroupMember(
              parte.nome,
              0,
              'não veio, $dado em 1d6 e a chance era $chances',
              xp: parte.xp,
            ),
          );
          continue;
        }
        n = int.parse(parte.quantidade);
        detalhe = 'veio, $dado em 1d6 e a chance era $chances';
      } else if (i == 0 && grupo.membrosPorD6 != null) {
        final dado = _rollDie(6);
        n = grupo.membrosPorD6![dado - 1];
        detalhe = '1d6 deu $dado na Tabela A6.1';
      } else if (parte.quantidade.contains('d')) {
        n = rollExpression(parte.quantidade);
        detalhe = '${expressaoLegivel(parte.quantidade)} = $n';
      } else {
        n = int.parse(parte.quantidade);
        detalhe = '';
      }
      if (i == 0) primeira = n;
      membros.add(GroupMember(parte.nome, n, detalhe, xp: parte.xp));
    }
    var total = membros.fold(0, (soma, m) => soma + m.quantity);
    for (final v in grupo.variacoes) {
      final base = v.adicional ? total : primeira;
      final conta = base ~/ v.aCada;
      var k = v.lider && conta == 0 ? 1 : conta;
      if (k == 0) continue;
      var detalhe = conta == 0
          ? 'entre os $primeira, sempre 1 no comando'
          : 'entre os $primeira, 1 a cada ${v.aCada}';
      if (v.aventureiro != null) {
        // Liderança: 1-2 em 1d6 de o aventureiro liderar no lugar do Líder.
        final dado = _rollDie(6);
        if (dado <= 2) {
          membros.add(
            GroupMember(
              v.aventureiro!,
              1,
              'lidera no lugar do ${v.nome}, $dado em 1d6 e a chance era 1-2',
              included: true,
              xp: v.xpAventureiro,
            ),
          );
          k -= 1;
          if (k == 0) continue;
        } else {
          detalhe += '; o aventureiro não lidera, $dado em 1d6';
        }
      }
      final nome = k == 1 ? v.nome : v.plural;
      if (v.adicional) {
        membros.add(
          GroupMember(nome, k, 'a mais, 1 a cada ${v.aCada}', xp: v.xp),
        );
        total += k;
      } else {
        membros.add(GroupMember(nome, k, detalhe, included: true, xp: v.xp));
      }
    }
    return membros;
  }

  /// Expressão como se lê: "1d6+1x10" vira "(1d6+1) × 10".
  static String expressaoLegivel(String expressao) {
    final m = RegExp(r'^(.+)x(\d+)$').firstMatch(expressao);
    if (m == null) return expressao;
    final base = m[1]!.contains('+') ? '(${m[1]})' : m[1]!;
    return '$base × ${m[2]}';
  }

  /// Um encontro para cada teste positivo, na ordem dos testes (Guia Ermos
  /// p. 39: cada teste extra pode trazer o seu encontro).
  List<EncounterGeneration> encountersForChecks(
    List<EncounterCheck> checks,
    EncounterGenerationRequest request,
  ) => [
    for (final check in checks)
      if (check.hasEncounter) generateEncounter(request),
  ];

  /// Terreno cuja tabela é usada. Oceanos não têm tabela: usa-se a do
  /// terreno vizinho ou a A13.9 (Guia Ermos p. 86, "Encontros em Oceanos").
  static TerrainType resolveTableTerrain(
    TerrainType terrain, {
    TerrainType? neighborTerrain,
  }) {
    if (terrain != TerrainType.oceans) return terrain;
    if (neighborTerrain == null || neighborTerrain == TerrainType.oceans) {
      return TerrainType.any;
    }
    return neighborTerrain;
  }

  /// Rola uma expressão de quantidade do livro: "3", "2d4", "10d4",
  /// "5+1d3", "4d6+10" ou "1d6+1x10", que é (1d6+1) × 10 (LB3 p. 185).
  int rollExpression(String expression) =>
      Formula.parse(expression).rolar(_diceRoller);

  // ---------------------------------------------------------------------------
  // Teste de encontro aleatório (Tabela 3.1)
  // ---------------------------------------------------------------------------

  /// Dado do teste de encontro por terreno (Guia Ermos p. 38, Tabela 3.1):
  /// Planície e Colina d6; Deserto, Geleira e Pântano d8; Floresta e
  /// Montanha d10. Nulo para terrenos que a tabela não cobre (Subterrâneo,
  /// Qualquer Habitat, Extraplanar e Oceanos).
  static int? encounterCheckDie(TerrainType terrain) {
    switch (terrain) {
      case TerrainType.plains:
      case TerrainType.hills:
        return 6;
      case TerrainType.deserts:
      case TerrainType.glaciers:
      case TerrainType.swamps:
        return 8;
      case TerrainType.forests:
      case TerrainType.mountains:
        return 10;
      case TerrainType.subterranean:
      case TerrainType.any:
      case TerrainType.extraplanar:
      case TerrainType.oceans:
        return null;
    }
  }

  /// Faz um teste de encontro aleatório: 1 chance (Hex Normal), 1-2
  /// (Perigoso) ou 1-3 (Extremo) no dado do terreno (Guia Ermos p. 38).
  EncounterCheck checkForEncounter({
    required TerrainType terrain,
    required DangerLevel danger,
    EncounterCheckReason reason = EncounterCheckReason.enteredHex,
  }) {
    final sides = encounterCheckDie(terrain);
    if (sides == null) {
      throw ArgumentError(
        'A Tabela 3.1 não define chance de encontro para '
        '${terrain.description}',
      );
    }
    return EncounterCheck(
      terrain: terrain,
      danger: danger,
      reason: reason,
      dieSides: sides,
      chances: danger.chances,
      roll: _rollDie(sides),
    );
  }

  /// Chances em 1d6 do teste de masmorra (LB1 p. 72): 1, ou 1-2 com
  /// barulhos altos ou luz de tochas, fogueiras, lanternas ou lamparinas.
  static int dungeonCheckChances({bool noiseOrLight = false}) =>
      noiseOrLight ? 2 : 1;

  /// Teste de encontro aleatório na masmorra: 1 em 1d6 a cada 2 turnos
  /// (LB1 p. 72), ou a cada 3 ou 4 turnos quando os encontros são
  /// incomuns ou raros (LB3 p. 213). Vale para o Subterrâneo, que a Tabela
  /// 3.1 não cobre.
  EncounterCheck checkDungeon({
    bool noiseOrLight = false,
    DungeonEncounterFrequency frequency = DungeonEncounterFrequency.common,
  }) {
    return EncounterCheck(
      terrain: TerrainType.subterranean,
      reason: EncounterCheckReason.dungeonTurns,
      dieSides: 6,
      chances: dungeonCheckChances(noiseOrLight: noiseOrLight),
      roll: _rollDie(6),
      turns: frequency.turns,
    );
  }

  /// Testes de um dia num Hex (Guia Ermos p. 39, "Frequência"): um teste ao
  /// adentrar o Hex, mais um teste extra se o grupo Explorar e outro se
  /// Caçar.
  List<EncounterCheck> checksForHex({
    required TerrainType terrain,
    required DangerLevel danger,
    bool exploring = false,
    bool hunting = false,
  }) {
    return [
      checkForEncounter(terrain: terrain, danger: danger),
      if (exploring)
        checkForEncounter(
          terrain: terrain,
          danger: danger,
          reason: EncounterCheckReason.explore,
        ),
      if (hunting)
        checkForEncounter(
          terrain: terrain,
          danger: danger,
          reason: EncounterCheckReason.hunt,
        ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Auxiliares
  // ---------------------------------------------------------------------------

  EncounterStep _step(
    MonsterTable table,
    String shortName,
    String dice,
    int roll,
    EncounterEntry entry,
  ) {
    return EncounterStep(
      tableName: table.tableName,
      shortName: shortName,
      dice: dice,
      roll: roll,
      result: entry.label,
      source: table.source,
    );
  }

  String _shortName(MonsterTable table) => table.terrainType.description;

  static String _roman(int column) => const ['I', 'II', 'III'][column - 1];

  /// Distância, surpresa e reação do encontro (LB2 p.84, LB1 p.80).
  AproximacaoDoEncontro rollApproach(TerrainType terrain) {
    final dados = AproximacaoDoEncontro.dadosPara(terrain);
    final distancia = dados == null ? null : _roll(dados.$1, 6);
    return AproximacaoDoEncontro(
      dadosDaDistancia: dados == null ? null : '${dados.$1}d6 × ${dados.$2} m',
      rolagemDaDistancia: distancia,
      metros: dados == null ? null : distancia! * dados.$2,
      surpresaDoGrupo: _rollDie(6),
      surpresaDosMonstros: _rollDie(6),
      reacao: _roll2d6(),
    );
  }

  int _rollDie(int sides) => _roll(1, sides);

  int _roll2d6() => _roll(2, 6);

  /// Todo dado dos encontros passa por [DiceRoller.rollDice]: um dado de
  /// teste controla também as A13 rodadas dentro da Masmorra.
  int _roll(int times, int sides) => _diceRoller.rollDice(times, sides);
}
