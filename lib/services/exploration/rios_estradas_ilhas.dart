import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';
import 'guardioes.dart';
import 'ancestral.dart';

/// Rios, estradas e ilhas (Tabelas 4.25 a 4.29, Guia Ermos p. 62-66).
class GeradorDeRiosEstradasIlhas {
  GeradorDeRiosEstradasIlhas(this._dados, this._guardioes, this._ancestrais);

  final DiceRoller _dados;
  final GeradorDeGuardioes _guardioes;
  final GeradorDeAncestrais _ancestrais;

  /// Gera rios, estradas ou ilhas (Tabela 4.25, Guia Ermos p. 62). A coluna
  /// depende do Hex: Oceano, Hex com rio ou outro Hex. Um Hex de Oceano usa
  /// a coluna Oceano mesmo sem [isOcean]; passe [terrain] quando souber.
  RiversRoadsIslands generateRiversRoadsIslands({
    required bool isOcean,
    required bool hasRiver,
    HexTerrain? terrain,
  }) => generateRiversRoadsIslandsWithRolls(
    isOcean: isOcean || terrain == HexTerrain.ocean,
    hasRiver: hasRiver,
    typeRoll: _dados.rollDice(1, 6),
    directionRoll: _dados.rollDice(1, 6),
  );

  /// Versão determinística: [typeRoll] na 4.25 e [directionRoll] na
  /// primeira coluna da 4.26 (rios) ou 4.27 (estradas).
  RiversRoadsIslands generateRiversRoadsIslandsWithRolls({
    required bool isOcean,
    required bool hasRiver,
    required int typeRoll,
    required int directionRoll,
  }) {
    final type = _getRiversRoadsIslandsType(isOcean, hasRiver, typeRoll);
    final direction = type == RiversRoadsIslandsType.island
        ? 'Não se aplica (ilha)'
        : _getRiversRoadsIslandsDirection(directionRoll);
    return RiversRoadsIslands(
      type: type,
      description: _getRiversRoadsIslandsDescription(type),
      details: _getRiversRoadsIslandsDetails(type, direction),
      direction: direction,
    );
  }

  /// Próximo trecho pela coluna Continuação das tabelas 4.26/4.27 (Guia
  /// Ermos p. 63-65). "Especial…" consulta a coluna Especial; resultados que
  /// não encerram o curso pedem nova jogada na Continuação. "Deságua em rio
  /// maior" e "Cruza um rio" trazem o curso do novo rio (coluna Encontrando
  /// Rios). [ended] diz se o rio ou a estrada acabou neste Hex. [roll]
  /// substitui o 1d6 (para testes).
  ({String text, bool ended}) continueCourse(
    RiversRoadsIslandsType type, {
    int Function()? roll,
  }) {
    final d6 = roll ?? () => _dados.rollDice(1, 6);
    final road = type == RiversRoadsIslandsType.road;
    final parts = <String>[];
    for (var i = 0; i < 20; i++) {
      final r = d6();
      if (r != 6) {
        parts.add(road ? _getRoadContinuation(r) : _getRiverContinuation(r));
        return (text: _sentence(parts), ended: false);
      }
      final special = d6();
      if (road) {
        if (special >= 4) {
          parts.add(_getRoadSpecial(special));
          return (text: _sentence(parts), ended: true);
        }
        if (special == 3) {
          final bridge = d6() <= 4 ? 'sem ponte' : 'com ponte';
          final river = _getRiversRoadsIslandsDirection(d6());
          parts.add(
            'Cruza um rio $bridge, que corre do lado '
            '${river.replaceFirst(' para ', ' para o lado ')}',
          );
        } else {
          parts.add(_getRoadSpecial(special));
        }
      } else {
        if (special == 5) {
          parts.add(_getRiverSpecial(special));
          return (text: _sentence(parts), ended: true);
        }
        if (special == 3) {
          // O exemplo do livro (p. 64) joga "Encontrando Rios" para o rio
          // maior, que passa a ser o curso seguido.
          final river = _getRiversRoadsIslandsDirection(d6());
          parts.add(
            'Deságua em um rio maior, que corre do lado '
            '${river.replaceFirst(' para ', ' para o lado ')}',
          );
          return (text: _sentence(parts), ended: false);
        }
        parts.add(_getRiverSpecial(special));
      }
    }
    return (text: _sentence(parts), ended: false);
  }

