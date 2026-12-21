import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';

/// Castelos e fortes (Tabelas 4.30 a 4.32, Guia Ermos p. 67-68).
class GeradorDeCastelos {
  GeradorDeCastelos(this._dados);

  final DiceRoller _dados;

  /// Gera castelo ou forte (Tabelas 4.30, 4.31 e 4.32, Guia Ermos p. 67-68).
  /// O terreno do Hex escolhe a coluna da 4.32 ("Outros ocupantes").
  CastleFort generateCastleFort({required HexTerrain terrain}) =>
      generateCastleFortWithRolls(
        terrain: terrain,
        typeRoll: _dados.rollDice(1, 6),
        columnRoll: _dados.rollDice(1, 6),
        ageRoll: _dados.rollDice(1, 6),
        conditionRoll: _dados.rollDice(1, 6),
        occupantsRoll: _dados.rollDice(1, 6),
        lordRoll: _dados.rollDice(1, 6),
        garrisonRoll: _dados.rollDice(1, 6),
        specialRoll: _dados.rollDice(1, 6),
        otherOccupantsRoll: _dados.rollDice(1, 6),
      );

  /// Versão determinística de [generateCastleFort]: um 1d6 para o tipo, um
  /// na coluna do tipo (4.30) e um por coluna da 4.31.
  CastleFort generateCastleFortWithRolls({
    required HexTerrain terrain,
    required int typeRoll,
    required int columnRoll,
    required int ageRoll,
    required int conditionRoll,
    required int occupantsRoll,
    required int lordRoll,
    required int garrisonRoll,
    required int specialRoll,
    int otherOccupantsRoll = 1,
  }) {
    final type = _getCastleFortType(typeRoll);
    final cell = _castleColumns[type]![linhaDoD6(columnRoll)];
    final size = trocarFormulas(cell.$1, _dados);
    final defenses = _pluralBalestra(trocarFormulas(cell.$2, _dados));
    // Paliçada e Torre são femininas: "Construída", "Bem conservada".
    final feminine =
        type == CastleFortType.palisade || type == CastleFortType.tower;

    final abandoned = occupantsRoll == 1;
    final occupants = occupantsRoll == 6
        ? _getOtherOccupantsByTerrain(terrain, otherOccupantsRoll)
        : (abandoned ? 'Abandonado' : 'Humanos');
    // Castelo abandonado não tem Lorde nem Guarnição (p. 68).
    final lord = abandoned ? 'Nenhum' : _getCastleFortLord(lordRoll);
    final garrison = abandoned
        ? 'Nenhuma'
        : _getCastleFortGarrison(garrisonRoll);
    final age = getCastleFortAge(ageRoll, feminine: feminine);
    final condition = getCastleFortCondition(conditionRoll, feminine: feminine);
    final special = _getCastleFortSpecial(specialRoll, feminine: feminine);
    final rumors = _getCastleFortRumors(typeRoll);

    return CastleFort(
      type: type,
      description:
          'Tipo: ${type.description}'
          '${size.isEmpty ? '' : '\nTamanho: $size'}'
          '${defenses.isEmpty ? '' : '\nDefesas: $defenses'}',
      details:
          '''
Detalhes do Castelo/Forte:
• Tipo: ${type.description}
${size.isEmpty ? '' : '• Tamanho: $size\n'}${defenses.isEmpty ? '' : '• Defesas: $defenses\n'}• Ocupantes: $occupants
• Idade: $age
• Condições: $condition
• Lorde: $lord
• Guarnição: $garrison
• Especial: $special
• Rumores: $rumors

Tabelas Utilizadas:
• Tabela 4.30: Castelos e Fortes
• Tabela 4.31: Detalhando Castelos e Fortes
${occupantsRoll == 6 ? '• Tabela 4.32: Outros Ocupantes (${terrain.description})\n' : ''}''',
      size: size,
      defenses: defenses,
      occupants: occupants,
      age: age,
      condition: condition,
      lord: lord,
      garrison: garrison,
      special: special,
      rumors: rumors,
    );
  }

