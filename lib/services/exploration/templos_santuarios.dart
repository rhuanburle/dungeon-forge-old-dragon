import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';
import 'castelos_fortes.dart';
import 'guardioes.dart';

/// Templos e santuários (Tabelas 4.33 a 4.37, Guia Ermos p. 70-72).
class GeradorDeTemplos {
  GeradorDeTemplos(this._dados, this._castelos, this._guardioes);

  final DiceRoller _dados;
  final GeradorDeCastelos _castelos;
  final GeradorDeGuardioes _guardioes;

  /// Gera templo ou santuário (Tabelas 4.33 a 4.37, Guia Ermos p. 70-72).
  /// Um 1d6 por coluna, como manda o livro.
  TempleSanctuary generateTempleSanctuary() => generateTempleSanctuaryWithRolls(
    typeRoll: _dados.rollDice(1, 6),
    sizeRoll: _dados.rollDice(1, 6),
    ageRoll: _dados.rollDice(1, 6),
    conditionRoll: _dados.rollDice(1, 6),
    materialRoll: _dados.rollDice(1, 6),
    deityRoll: _dados.rollDice(1, 6),
    objectRoll: _dados.rollDice(1, 6),
    occupantsRoll: _dados.rollDice(1, 6),
    followersRoll: _dados.rollDice(1, 6),
    leadershipRoll: _dados.rollDice(1, 6),
  );

  /// Versão determinística de [generateTempleSanctuary]. Colunas que
  /// dependem de "…" (Caos, Itens Sagrados, Local Sagrado, Deuses Antigos)
  /// rolam à parte.
  TempleSanctuary generateTempleSanctuaryWithRolls({
    required int typeRoll,
    required int sizeRoll,
    required int ageRoll,
    required int conditionRoll,
    required int materialRoll,
    required int deityRoll,
    required int objectRoll,
    required int occupantsRoll,
    required int followersRoll,
    required int leadershipRoll,
  }) {
    final type = _getTempleSanctuaryType(typeRoll);
    final size = _templeSize(sizeRoll);
    final feminine = type == TempleSanctuaryType.pyramid;
    final age = _castelos.getCastleFortAge(ageRoll, feminine: feminine);
    final condition = _castelos.getCastleFortCondition(
      conditionRoll,
      feminine: feminine,
    );
    final material = _templeMaterials[linhaDoD6(materialRoll)];
    final deity = _getTempleDeity(deityRoll);
    final worship = _getTempleWorshipObject(objectRoll);
    final occupation = _getTempleOccupation(
      occupantsRoll,
      followersRoll,
      leadershipRoll,
    );

    return TempleSanctuary(
      type: type,
      description:
          '${type.description} de $size, '
          '${_dedication(type, deity.split('\n').first)}',
      details:
          '''
Detalhes do Templo/Santuário:
• Tipo: ${type.description}
• Tamanho: $size
• Idade: $age
• Condição: $condition
• Material: $material
• Divindade: $deity
• Objeto de adoração: $worship
$occupation

Tabelas Utilizadas:
• Tabela 4.33: Templos e Santuários
• Tabela 4.34: Aspectos Religiosos
• Tabela 4.35: Ocupação
${deityRoll == 6 ? '• Tabelas 4.36 e 4.37: Deuses Antigos\n' : ''}''',
      deity: deity,
      occupants: occupation,
    );
  }

  /// 4.33, coluna Tamanho (Guia Ermos p. 70), com os dados rolados.
  String _templeSize(int roll) {
    String floors(int n) => quantidade(n, 'andar', 'andares');
    String under(int n) => quantidade(n, 'subterrâneo', 'subterrâneos');
    return switch (roll) {
      1 => floors(1),
      2 => floors(2),
      3 => floors(_dados.rollDice(1, 4)),
      4 => '${floors(1)} e ${under(1)}',
      5 => '${floors(2)} e ${under(2)}',
      _ =>
        '${floors(_dados.rollDice(1, 4))} e '
            '${under(_dados.rollDice(1, 4))}',
    };
  }

  /// "Dedicado à Lei", "Dedicada ao Tempo", "Dedicado a Orcus, do Caos".
  String _dedication(TempleSanctuaryType type, String deity) {
    final word = type == TempleSanctuaryType.pyramid ? 'Dedicada' : 'Dedicado';
    final to = switch (deity) {
      'Lei' => 'à Lei',
      'Natureza' => 'à Natureza',
      'Tempo' => 'ao Tempo',
      _ => 'a $deity',
    };
    return '$word $to';
  }

  /// Frase de dedicação de um templo já gerado.
  String templeDedication(TempleSanctuary temple) =>
      _dedication(temple.type, temple.deity.split('\n').first);

  /// 4.33, coluna Material.
  static const _templeMaterials = [
    'Terra ou lama',
    'Madeira',
    'Granito',
    'Mármore',
    'Metal desconhecido',
    'Ouro',
  ];

