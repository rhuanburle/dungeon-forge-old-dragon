// models/encounter_generation.dart

import '../data/monstros_lb3.dart';
import '../enums/table_enums.dart';
import '../utils/money_format.dart';
import '../utils/tipos_de_tesouro.dart';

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

/// Parte de um grupo de humanos rolada pelo LB3, por exemplo "Cultistas", 5,
/// "2d4 = 5".
class GroupMember {
  final String name;
  final int quantity;

  /// Como saiu o número, por exemplo "2d4 = 5" ou "1 a cada 4". Vazio para
  /// quem vem sempre sozinho, como o Chefe da Guarda.
  final String detail;

  /// Verdadeiro quando o membro já está contado na primeira parte do grupo
  /// ("a cada 4 cultistas, um é Cultista Adepto").
  final bool included;

  /// XP de cada um, pela ficha do LB3 (Apêndice VI). Nulo nos
  /// aventureiros, que dão XP pelo nível.
  final int? xp;

  const GroupMember(
    this.name,
    this.quantity,
    this.detail, {
    this.included = false,
    this.xp,
  });

  /// Linha para exibir, por exemplo "Cultistas: 5, 2d4 = 5".
  String get label {
    if (quantity == 0) return '$name: $detail';
    return detail.isEmpty ? '$name: $quantity' : '$name: $quantity, $detail';
  }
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

  /// Verdadeiro para um grupo da Tabela A13.11 sem composição no LB3. Hoje
  /// todos os grupos têm composição em [group].
  final bool quantityUnspecified;

  /// Composição de um grupo da Tabela A13.11, rolada pelo LB3 (Apêndice VI,
  /// pp. 180-191). Vazio para monstros e animais.
  final List<GroupMember> group;

  /// Tamanho do grupo maior (acampamento ou tribo), como no LB3.
  final String? groupCamp;

  /// Cadeia de tabelas consultadas, da tabela do terreno até o resultado.
  final List<EncounterStep> chain;

  /// Expressão das cabeças da Hidra ("5", "5+1d3" ou "8+1d4"), se houver.
  final String? hydraHeadsExpression;

  /// Número de cabeças da Hidra rolado, se houver.
  final int? hydraHeads;

