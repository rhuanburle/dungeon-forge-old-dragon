import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';

/// Civilização (Tabelas 4.39 a 4.42, Guia Ermos p. 73-75).
class GeradorDeCivilizacoes {
  GeradorDeCivilizacoes(this._dados);

  final DiceRoller _dados;

  /// Gera civilização (Tabelas 4.39 a 4.42, Guia Ermos p. 73-75). Um 1d6
  /// para o tipo e outro na coluna do tipo.
  Civilization generateCivilization() => generateCivilizationWithRolls(
    typeRoll: _dados.rollDice(1, 6),
    columnRoll: _dados.rollDice(1, 6),
  );

  /// Versão determinística: [typeRoll] na coluna Tipo da 4.39 e [columnRoll]
  /// na coluna do tipo sorteado. As tabelas 4.40 a 4.42 rolam à parte.
  Civilization generateCivilizationWithRolls({
    required int typeRoll,
    required int columnRoll,
  }) {
    final type = _getCivilizationType(typeRoll);
    SettlementType? settlementType;
    String? settlementDetail;
    String population;
    var isPovoado = true;

    if (type == CivilizationType.settlement) {
      settlementType = _getSettlementType(columnRoll);
      settlementDetail = _getSettlementDetailWithRoll(
        settlementType,
        _dados.rollDice(1, 6),
      );
      isPovoado = settlementType == SettlementType.settlement;
      population = isPovoado
          ? '${_dados.rollDice(1, 10) * 10} habitantes'
          : 'Não se aplica';
    } else {
      population = _getCivilizationPopulationWithRoll(type, columnRoll);
    }

    final name = settlementType == null
        ? type.description
        : '${type.description}: ${settlementType.description}';
    final description =
        'Tipo: $name${isPovoado ? '\nPopulação: $population' : ''}';

    if (!isPovoado) {
      // 4.41 e 4.42 detalham povoados; os demais assentamentos param na 4.40.
      return Civilization(
        type: type,
        description: description,
        details:
            '''
Detalhes da Civilização:
• Tipo: $name
• Detalhe: $settlementDetail

Tabelas Utilizadas:
• Tabela 4.39: Civilização
• Tabela 4.40: Assentamentos
''',
        population: population,
        government: 'Não se aplica',
        characteristics: '',
        attitudeAndThemes: '',
        settlementType: settlementType,
        settlementDetail: settlementDetail,
      );
    }

    final tech = _getTechLevel(_dados.rollDice(1, 6));
    final appearance = _getAppearance(_dados.rollDice(1, 6));
    final alignment = _getAlignment(_dados.rollDice(1, 6));
    final ruler = _getRulerWithLevel(_dados.rollDice(1, 6));
    final race = _getDominantRace(_dados.rollDice(1, 6));
    final government = '$alignment - $ruler';
    final attitude = _getAttitude(_dados.rollDice(1, 6));
    final bigPlace =
        type == CivilizationType.city || type == CivilizationType.metropolis;
    final theme = bigPlace
        ? _getTemaCidade(_dados.rollDice(1, 6))
        : _getTemaPovoado(_dados.rollDice(1, 6));

    final characteristics =
        '''
Características da Civilização:
• Nível Tecnológico: $tech
• Aparência: $appearance
• Alinhamento do Governo: $alignment
• Governante: $ruler
• Raça Dominante: $race

Tabela 4.41: Detalhando Povoados
''';
    final attitudeAndThemes =
        '''
Atitude e Tema:
• Atitude com Visitantes: $attitude
• Tema Central: $theme

Tabela 4.42: Atitude com os Visitantes e Temas Centrais
''';
    return Civilization(
      type: type,
      description: description,
      details:
          '''
Detalhes da Civilização:
• Tipo: $name
• População: $population
• Nível Tecnológico: $tech
• Aparência: $appearance
• Alinhamento do Governo: $alignment
• Governante: $ruler
• Raça Dominante: $race
• Atitude com Visitantes: $attitude
• Tema Central: $theme

Tabelas Utilizadas:
• Tabela 4.39: Civilização
${settlementType == null ? '' : '• Tabela 4.40: Assentamentos\n'}• Tabela 4.41: Detalhando Povoados
• Tabela 4.42: Atitude com os Visitantes e Temas Centrais
''',
      population: population,
      government: government,
      characteristics: characteristics,
      attitudeAndThemes: attitudeAndThemes,
      settlementType: settlementType,
      settlementDetail: settlementDetail,
    );
  }