  /// 4.34, colunas Divindade e Caos (Guia Ermos p. 70).
  String _getTempleDeity(int roll) {
    switch (roll) {
      case 1:
      case 2:
        return 'Lei';
      case 3:
        return 'Natureza';
      case 4:
        return 'Tempo';
      case 5:
        const chaos = [
          'Orcus',
          'Orcus',
          'Arak-Takna',
          'Arak-Takna',
          'Demogorgon',
          'Demogorgon',
        ];
        return '${chaos[linhaDoD6(_dados.rollDice(1, 6))]}, do Caos';
      default:
        final ancient = _generateAncientDeity();
        final name = RegExp(
          r'^Nome: (.+)$',
          multiLine: true,
        ).firstMatch(ancient)!.group(1)!;
        return '$name, um deus antigo\n$ancient';
    }
  }

  /// 4.34, colunas Objeto, Itens Sagrados e Local Sagrado.
  String _getTempleWorshipObject(int roll) {
    const items = [
      'Relíquia religiosa',
      'Uma arma',
      'Uma armadura',
      'Escrituras sacras',
      'Fonte de águas mágicas',
      'Item mágico',
    ];
    const places = [
      'Onde a divindade se materializou',
      'Onde a divindade venceu',
      'Onde a divindade realizou milagre',
      'Local de observação astrológica',
      'Onde a divindade ascendeu',
      'Onde a divindade foi derrotada',
    ];
    switch (roll) {
      case 1:
      case 2:
        return 'Itens sagrados: ${items[linhaDoD6(_dados.rollDice(1, 6))]}';
      case 3:
        return 'Mártir ou santos sepultados';
      case 4:
        return 'Criatura mística aprisionada';
      case 5:
        return 'Local sagrado: ${places[linhaDoD6(_dados.rollDice(1, 6))]}';
      default:
        return 'Centro de sacrifícios';
    }
  }

  /// 4.35 (Guia Ermos p. 71). "Templos e Santuários Abandonados não possuem
  /// Seguidores nem Liderança"; Guardiões vêm da A1.1.
  String _getTempleOccupation(
    int occupantsRoll,
    int followersRoll,
    int leadershipRoll,
  ) {
    if (occupantsRoll <= 3) {
      final withGuardian = occupantsRoll >= 2;
      final guardian = withGuardian
          ? '\n• Guardião: ${_guardioes.guaranteedGuardianText()}'
          : '';
      return '• Ocupantes: ${withGuardian ? 'Abandonado com guardião' : 'Abandonado'}\n'
          '• Seguidores: Nenhum\n'
          '• Liderança: Nenhuma$guardian';
    }
    const followersDice = [1, 2, 3, 5, 7, 10];
    final followers =
        _dados.rollDice(followersDice[linhaDoD6(followersRoll)], 6) * 10;
    final leadership = switch (leadershipRoll) {
      1 => 'Não há',
      2 => 'Clérigo de nível ${2 + _dados.rollDice(1, 4)}',
      3 => 'Clérigo de nível ${4 + _dados.rollDice(1, 6)}',
      4 => 'Clérigo de nível ${5 + _dados.rollDice(1, 6)}',
      5 => 'Clérigo de nível ${10 + _dados.rollDice(2, 6)}',
      _ =>
        'O guardião do templo\n• Guardião: ${_guardioes.guaranteedGuardianText()}',
    };
    return '• Ocupantes: Religiosos\n'
        '• Seguidores: $followers\n'
        '• Liderança: $leadership';
  }

  TempleSanctuaryType _getTempleSanctuaryType(int roll) {
    switch (roll) {
      case 1:
        return TempleSanctuaryType.ziggurat;
      case 2:
        return TempleSanctuaryType.pyramid;
      case 3:
        return TempleSanctuaryType.obelisk;
      case 4:
        return TempleSanctuaryType.temple;
      case 5:
        return TempleSanctuaryType.sanctuary;
      case 6:
        return TempleSanctuaryType.altar;
      default:
        return TempleSanctuaryType.ziggurat;
    }
  }

  /// Tabela 4.36 (Guia Ermos p. 71): alinhamento com 1 ou 2 aspectos,
  /// aparência ("Animal…" detalhado na coluna seguinte) e descrição.
  String _generateAncientDeity() {
    final alignmentRoll = _dados.rollDice(1, 6);
    final appearance = _getAncientDeityAppearance(
      _dados.rollDice(1, 6),
      _dados.rollDice(1, 6),
    );
    final description = _getAncientDeityDescription(_dados.rollDice(1, 6));
    final name = _generateAncientDeityName();
    final aspects = _getAncientDeityAspectsForAlignment(alignmentRoll);
    return 'Nome: $name\n'
        'Alinhamento: ${_getAncientDeityAlignment(alignmentRoll)}\n'
        'Aspectos: ${aspects.join(', ')}\n'
        'Aparência: $appearance\n'
        'Descrição: $description';
  }

  String _getAncientDeityAlignment(int roll) {
    const alignments = [
      'Ordem (1 aspecto)',
      'Ordem (2 aspectos)',
      'Neutro (1 aspecto)',
      'Neutro (2 aspectos)',
      'Caos (1 aspecto)',
      'Caos (2 aspectos)',
    ];
    return alignments[linhaDoD6(roll)];
  }

