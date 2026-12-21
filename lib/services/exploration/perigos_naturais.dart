import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';
part 'perigos_naturais_regras.dart';

/// Perigos naturais (Tabela 4.38, Guia Ermos p. 73, e Apêndice B, p. 77-85).
class GeradorDePerigos {
  GeradorDePerigos(this._dados);

  final DiceRoller _dados;

  /// Gera perigo natural (Tabela 4.38, Guia Ermos p. 73) no terreno do Hex,
  /// com as regras, desdobramentos e variações do Apêndice B.
  NaturalDanger generateNaturalDanger(HexTerrain terrain) =>
      generateNaturalDangerWithRoll(terrain, _dados.rollDice(1, 6));

  /// Versão determinística do sorteio do tipo; desdobramentos e variações
  /// continuam aleatórios.
  NaturalDanger generateNaturalDangerWithRoll(HexTerrain terrain, int roll) =>
      describeNaturalDanger(
        _naturalDangerTable[terrain]![linhaDoD6(roll)],
        terrain: terrain,
      );

  /// Regras completas de um perigo natural já conhecido. [optionRoll]
  /// substitui o 1d6 de cada desdobramento/variação (para testes).
  NaturalDanger describeNaturalDanger(
    NaturalDangerType type, {
    HexTerrain? terrain,
    int Function()? optionRoll,
  }) {
    final rule = _naturalDangerRules[type]!;
    final roll = optionRoll ?? () => _dados.rollDice(1, 6);
    final unfoldings = <String>[];
    for (final (name, chances, effect) in rule.unfoldings) {
      if (roll() <= chances) unfoldings.add('$name: $effect');
    }
    for (final (name, chances, effect) in rule.variations) {
      if (roll() <= chances) {
        unfoldings.add('Variação $name: $effect');
        break;
      }
    }
    // Tsunami: só em Hex de oceano, 1-2 chances em 1d6 (p. 84).
    if (type == NaturalDangerType.earthquake &&
        terrain == HexTerrain.ocean &&
        roll() <= 2) {
      unfoldings.add(
        'Tsunami: JPD; sucesso sofre 10d6 de dano, falha é morte por '
        'afogamento',
      );
    }
    var effects = rule.effects;
    // Deslizamentos em Colinas são menos drásticos (p. 78).
    if (type == NaturalDangerType.avalanches && terrain == HexTerrain.hill) {
      effects =
          'Colinas: JPD bem-sucedida sofre 2d6 de dano sem soterramento; '
          'falha significa soterramento parcial (teste de Força ou ajuda '
          'externa para sair).';
    }
    final journeyPoints = rule.journeyPoints;
    final details = StringBuffer()
      ..writeln(rule.details)
      ..writeln('Ocorre em: ${rule.occurs}.')
      ..writeln(
        'Pontos de jornada: +$journeyPoints para transpor; sem pontos, o '
        'dia de viagem acaba aqui.',
      );
    if (rule.countermeasures.isNotEmpty) {
      details.writeln('Contramedidas: ${rule.countermeasures}');
    }
    if (unfoldings.isNotEmpty) {
      details.writeln('Desdobramentos: ${unfoldings.join('; ')}');
    }
    return NaturalDanger(
      type: type,
      description: type.description,
      details: details.toString().trim(),
      effects: effects,
      journeyPoints: journeyPoints,
      unfoldings: unfoldings,
      countermeasures: rule.countermeasures,
      occurs: rule.occurs,
    );
  }
}