  /// Gera assentamento (Tabela 4.40, Guia Ermos p. 74).
  Settlement generateSettlement() {
    final type = _getSettlementType(_dados.rollDice(1, 6));
    return Settlement(
      type: type,
      description: type.description,
      details: _getSettlementDetailWithRoll(type, _dados.rollDice(1, 6)),
    );
  }

  CivilizationType _getCivilizationType(int roll) {
    switch (roll) {
      case 1:
        return CivilizationType.settlement;
      case 2:
        return CivilizationType.settlement;
      case 3:
        return CivilizationType.village;
      case 4:
        return CivilizationType.town;
      case 5:
        return CivilizationType.city;
      case 6:
        return CivilizationType.metropolis;
      default:
        return CivilizationType.settlement;
    }
  }

  SettlementType _getSettlementType(int roll) {
    switch (roll) {
      case 1:
        return SettlementType.extractionMines;
      case 2:
        return SettlementType.commercialOutpost;
      case 3:
        return SettlementType.ruralProperty;
      case 4:
        return SettlementType.educationalInstitutions;
      case 5:
        return SettlementType.tavernAndInn;
      case 6:
        return SettlementType.settlement;
      default:
        return SettlementType.extractionMines;
    }
  }

  /// Colunas Aldeia, Vila, Cidade e Metrópole da 4.39 (Guia Ermos p. 73).
  String _getCivilizationPopulationWithRoll(CivilizationType type, int roll) {
    final r = roll.clamp(1, 6);
    switch (type) {
      case CivilizationType.village:
        return '${150 + 50 * r} habitantes';
      case CivilizationType.town:
        return '${milhar(400 + 100 * r)} habitantes';
      case CivilizationType.city:
        final thousands = r == 6 ? 6 + _dados.rollDice(1, 4) : r + 1;
        return '${milhar(thousands * 1000)} habitantes';
      case CivilizationType.metropolis:
        final tenThousands = r == 6 ? 6 + _dados.rollDice(1, 4) : r;
        return '${milhar(tenThousands * 10000)} habitantes';
      case CivilizationType.settlement:
        return '${_dados.rollDice(1, 10) * 10} habitantes';
    }
  }

  /// Tabela 4.40 (Guia Ermos p. 74).
  String _getSettlementDetailWithRoll(SettlementType type, int roll) {
    const columns = {
      SettlementType.extractionMines: [
        'Minas de argila',
        'Minas de pedras',
        'Minas de ferro',
        'Minas de cobre',
        'Minas de ouro',
        'Minas de gemas',
      ],
      SettlementType.commercialOutpost: [
        'Caravançará',
        'Depósito de madeira',
        'Depósito de minérios',
        'Depósito de alimentos',
        'Depósito de itens gerais',
        'Depósito de armas e armaduras',
      ],
      SettlementType.ruralProperty: [
        'Fazenda de gado',
        'Fazenda de porcos',
        'Granja de aves',
        'Fazenda de plantação de cereais',
        'Fazenda de plantação de frutas e vegetais',
        'Moinho de vento para grãos',
      ],
      SettlementType.educationalInstitutions: [
        'Escola técnica de artesãos',
        'Escola de guerra para guerreiros',
        'Escola religiosa para iniciados',
        'Escola de magia para aprendizes',
        'Escola para nobres',
        'Universidade geral',
      ],
      SettlementType.tavernAndInn: [
        'Taverna rústica (preços em 50%)',
        'Taverna rústica (preços em 50%)',
        'Taverna padrão (preços normais)',
        'Taverna padrão (preços normais)',
        'Taverna padrão (preços normais)',
        'Taverna luxuosa (preços x 2)',
      ],
    };
    if (type == SettlementType.settlement) return 'Povoado';
    return columns[type]![linhaDoD6(roll)];
  }