  /// Ajuste de quantidade escolhido pelo Mestre na hora da rolagem, de -0.5
  /// a +0.5 (Guia Ermos p. 86). Fica gravado no encontro.
  final double quantityAdjustment;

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
    this.quantityAdjustment = 0.0,
    this.group = const [],
    this.groupCamp,
  }) : tableTerrain = tableTerrain ?? terrainType;

  /// Indica se o encontro é um grupo de humanos com composição do LB3.
  bool get isGroup => group.isNotEmpty;

  /// Onde a criatura está no Livro III, por exemplo "Livro III, p. 81".
  String? get bookReference => monstrosLb3[monsterType]?.referencia;

  /// XP do encontro (LB3 p. 8): o da ficha vezes a quantidade final; num
  /// grupo, a soma dos membros, e quem está contado na primeira parte troca
  /// o XP dela pelo seu. Nulo quando a ficha diz "especial" ou o grupo dá
  /// XP pelo nível.
  int? get xpTotal {
    if (isGroup) {
      final base = group.first.xp;
      var total = 0;
      for (final m in group) {
        if (m.quantity == 0) continue;
        final xp = m.xp;
        if (xp == null || (m.included && base == null)) return null;
        total += m.quantity * (m.included ? xp - base! : xp);
      }
      return total;
    }
    final cada = monstrosLb3[monsterType]?.xp;
    return cada == null ? null : cada * adjustedQuantity;
  }

  /// XP para exibir: "90 (6 × 15)", "1.475" para uma criatura só,
  /// "especial, ver a ficha" ou, nos aventureiros, pelo nível.
  String? get xpLabel {
    final total = xpTotal;
    if (total == null) {
      if (isGroup) return 'pelo nível de cada um (Livro I, Tabela 9.4)';
      return monstrosLb3.containsKey(monsterType)
          ? 'especial, ver a ficha'
          : null;
    }
    if (isGroup || adjustedQuantity == 1) return formatMilhar(total);
    final cada = monstrosLb3[monsterType]!.xp!;
    return '${formatMilhar(total)} ($adjustedQuantity × ${formatMilhar(cada)})';
  }

  /// Tesouro do covil, que só aparece se o grupo achar e vasculhar o covil
  /// (LB3 p. 8): o tipo e o Tesouro Rápido, por exemplo "tipos B+C, cerca
  /// de 2.050 PO". Nulo quando a ficha não tem covil com tesouro.
  String? get lairTreasure {
    final codigo = monstrosLb3[monsterType]?.tesouroDoCovil;
    if (codigo == null) return null;
    if (codigo.toLowerCase().contains('especial')) {
      return 'especial, ver a ficha';
    }
    final rapido = TiposDeTesouro.rapidoDoCodigo(codigo);
    final tipo = codigo.contains(RegExp('[+,]')) ? 'tipos' : 'tipo';
    return rapido == null ? '$tipo $codigo' : '$tipo $codigo, cerca de $rapido';
  }

  /// Nome do monstro, com as cabeças no caso da Hidra.
  String get monsterName => hydraHeads != null
      ? '${monsterType.description} ($hydraHeads cabeças)'
      : monsterType.description;

  /// Indica se a dificuldade escolhida definiu o dado da primeira tabela.
  /// A Tabela A13.10 (Extraplanar) usa sempre 1d8 (Guia Ermos p. 96).
  bool get usesDifficulty => tableTerrain != TerrainType.extraplanar;

  /// Dado rolado na primeira tabela, por exemplo "1d12" ou "1d8".
  String get tableDice {
    if (chain.isNotEmpty) return chain.first.dice;
    return usesDifficulty ? '1d${difficultyLevel.diceSides}' : '1d8';
  }

  /// Fonte de todas as tabelas consultadas, por exemplo
  /// "Guia de Campanha: Ermos, pp. 88 e 97".
  String? get source {
    if (chain.isEmpty) return null;
    final pagina = RegExp(r'^(.*), p\. (\d+)$');
    String? livro;
    final paginas = <String>[];
    for (final s in chain) {
      final m = pagina.firstMatch(s.source);
      if (m == null || (livro != null && m[1] != livro)) {
        return chain.map((s) => s.source).toSet().join('; ');
      }
      livro = m[1];
      if (!paginas.contains(m[2])) paginas.add(m[2]!);
    }
    if (paginas.length == 1) return '$livro, p. ${paginas.first}';
    final ultimas = paginas.removeLast();
    return '$livro, pp. ${paginas.join(', ')} e $ultimas';
  }

  /// Cadeia resumida, por exemplo "Planícies → Animais → Leão".
  String get chainDescription {
    if (chain.isEmpty) return monsterName;
    return [...chain.map((s) => s.shortName), monsterName].join(' → ');
  }

  /// Texto da quantidade para exibir, por exemplo "2d4 = 5", "Solitário" ou
  /// "Grupo, tamanho no LB3".
  String get quantityLabel {
    if (isSolitary) return 'Solitário';
    if (quantityUnspecified) return 'Um grupo';
    if (isGroup) return '$quantity no grupo';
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
    if (isSolitary || quantityUnspecified || isGroup) {
      return quantity;
    }

    final clamped = adjustment.clamp(-maxAdjustment, maxAdjustment);
    final adjusted = (quantity + (quantity * clamped)).round();
    return adjusted < 1 ? 1 : adjusted;
  }

  /// Quantidade final, com o ajuste gravado na rolagem.
  int get adjustedQuantity => getAdjustedQuantity(quantityAdjustment);

  /// Indica se o ajuste gravado mudou a quantidade.
  bool get isAdjusted => adjustedQuantity != quantity;

  /// Gera uma descrição do encontro, com o ajuste gravado na rolagem.
  String generateDescription() =>
      generateDescriptionWithAdjustment(quantityAdjustment);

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
      ..writeln(
        usesDifficulty
            ? 'Dificuldade: ${difficultyLevel.description}, $tableDice'
            : 'Dado da tabela: $tableDice',
      );

    if (isSolitary || quantityUnspecified || isGroup || adjustment == 0) {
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

    for (final member in group) {
      buffer.writeln('  ${member.label}');
    }
    if (bookReference != null) buffer.writeln('Ficha: $bookReference');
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

  /// Ajuste de quantidade, de -0.5 a +0.5 (Guia Ermos p. 86). Gravado no
  /// encontro gerado.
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
         quantityAdjustment >= -EncounterGeneration.maxAdjustment &&
             quantityAdjustment <= EncounterGeneration.maxAdjustment,
         'Ajuste de quantidade deve estar entre -50% e +50%',
       );

  /// Cria uma cópia com novos valores. [clearNeighborTerrain] remove o
  /// terreno vizinho.
  EncounterGenerationRequest copyWith({
    TerrainType? terrainType,
    DifficultyLevel? difficultyLevel,
    PartyLevel? partyLevel,
    double? quantityAdjustment,
    TerrainType? neighborTerrain,
    bool clearNeighborTerrain = false,
  }) {
    return EncounterGenerationRequest(
      terrainType: terrainType ?? this.terrainType,
      difficultyLevel: difficultyLevel ?? this.difficultyLevel,
      partyLevel: partyLevel ?? this.partyLevel,
      quantityAdjustment: quantityAdjustment ?? this.quantityAdjustment,
      neighborTerrain: clearNeighborTerrain
          ? null
          : neighborTerrain ?? this.neighborTerrain,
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
  explore('Exploração do Hex'),
  hunt('Caçada'),

  /// Masmorra: um teste a cada 2 turnos (LB1 p. 72), ou a cada 3 ou 4
  /// quando os encontros são incomuns ou raros (LB3 p. 213).
  dungeonTurns('Turnos na masmorra');

  const EncounterCheckReason(this.description);
  final String description;
}

/// Frequência dos encontros na masmorra (LB3 p. 213): o teste continua 1
/// em 1d6, mas o intervalo muda com o quanto o lugar é povoado. O livro não
/// dá raridade por monstro; o Mestre escolhe pela masmorra ou pelo nível.
enum DungeonEncounterFrequency {
  common('Comuns', 2),
  uncommon('Incomuns', 3),
  rare('Raros', 4);

  const DungeonEncounterFrequency(this.description, this.turns);
  final String description;

  /// Turnos entre um teste e outro.
  final int turns;
}

/// Resultado de um teste de encontro aleatório: rola o dado; resultado até
/// o número de chances indica um encontro.
///
/// Nos Ermos, o dado vem do terreno (Tabela 3.1, Guia Ermos p. 38) e as
/// chances da periculosidade do Hex. Na masmorra é 1 em 1d6 a cada 2 turnos,
/// ou 1-2 com barulho alto ou luz (LB1 p. 72); aí [danger] é nulo.
class EncounterCheck {
  final TerrainType terrain;
  final DangerLevel? danger;
  final EncounterCheckReason reason;

  /// Lados do dado (6, 8 ou 10).
  final int dieSides;

  /// Resultados de 1 até [chances] indicam um encontro.
  final int chances;

  /// Resultado do dado.
  final int roll;

  /// Turnos entre os testes na masmorra; nulo nos Ermos.
  final int? turns;

  const EncounterCheck({
    required this.terrain,
    required this.reason,
    required this.dieSides,
    required this.chances,
    required this.roll,
    this.danger,
    this.turns,
  });

  /// Motivo do teste, por exemplo "Hex adentrado" ou "Três turnos na
  /// masmorra".
  String get reasonLabel {
    if (turns == null) return reason.description;
    const extenso = {2: 'Dois', 3: 'Três', 4: 'Quatro'};
    return '${extenso[turns] ?? '$turns'} turnos na masmorra';
  }

  /// Dado usado, por exemplo "1d8".
  String get dice => '1d$dieSides';

  /// Chances em texto, por exemplo "1-2 chances em 1d8".
  String get chanceLabel =>
      chances == 1 ? '1 chance em $dice' : '1-$chances chances em $dice';

  /// Indica se ocorre um encontro.
  bool get hasEncounter => roll <= chances;

  @override
  String toString() =>
      '$reasonLabel: $chanceLabel, rolou $roll → '
      '${hasEncounter ? 'encontro' : 'nada'}';
}
