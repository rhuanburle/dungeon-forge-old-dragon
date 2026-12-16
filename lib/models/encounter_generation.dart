// models/encounter_generation.dart

import '../enums/table_enums.dart';

/// Um passo da rolagem: uma tabela consultada, o dado, o resultado do dado e
/// o texto da célula (por exemplo "Jogue na Tabela de Animais" ou "Lobo").
class EncounterStep {
  /// Nome completo da tabela, por exemplo "Tabela A13.12 - Animais".
  final String tableName;

  /// Nome curto para exibir a cadeia, por exemplo "Animais" ou "Qualquer II".
  final String shortName;

  /// Dado rolado, por exemplo "1d12", "1d8" ou "2d6".
  final String dice;

  /// Resultado do dado.
  final int roll;

  /// Texto da célula como impresso no livro, por exemplo "Orc (2d4)".
  final String result;

  /// Fonte no livro, por exemplo "Guia de Campanha: Ermos, p. 88".
  final String source;

  const EncounterStep({
    required this.tableName,
    required this.shortName,
    required this.dice,
    required this.roll,
    required this.result,
    required this.source,
  });

  @override
  String toString() => '$shortName ($dice: $roll) → $result';
}

/// Resultado de uma geração de encontro (tabelas A13 do Guia Ermos).
class EncounterGeneration {
  /// Terreno escolhido (pode ser Oceanos).
  final TerrainType terrainType;

  /// Terreno cuja tabela foi usada. Para Oceanos é o terreno vizinho ou
  /// "Qualquer Habitat" (Guia Ermos p. 86).
  final TerrainType tableTerrain;

  final DifficultyLevel difficultyLevel;
  final PartyLevel partyLevel;

  /// Resultado do dado na primeira tabela (a do terreno).
  final int roll;

  /// Monstro final, depois de seguir todas as instruções "Jogue na Tabela".
  final MonsterType monsterType;

  /// Quantidade rolada. 1 para encontros solitários e para grupos sem número
  /// na tabela (ver [quantityUnspecified]).
  final int quantity;

  /// Sem número ao lado do monstro na tabela = solitário (Guia Ermos p. 86).
  final bool isSolitary;

  /// Expressão da quantidade impressa na célula, por exemplo "2d4".
  final String? quantityExpression;

  /// Verdadeiro para grupos da Tabela A13.11 (Humanos e Semi-Humanos), que
  /// não trazem número: o tamanho do grupo é descrito no LB3.
  final bool quantityUnspecified;

  /// Cadeia de tabelas consultadas, da tabela do terreno até o resultado.
  final List<EncounterStep> chain;

  /// Expressão das cabeças da Hidra ("5", "5+1d3" ou "8+1d4"), se houver.
  final String? hydraHeadsExpression;

  /// Número de cabeças da Hidra rolado, se houver.
  final int? hydraHeads;

  const EncounterGeneration({
    required this.terrainType,
    required this.difficultyLevel,
    required this.partyLevel,
    required this.roll,
    required this.monsterType,
    required this.quantity,
    required this.isSolitary,
    TerrainType? tableTerrain,
    this.quantityExpression,
    this.quantityUnspecified = false,
    this.chain = const [],
    this.hydraHeadsExpression,
    this.hydraHeads,
  }) : tableTerrain = tableTerrain ?? terrainType;

  /// Nome do monstro, com as cabeças no caso da Hidra.
  String get monsterName => hydraHeads != null
      ? '${monsterType.description} ($hydraHeads cabeças)'
      : monsterType.description;

  /// Fonte da última tabela consultada.
  String? get source => chain.isEmpty ? null : chain.last.source;

  /// Cadeia resumida, por exemplo "Planícies → Animais → Leão".
  String get chainDescription {
    if (chain.isEmpty) return monsterName;
    return [...chain.map((s) => s.shortName), monsterName].join(' → ');
  }

  /// Texto da quantidade para exibir, por exemplo "2d4 = 5", "Solitário" ou
  /// "Grupo (tamanho no LB3)".
  String get quantityLabel {
    if (isSolitary) return 'Solitário';
    if (quantityUnspecified) return 'Grupo (tamanho no LB3)';
    if (quantityExpression != null) return '$quantityExpression = $quantity';
    return quantity.toString();
  }

  /// Resumo em uma linha, por exemplo "Animais → Lobo (Solitário)".
  String get summary => '$chainDescription ($quantityLabel)';

  /// Ajuste máximo da quantidade permitido pelo livro: o Mestre pode
  /// aumentar ou diminuir em 50% a quantidade sorteada (Guia Ermos p. 86).
  static const double maxAdjustment = 0.5;