  /// Coluna Governante da 4.41, com o nível já rolado.
  String _getRulerWithLevel(int roll) {
    switch (roll) {
      case 1:
        return 'Nobre local';
      case 2:
        return 'Político plebeu local';
      case 3:
        return 'Ladrão de nível ${_dados.rollDice(1, 4) + 10}';
      case 4:
        return 'Guerreiro de nível ${_dados.rollDice(1, 6) + 10}';
      case 5:
        return 'Clérigo de nível ${_dados.rollDice(1, 4) + 10}';
      default:
        return 'Mago de nível ${_dados.rollDice(1, 4) + 10}';
    }
  }

  /// Colunas Raça Dominante e Especial da 4.41: 1-5 Humano, 6 Especial….
  String _getDominantRace(int roll) {
    if (roll <= 5) return 'Humano';
    return _getSpecialRace(_dados.rollDice(1, 6));
  }

  static const _specialRaces = ['Anões', 'Elfos', 'Halflings', 'Gnomos'];

  /// Coluna Especial. "Ignore os resultados 5 ou 6 quando jogar para
  /// determinar as raças especiais de um resultado Multirracial" (p. 74).
  String _getSpecialRace(int roll) {
    String pureRace() => _specialRaces[_dados.rollDice(1, 4) - 1];
    switch (roll) {
      case 5:
        return 'Multirracial (Humanos e ${pureRace()})';
      case 6:
        // "jogue 2 vezes em Especial": duas raças diferentes.
        final first = pureRace();
        var second = pureRace();
        while (second == first) {
          second = pureRace();
        }
        return 'Multirracial ($first e $second)';
      default:
        return _specialRaces[linhaDoD6(roll)];
    }
  }

  String _getTechLevel(int roll) {
    switch (roll) {
      case 1:
        return 'Tribal/Selvagem';
      case 2:
        return 'Era do bronze';
      case 3:
      case 4:
      case 5:
        return 'Medieval';
      case 6:
        return 'Renascimento';
      default:
        return 'Medieval';
    }
  }

  String _getAppearance(int roll) {
    switch (roll) {
      case 1:
        return 'Cabanas de palha';
      case 2:
        return 'Cabanas de barro';
      case 3:
        return 'Casas rústicas de madeira';
      case 4:
        return 'Casas rústicas de pedra';
      case 5:
      case 6:
        return 'Casas de madeira e pedra';
      default:
        return 'Casas rústicas de madeira';
    }
  }

  String _getAlignment(int roll) {
    switch (roll) {
      case 1:
      case 2:
        return 'Ordeiro';
      case 3:
      case 4:
        return 'Neutro';
      case 5:
      case 6:
        return 'Caótico';
      default:
        return 'Neutro';
    }
  }

  String _getAttitude(int roll) {
    switch (roll) {
      case 1:
        return 'Extrema curiosidade';
      case 2:
        return 'Hospitalidade sincera';
      case 3:
        return 'Ansiedade para fazer negócios';
      case 4:
        return 'Indiferença total';
      case 5:
        return 'Misteriosa e estranha';
      case 6:
        return 'Hostilidade aberta e total';
      default:
        return 'Indiferença total';
    }
  }

  String _getTemaPovoado(int roll) {
    switch (roll) {
      case 1:
        return 'Pacata, rural e isolada';
      case 2:
        return 'Entreposto comercial rural';
      case 3:
        return 'Sob maldição ou chantagem de inimigos fortes';
      case 4:
        return 'Erguida em torno da torre de um mago';
      case 5:
        return 'Em reconstrução pós-incêndio';
      case 6:
        return 'Sofrendo ataques de monstros';
      default:
        return 'Pacata, rural e isolada';
    }
  }

  String _getTemaCidade(int roll) {
    switch (roll) {
      case 1:
        return 'Sede do governo central';
      case 2:
        return 'Cidade livre com forte apelo comercial';
      case 3:
        return 'Tomada pelas guildas de criminosos';
      case 4:
        return 'Possui o templo principal de uma região';
      case 5:
        return 'Em reconstrução pós-guerra';
      case 6:
        return 'Cercada por inimigos';
      default:
        return 'Sede do governo central';
    }
  }
}