  /// Tabela 4.30: colunas Paliçada, Torre, Forte e Castelo Grande
  /// (tamanho, defesas). Guia Ermos p. 67. A Torre só dá andares e o Forte
  /// só dá defesas; o vazio fica de fora da ficha.
  static const Map<CastleFortType, List<(String, String)>> _castleColumns = {
    CastleFortType.palisade: [
      ('Pequena', 'Sem torres'),
      ('Pequena', '1 torre'),
      ('Pequena', '2 torres'),
      ('Média', '3 torres'),
      ('Grande', '4 torres'),
      ('Grande', '4 torres, 1 fosso'),
    ],
    CastleFortType.tower: [
      ('2 andares', ''),
      ('3 andares', ''),
      ('4 andares', ''),
      ('5 andares', ''),
      ('1d6+3 andares', ''),
      ('1d10+3 andares', ''),
    ],
    CastleFortType.fort: [
      ('', '1 torre'),
      ('', '2 torres'),
      ('', '2 torres, 1 balestra'),
      ('', '3 torres, 1 balestra, 1 fosso'),
      ('', '4 torres, 1d3+1 balestra, 1 fosso, 1 muralha'),
      ('', '4 torres, 1d3+1 balestra, 1 fosso, 1 muralha, 1 cidadela'),
    ],
    CastleFortType.castle: [
      (
        'Grande',
        '4 torres, 1d4+1 balestra, 1 fosso, 1 muralha, 1 barbicão, 1 cidadela',
      ),
      (
        'Grande',
        '6 torres, 1d4+1 balestra, 1 fosso, 1 muralha, 1 barbicão, 1 cidadela',
      ),
      (
        'Grande',
        '8 torres, 1d4+1 balestra, 1 fosso, 1 ponte levadiça, 1 muralha, 1 barbicão, 1 cidadela',
      ),
      (
        'Grande',
        '10 torres, 1d4+1 balestra, 1 fosso, 1 ponte levadiça, 1 muralha, 1 barbicão, 1 cidadela',
      ),
      (
        'Grande',
        '10 torres, 1d4+1 balestra, 1 fosso, 1 ponte levadiça, 2 muralhas, 1 barbicão, 1 cidadela',
      ),
      (
        'Grande',
        '12 torres, 1d4+1 balestra, 1 fosso, 1 ponte levadiça, 2 muralhas, 2 barbicões, 1 cidadela',
      ),
    ],
  };

  /// "3 balestra" da 4.30 vira "3 balestras".
  String _pluralBalestra(String text) => text.replaceAllMapped(
    RegExp(r'(\d+) balestra\b'),
    (m) => m[1] == '1' ? '1 balestra' : '${m[1]} balestras',
  );

  /// Tabela 4.32 (Guia Ermos p. 68): uma coluna por terreno.
  static const Map<HexTerrain, List<String>> _otherOccupantsTable = {
    HexTerrain.plain: [
      'Humanos',
      'Elfos',
      'Sibilantes',
      'Gnoll',
      'Hobgoblin',
      'Kawamung',
    ],
    HexTerrain.forest: [
      'Humanos',
      'Elfos',
      'Sibilantes',
      'Gnoll',
      'Hobgoblin',
      'Kawamung',
    ],
    HexTerrain.hill: [
      'Humanos',
      'Anões',
      'Ogro',
      'Orc',
      'Kawamung',
      'Trogloditas',
    ],
    HexTerrain.mountain: [
      'Humanos',
      'Anões',
      'Ogro',
      'Orc',
      'Kawamung',
      'Trogloditas',
    ],
    HexTerrain.swamp: [
      'Humanos',
      'Elfos',
      'Goblin',
      'Hobgoblin',
      'Sibilantes',
      'Homem Lagarto',
    ],
    HexTerrain.desert: [
      'Humanos',
      'Goblin',
      'Orc',
      'Drakold',
      'Kawamung',
      'Sibilantes',
    ],
    HexTerrain.glacier: [
      'Humanos',
      'Anões',
      'Orc',
      'Goblin',
      'Ogro',
      'Hobgoblin',
    ],
    HexTerrain.ocean: [
      'Humanos',
      'Orc',
      'Hobgoblin',
      'Goblin',
      'Homem Lagarto',
      'Sahuagin',
    ],
  };

  String _getOtherOccupantsByTerrain(HexTerrain terrain, int roll) =>
      _otherOccupantsTable[terrain]![linhaDoD6(roll)];

  CastleFortType _getCastleFortType(int roll) =>
      linhaDaTabela(_castleFortTypeTable, roll);

  static const _castleFortTypeTable = <CastleFortType>[
    CastleFortType.palisade,
    CastleFortType.tower,
    CastleFortType.tower,
    CastleFortType.fort,
    CastleFortType.fort,
    CastleFortType.castle,
  ];