  /// "Cachoeira, depois curva à esquerda."
  String _sentence(List<String> parts) {
    final text = [
      parts.first,
      for (final p in parts.skip(1))
        'depois ${p[0].toLowerCase()}${p.substring(1)}',
    ].join(', ');
    return '$text.';
  }

  RiversRoadsIslandsType _getRiversRoadsIslandsType(
    bool isOcean,
    bool hasRiver,
    int roll,
  ) {
    if (isOcean) {
      switch (roll) {
        case 1:
          return RiversRoadsIslandsType.road;
        case 2:
          return RiversRoadsIslandsType.river;
        case 3:
        case 4:
        case 5:
        case 6:
          return RiversRoadsIslandsType.island;
        default:
          return RiversRoadsIslandsType.road;
      }
    } else if (hasRiver) {
      switch (roll) {
        case 1:
        case 2:
          return RiversRoadsIslandsType.road;
        case 3:
        case 4:
        case 5:
          return RiversRoadsIslandsType.river;
        case 6:
          return RiversRoadsIslandsType.island;
        default:
          return RiversRoadsIslandsType.road;
      }
    } else {
      switch (roll) {
        case 1:
        case 2:
        case 3:
          return RiversRoadsIslandsType.road;
        case 4:
        case 5:
          return RiversRoadsIslandsType.river;
        case 6:
          return RiversRoadsIslandsType.river;
        default:
          return RiversRoadsIslandsType.road;
      }
    }
  }

  String _getRiversRoadsIslandsDescription(RiversRoadsIslandsType type) {
    // Tabela 4.25 - Rios, Estradas e Ilhas
    switch (type) {
      case RiversRoadsIslandsType.road:
        return 'Estrada encontrada';
      case RiversRoadsIslandsType.river:
        return 'Rio encontrado';
      case RiversRoadsIslandsType.island:
        return 'Ilha encontrada';
    }
  }

  String _getRiversRoadsIslandsDetails(
    RiversRoadsIslandsType type,
    String direction,
  ) {
    switch (type) {
      case RiversRoadsIslandsType.road:
        return _getDetailedRoadInfo(direction);
      case RiversRoadsIslandsType.river:
        return _getDetailedRiverInfo(direction);
      case RiversRoadsIslandsType.island:
        return _getDetailedIslandInfo();
    }
  }

  /// Estradas (Guia Ermos p. 62 e 64): há 1-4 chances em 1d6 de ser apenas
  /// uma trilha; senão, é uma estrada pavimentada.
  String _getRoadKind(int roll) =>
      roll <= 4 ? 'Trilha aberta na vegetação' : 'Estrada pavimentada';

  String _getDetailedRoadInfo(String direction) {
    final roadType = _getRoadKind(_dados.rollDice(1, 6));
    return """
Detalhes da Estrada:
• Tipo: $roadType
• Direção (lados do Hex): $direction

Tabelas Utilizadas:
• Tabela 4.25: Rios, Estradas ou Ilhas
• Tabela 4.27: Estradas
""";
  }

  String _getDetailedRiverInfo(String direction) {
    return """
Detalhes do Rio:
• Direção (lados do Hex): $direction

Tabelas Utilizadas:
• Tabela 4.25: Rios, Estradas ou Ilhas
• Tabela 4.26: Determinando Rios
""";
  }

  String _getDetailedIslandInfo() {
    final typeRoll = _dados.rollDice(1, 6);
    final type = _getIslandType(typeRoll);
    final size = _getIslandSize(typeRoll, 0);
    final details = _getIslandDetails(typeRoll, 0);
    return """
Detalhes da Ilha:
• Tipo: $type
• Tamanho: $size
${details.isEmpty ? '• Detalhamentos: Nenhum' : details.map((d) => '• $d').join('\n')}

Tabelas Utilizadas:
• Tabela 4.28: Ilhas
• Tabela 4.29: Detalhando Ilhas
""";
  }