  static const _deityAspectColumns = {
    'Ordem': [
      'Fertilidade',
      'Colheita',
      'Morte',
      'Misericórdia',
      'Conhecimento',
    ],
    'Neutro': ['Magia', 'Música', 'Morte', 'Sexo', 'Sorte'],
    'Caos': ['Incêndio', 'Tempestade', 'Morte', 'Peste', 'Dor'],
  };

  /// Linha 6 de cada coluna: Ordem → "Jogue na coluna Neutra",
  /// Neutro → "Jogue na coluna Caos", Caos → "Jogue na coluna Ordem".
  static const _deityAspectRedirect = {
    'Ordem': 'Neutro',
    'Neutro': 'Caos',
    'Caos': 'Ordem',
  };

  /// Um aspecto na coluna [column] com a rolagem [roll]; um 6 segue para a
  /// coluna indicada e rola de novo.
  String getAncientDeityAspect(String column, int roll) {
    var current = column;
    var r = roll;
    for (var i = 0; i < 10 && r == 6; i++) {
      current = _deityAspectRedirect[current]!;
      r = _dados.rollDice(1, 6);
    }
    if (r == 6) r = _dados.rollDice(1, 5);
    return _deityAspectColumns[current]![r - 1];
  }

  List<String> _getAncientDeityAspectsForAlignment(int alignmentRoll) {
    final column = alignmentRoll <= 2
        ? 'Ordem'
        : (alignmentRoll <= 4 ? 'Neutro' : 'Caos');
    final count = alignmentRoll.isEven ? 2 : 1;
    final aspects = <String>[];
    for (var i = 0; i < 20 && aspects.length < count; i++) {
      final aspect = getAncientDeityAspect(column, _dados.rollDice(1, 6));
      if (!aspects.contains(aspect)) aspects.add(aspect);
    }
    return aspects;
  }

  String _getAncientDeityAppearance(int appearanceRoll, int animalRoll) {
    switch (appearanceRoll) {
      case 1:
        final animal = _getAncientDeityAnimal(animalRoll);
        return 'Animal ($animal)';
      case 2:
        return 'Cogumelo';
      case 3:
        return 'Olho';
      case 4:
        return 'Árvore';
      case 5:
        return 'Homem Velho';
      case 6:
        return 'Dragão';
      default:
        return 'Animal (Sapo)';
    }
  }

  String _getAncientDeityAnimal(int roll) {
    switch (roll) {
      case 1:
        return 'Sapo';
      case 2:
        return 'Cobra';
      case 3:
        return 'Polvo';
      case 4:
        return 'Porco';
      case 5:
        return 'Macaco';
      case 6:
        return 'Rato';
      default:
        return 'Sapo';
    }
  }

  String _getAncientDeityDescription(int roll) {
    switch (roll) {
      case 1:
        return 'Gigante';
      case 2:
        return 'Espinhoso';
      case 3:
        return 'Ferido';
      case 4:
        return 'Metálico';
      case 5:
        return 'Adormecido';
      case 6:
        return 'Rochoso';
      default:
        return 'Gigante';
    }
  }

  // Tabela 4.37 - Nomes de Deuses Antigos
  String _generateAncientDeityName() {
    final formatRoll = _dados.rollDice(1, 6);
    final aRoll = _dados.rollDice(1, 6);
    final bRoll = _dados.rollDice(1, 6);
    final cRoll = _dados.rollDice(1, 6);

    final a = _getAncientDeityNamePart(aRoll);
    final b = _getAncientDeityNamePartB(bRoll);
    final c = _getAncientDeityNamePartC(cRoll);

    final caps = switch (formatRoll) {
      2 => b + c,
      3 => c + a,
      4 => a + b + c,
      5 => b + c + a,
      6 => c + a + b,
      _ => a + b,
    };
    // A tabela traz as sílabas em maiúsculas; o nome sai como nome próprio.
    return caps[0] + caps.substring(1).toLowerCase();
  }

  String _getAncientDeityNamePart(int roll) {
    switch (roll) {
      case 1:
        return 'ASH';
      case 2:
        return 'BET';
      case 3:
        return 'CHO';
      case 4:
        return 'DUK';
      case 5:
        return 'GAR';
      case 6:
        return 'MAN';
      default:
        return 'ASH';
    }
  }

  String _getAncientDeityNamePartB(int roll) {
    switch (roll) {
      case 1:
        return 'HUN';
      case 2:
        return 'KAN';
      case 3:
        return 'ISH';
      case 4:
        return 'MAR';
      case 5:
        return 'TUS';
      case 6:
        return 'TER';
      default:
        return 'HUN';
    }
  }

  String _getAncientDeityNamePartC(int roll) {
    switch (roll) {
      case 1:
        return 'NOR';
      case 2:
        return 'PUK';
      case 3:
        return 'NES';
      case 4:
        return 'XAR';
      case 5:
        return 'KUN';
      case 6:
        return 'SAT';
      default:
        return 'NOR';
    }
  }
}