  /// Coluna Idade da 4.31 e da 4.33 (Guia Ermos p. 68 e 70).
  String getCastleFortAge(int roll, {bool feminine = false}) {
    final built = feminine ? 'Construída' : 'Construído';
    switch (roll) {
      case 1:
        return 'Obra terminará em '
            '${quantidade(_dados.rollDice(1, 6), 'ano', 'anos')}';
      case 2:
        return '$built há ${_dados.rollDice(1, 10) + 5} anos';
      case 3:
        return '$built há ${_dados.rollDice(1, 4) + 1} décadas';
      case 4:
        return '$built há '
            '${quantidade(_dados.rollDice(1, 4), 'século', 'séculos')}';
      case 5:
        return '$built há ${_dados.rollDice(1, 6) + 4} séculos';
      case 6:
        return '$built em eras ancestrais';
      default:
        throw foraDaTabela(roll, 6);
    }
  }

  /// Coluna Condições da 4.31 e Condição da 4.33.
  String getCastleFortCondition(int roll, {bool feminine = false}) {
    switch (roll) {
      case 1:
      case 2:
        return 'Perfeito estado de conservação';
      case 3:
        return feminine ? 'Bem conservada' : 'Bem conservado';
      case 4:
        return 'Decadente, mas ainda de pé';
      case 5:
        return 'Pode ruir a qualquer momento';
      case 6:
        return 'Em ruínas';
      default:
        throw foraDaTabela(roll, 6);
    }
  }

  /// Coluna Lorde do Castelo da 4.31, com o nível já rolado.
  String _getCastleFortLord(int roll) {
    switch (roll) {
      case 1:
        return 'Humano nobre';
      case 2:
        return 'Ladrão de nível ${_dados.rollDice(1, 4) + 10}';
      case 3:
        return 'Guerreiro de nível ${_dados.rollDice(1, 6) + 10}';
      case 4:
        return 'Guerreiro de nível ${_dados.rollDice(1, 10) + 10}';
      case 5:
        return 'Clérigo de nível ${_dados.rollDice(1, 4) + 10}';
      case 6:
        return 'Mago de nível ${_dados.rollDice(1, 4) + 10}';
      default:
        throw foraDaTabela(roll, 6);
    }
  }

  String _getCastleFortGarrison(int roll) {
    switch (roll) {
      case 1:
        final count = _dados.rollDice(1, 6) * 10;
        return '$count soldados';
      case 2:
        final count = _dados.rollDice(2, 6) * 10;
        return '$count soldados';
      case 3:
        final count = _dados.rollDice(3, 6) * 10;
        return '$count soldados';
      case 4:
        final count = _dados.rollDice(5, 6) * 10;
        return '$count soldados';
      case 5:
        final count = _dados.rollDice(7, 6) * 10;
        return '$count soldados';
      case 6:
        final count = _dados.rollDice(10, 6) * 10;
        return '$count soldados';
      default:
        throw foraDaTabela(roll, 6);
    }
  }

  /// Coluna Especial da 4.31 (Guia Ermos p. 68).
  String _getCastleFortSpecial(int roll, {bool feminine = false}) {
    switch (roll) {
      case 1:
        return 'Nenhum';
      case 2:
        return 'Está sob cerco';
      case 3:
        return 'Local religioso sagrado';
      case 4:
        return 'Aprisiona portal ancestral';
      case 5:
        return 'Assombrado pelo lorde construtor';
      case 6:
        // "Construído sobre masmorra de 1d4-1 andares": 0 andares é não ter
        // masmorra nenhuma.
        final floors = _dados.rollDice(1, 4) - 1;
        if (floors == 0) return 'Sem masmorra por baixo';
        return '${feminine ? 'Construída' : 'Construído'} sobre uma masmorra '
            'de ${quantidade(floors, 'andar', 'andares')}';
      default:
        throw foraDaTabela(roll, 6);
    }
  }

  /// Rumores da coluna Tipo da 4.30 (Guia Ermos p. 67). "Rumores Falsos:
  /// transforme metade dos rumores obtidos em rumores falsos."
  String _getCastleFortRumors(int roll) {
    final n = switch (roll) {
      1 || 2 => 0,
      3 => _dados.rollDice(1, 3),
      4 || 5 => _dados.rollDice(1, 3) + 1,
      6 => _dados.rollDice(1, 4) + 1,
      _ => throw foraDaTabela(roll, 6),
    };
    return n == 0 ? 'Nenhum' : quantidade(n, 'rumor', 'rumores');
  }
}