  /// Coluna "Encontrando Rios" (4.26) e "Encontrando Estradas" (4.27),
  /// que são iguais (Guia Ermos p. 63-64).
  String _getRiversRoadsIslandsDirection(int roll) {
    switch (roll) {
      case 1:
        return '1 para 3';
      case 2:
        return '5 para 1';
      case 3:
        return '4 para 2';
      case 4:
        return '2 para 6';
      case 5:
        return '3 para 5';
      case 6:
        return '6 para 4';
      default:
        return '1 para 3';
    }
  }

  /// Coluna Continuação da 4.27 (Guia Ermos p. 64); 6 é "Especial…".
  String _getRoadContinuation(int roll) => _getRiverContinuation(roll);

  /// Coluna Especial da 4.27.
  String _getRoadSpecial(int roll) {
    switch (roll) {
      case 2:
        return 'Encruzilhada para 2 novas direções';
      case 3:
        return _dados.rollDice(1, 6) <= 4
            ? 'Cruza um rio sem ponte'
            : 'Cruza um rio com ponte';
      case 4:
        return 'A estrada termina no ermo';
      case 5:
        return 'A estrada termina em uma ruína';
      case 6:
        return 'A estrada termina em uma aldeia';
      default:
        return 'Bifurcação para 1 nova direção';
    }
  }

  /// Coluna Continuação da 4.26 (Guia Ermos p. 63); 6 é "Especial…".
  String _getRiverContinuation(int roll) {
    switch (roll) {
      case 4:
        return 'Curva à esquerda';
      case 5:
        return 'Curva à direita';
      case 6:
        return 'Especial';
      default:
        return 'Mesma direção';
    }
  }

  /// Coluna Especial da 4.26.
  String _getRiverSpecial(int roll) {
    switch (roll) {
      case 2:
        return 'Cachoeira';
      case 3:
        return 'Deságua em um rio maior';
      case 4:
        return 'Recebe um afluente';
      case 5:
        return 'Deságua em um lago e termina aqui';
      case 6:
        return 'Forma um cânion';
      default:
        return 'Corredeiras';
    }
  }

  // Tabela 4.28 - Ilhas
  String _getIslandType(int roll) {
    switch (roll) {
      case 1:
        return 'Pedras estéreis';
      case 2:
        return 'Banco de areia';
      case 3:
        return 'Ilhota';
      case 4:
        return 'Ilha Pequena';
      case 5:
        return 'Ilha Média';
      case 6:
        return 'Ilha Grande';
      default:
        return 'Pedras estéreis';
    }
  }

  /// Coluna Tamanho da 4.28 (Guia Ermos p. 65). "2d10 x 20 metros" é
  /// multiplicação, como "2d4 x 10" bandidos na 4.22.
  String _getIslandSize(int typeRoll, int sizeRoll) {
    final meters = switch (typeRoll) {
      2 => _dados.rollDice(2, 10) * 20,
      3 => _dados.rollDice(1, 10) * 10,
      4 => _dados.rollDice(5, 10) * 10,
      5 => _dados.rollDice(5, 10) * 100,
      6 => null,
      _ => _dados.rollDice(1, 6) + 2,
    };
    if (meters == null) return '${_dados.rollDice(2, 6) + 5} km';
    return '${milhar(meters)} metros';
  }

  /// Detalhamentos da 4.29 (Guia Ermos p. 66), uma linha por tipo
  /// ("Provisões: Frutas; Peixes"). Um resultado igual a outro já tirado
  /// é rolado de novo.
  List<String> _getIslandDetails(int typeRoll, int detailsRoll) {
    final numberOfDetails = _getIslandNumberOfDetails(typeRoll);
    final byType = <String, List<String>>{};
    var count = 0;
    var tries = 0;
    while (count < numberOfDetails && tries++ < 50) {
      final detailTypeRoll = _dados.rollDice(1, 6);
      final detailSubRoll = _dados.rollDice(1, 6);

      final detailType = _getIslandDetailType(detailTypeRoll);
      var detailSub = _getIslandDetailSub(detailTypeRoll, detailSubRoll);
      // 4.29: "Para Guardiões, ver tabela A1.1" e "Para Ruínas, ver tabela
      // 4.5".
      if (detailTypeRoll == 5 && detailSubRoll > 1) {
        detailSub = _guardioes
            .generateGuardian(GuardianType.values[detailSubRoll - 1])
            .description;
      } else if (detailTypeRoll == 6 && detailSubRoll == 5) {
        final ruin = _ancestrais.generateRuin();
        detailSub = '${ruin.description} (${ruin.size.toLowerCase()})';
      }

      final subs = byType.putIfAbsent(detailType, () => []);
      if (!subs.contains(detailSub)) {
        subs.add(detailSub);
        count++;
      }
    }
    return [
      for (final e in byType.entries)
        '${e.key}: ${(e.value.length > 1 ? e.value.where((v) => v != 'Nenhum') : e.value).join('; ')}',
    ];
  }