  /// Calcula a quantidade ajustada baseada no ajuste fornecido
  ///
  /// [adjustment] - Ajuste em fração (0.5 = +50%), limitado a ±50%.
  /// Retorna a quantidade original se for um encontro solitário ou um grupo
  /// sem número na tabela.
  int getAdjustedQuantity(double adjustment) {
    if (isSolitary || quantityUnspecified) {
      return quantity;
    }

    final clamped = adjustment.clamp(-maxAdjustment, maxAdjustment);
    final adjusted = (quantity + (quantity * clamped)).round();
    return adjusted < 1 ? 1 : adjusted;
  }

  /// Gera uma descrição do encontro
  String generateDescription() => generateDescriptionWithAdjustment(0);

  /// Gera uma descrição com quantidade ajustada
  String generateDescriptionWithAdjustment(double adjustment) {
    final buffer = StringBuffer()
      ..writeln('Encontro: $chainDescription')
      ..writeln('Terreno: ${terrainType.description}');
    if (tableTerrain != terrainType) {
      buffer.writeln('Tabela usada: ${tableTerrain.description}');
    }
    buffer
      ..writeln('Nível do grupo: ${partyLevel.description}')
      ..writeln('Dificuldade: ${difficultyLevel.description}');

    if (isSolitary || quantityUnspecified || adjustment == 0) {
      buffer.writeln('Quantidade: $quantityLabel');
    } else {
      final percent = (adjustment.clamp(-maxAdjustment, maxAdjustment) * 100)
          .round();
      final sign = percent > 0 ? '+' : '';
      buffer.writeln(
        'Quantidade: ${getAdjustedQuantity(adjustment)} '
        '($quantityLabel, $sign$percent%)',
      );
    }

    for (final step in chain) {
      buffer.writeln('  $step');
    }
    return buffer.toString();
  }
}

/// Requisição de geração de encontro.
class EncounterGenerationRequest {
  final TerrainType terrainType;
  final DifficultyLevel difficultyLevel;
  final PartyLevel partyLevel;

  /// Ajuste de quantidade, de -0.5 a +0.5 (Guia Ermos p. 86).
  final double quantityAdjustment;

  /// Para Oceanos: terreno vizinho cuja tabela será usada. Se nulo, usa a
  /// Tabela A13.9 (Qualquer Habitat), como manda o Guia Ermos (p. 86).
  final TerrainType? neighborTerrain;

  const EncounterGenerationRequest({
    required this.terrainType,
    required this.difficultyLevel,
    required this.partyLevel,
    this.quantityAdjustment = 0.0,
    this.neighborTerrain,
  }) : assert(
         quantityAdjustment >= -1.0 && quantityAdjustment <= 1.0,
         'Ajuste de quantidade deve estar entre -100% e +100%',
       );

  /// Cria uma cópia com novos valores
  EncounterGenerationRequest copyWith({
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    double? quantityAdjustment,
    TerrainType? neighborTerrain,
  }) {
    return EncounterGenerationRequest(
      terrainType: terrainType ?? this.terrainType,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      partyLevel: partyLevel ?? this.partyLevel,
      quantityAdjustment: quantityAdjustment ?? this.quantityAdjustment,
      neighborTerrain: neighborTerrain ?? this.neighborTerrain,
    );
  }

  /// Converte para string para debug
  @override
  String toString() {
    return 'EncounterGenerationRequest('
        'terrainType: $terrainType, '
        'difficultyLevel: $difficultyLevel, '
        'partyLevel: $partyLevel, '
        'quantityAdjustment: $quantityAdjustment, '
        'neighborTerrain: $neighborTerrain)';
  }
}

/// Motivo de um teste de encontro aleatório (Guia Ermos p. 39, "Frequência").
enum EncounterCheckReason {
  enteredHex('Hex adentrado'),
  explore('Explorar (teste extra)'),
  hunt('Caçar (teste extra)');

  const EncounterCheckReason(this.description);
  final String description;
}

/// Resultado de um teste de encontro aleatório (Tabela 3.1, Guia Ermos
/// p. 38): rola o dado do terreno; resultado até o número de chances da
/// periculosidade indica um encontro.
class EncounterCheck {
  final TerrainType terrain;
  final DangerLevel danger;
  final EncounterCheckReason reason;

  /// Lados do dado do terreno (6, 8 ou 10).
  final int dieSides;

  /// Resultado do dado.
  final int roll;

  const EncounterCheck({
    required this.terrain,
    required this.danger,
    required this.reason,
    required this.dieSides,
    required this.roll,
  });

  /// Dado usado, por exemplo "1d8".
  String get dice => '1d$dieSides';

  /// Chances em texto, por exemplo "1-2 chances em 1d8".
  String get chanceLabel => danger.chances == 1
      ? '1 chance em $dice'
      : '1-${danger.chances} chances em $dice';

  /// Indica se ocorre um encontro.
  bool get hasEncounter => roll <= danger.chances;

  @override
  String toString() =>
      '${reason.description}: $chanceLabel, rolou $roll → '
      '${hasEncounter ? 'encontro' : 'nada'}';
}