  int _getIslandNumberOfDetails(int typeRoll) {
    switch (typeRoll) {
      case 1: // Pedras estéreis
        return 0;
      case 2: // Banco de areia
        return 1;
      case 3: // Ilhota
        return _dados.rollDice(1, 2);
      case 4: // Ilha Pequena
        return _dados.rollDice(1, 3);
      case 5: // Ilha Média
        return _dados.rollDice(1, 4);
      case 6: // Ilha Grande
        return _dados.rollDice(1, 4) + 2;
      default:
        return 1;
    }
  }

  String _getIslandDetailType(int roll) {
    switch (roll) {
      case 1:
        return 'Problemas';
      case 2:
        return 'Provisões';
      case 3:
        return 'Relevo Dominante';
      case 4:
        return 'Tema';
      case 5:
        return 'Habitantes';
      case 6:
        return 'Especial';
      default:
        return 'Problemas';
    }
  }

  String _getIslandDetailSub(int typeRoll, int subRoll) {
    switch (typeRoll) {
      case 1: // Problemas
        switch (subRoll) {
          case 1:
            return 'Areia movediça';
          case 2:
            return 'Espinheiro';
          case 3:
            return 'Recifes pontiagudos';
          case 4:
            return 'Nativos canibais';
          case 5:
            return 'Plantas carnívoras';
          case 6:
            return 'Piratas/Bandidos';
          default:
            return 'Areia movediça';
        }
      case 2: // Provisões
        switch (subRoll) {
          case 1:
            return 'Peixes e crustáceos (Pescar)';
          case 2:
            return 'Frutas (forragear)';
          case 3:
            return 'Ovos de aves (forragear)';
          case 4:
            return 'Animais (caçar)';
          case 5:
            return 'Animais (caçar)';
          case 6:
            return 'Água de coco (Buscar água)';
          default:
            return 'Peixes e crustáceos (Pescar)';
        }
      case 3: // Relevo Dominante
        switch (subRoll) {
          case 1:
            return 'Colina';
          case 2:
            return 'Montanha';
          case 3:
            return 'Planície';
          case 4:
            return 'Pântanos';
          case 5:
            return 'Florestas';
          case 6:
            return 'Deserto';
          default:
            return 'Colina';
        }
      case 4: // Tema
        switch (subRoll) {
          case 1:
            return 'Vale perdido';
          case 2:
            return 'Ilha Fungoide';
          case 3:
            return 'Ilha Gigante';
          case 4:
            return 'Paraíso dos Insetos';
          case 5:
            return 'Ilha dos Mortos-Vivos';
          case 6:
            return 'Ilha Pirata';
          default:
            return 'Vale perdido';
        }
      case 5: // Habitantes
        switch (subRoll) {
          case 1:
            return 'Nenhum';
          case 2:
            return 'Armadilhas';
          case 3:
            return 'Gigantes';
          case 4:
            return 'Mortos-Vivos';
          case 5:
            return 'Outros';
          case 6:
            return 'Dragões';
          default:
            return 'Nenhum';
        }
      case 6: // Especial
        switch (subRoll) {
          case 1:
            return 'Mina de Metal';
          case 2:
            return 'Mina de Gemas';
          case 3:
            return 'Antigo Naufrágio';
          case 4:
            return 'Poço de betume';
          case 5:
            return 'Ruínas';
          case 6:
            return 'Vulcão';
          default:
            return 'Mina de Metal';
        }
      default:
        return 'Areia movediça';
    }
  }
}
