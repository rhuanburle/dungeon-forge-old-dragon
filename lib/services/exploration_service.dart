import '../enums/exploration_enums.dart';
import '../models/exploration.dart';
import '../utils/dice_roller.dart';
import 'exploration/guardioes.dart';
import 'exploration/castelos_fortes.dart';
import 'exploration/perigos_naturais.dart';
import 'exploration/civilizacao.dart';
import 'exploration/ancestral.dart';
import '../models/receita_mapa.dart';
import 'exploration/comum.dart';

/// Serviço responsável pela geração de descobertas de exploração dos Ermos
class ExplorationService {
  /// Dados de todas as rolagens. Com [DiceRoller.withSeed] a mesma semente
  /// repete os resultados; nos testes, um DiceRoller falso fixa cada dado.
  /// Todas as seções usam os mesmos dados, na ordem em que são chamadas.
  factory ExplorationService({DiceRoller? dados}) {
    final d = dados ?? DiceRoller();
    final guardioes = GeradorDeGuardioes(d);
    final castelos = GeradorDeCastelos(d);
    final perigos = GeradorDePerigos(d);
    final civilizacoes = GeradorDeCivilizacoes(d);
    final ancestrais = GeradorDeAncestrais(d, guardioes);
    return ExplorationService._(
      d,
      guardioes,
      castelos,
      perigos,
      civilizacoes,
      ancestrais,
    );
  }

  ExplorationService._(
    this._dados,
    this.guardioes,
    this.castelos,
    this.perigos,
    this.civilizacoes,
    this.ancestrais,
  );

  final DiceRoller _dados;
  DiceRoller get dados => _dados;
  final GeradorDeGuardioes guardioes;
  final GeradorDeCastelos castelos;
  final GeradorDePerigos perigos;
  final GeradorDeCivilizacoes civilizacoes;
  final GeradorDeAncestrais ancestrais;

  /// Teste de Explorar (Guia Ermos p. 46 e 49): sempre 1 chance em 1d6 de
  /// descobrir algo no Hex. O tipo da descoberta sai da tabela 4.3, com 1d6
  /// em áreas totalmente selvagens ou 1d8 onde há presença de civilização.
  ExplorationResult exploreHex({required bool isWilderness}) {
    final roll = _dados.rollDice(1, 6);
    return exploreHexWithRolls(
      isWilderness: isWilderness,
      explorationRoll: roll,
      discoveryRoll: _dados.rollDice(1, isWilderness ? 6 : 8),
    );
  }

  /// Versão determinística do Teste de Explorar (para testes).
  ExplorationResult exploreHexWithRolls({
    required bool isWilderness,
    required int explorationRoll,
    required int discoveryRoll,
  }) {
    if (explorationRoll != 1) {
      return const ExplorationResult(
        hasDiscovery: false,
        description: 'Nada foi descoberto nesta exploração.',
      );
    }

    final discoveryType = _getDiscoveryType(discoveryRoll, isWilderness);
    return ExplorationResult(
      hasDiscovery: true,
      discoveryType: discoveryType,
      description: _getDiscoveryDescription(discoveryType),
    );
  }

  /// Explora hex com tipo de descoberta específico (seleção manual)
  ExplorationResult exploreHexWithType(DiscoveryType discoveryType) {
    final description = _getDiscoveryDescription(discoveryType);

    return ExplorationResult(
      hasDiscovery: true,
      discoveryType: discoveryType,
      description: description,
    );
  }

  /// Gera covis (Tabela 4.13, Guia Ermos p. 55): 1d6 no tipo e 1d6 na
  /// ocupação. O terreno do Hex é usado pelas tribos (4.23) e pelos
  /// acampamentos especiais.
  Lair generateLair({required HexTerrain terrain}) => generateLairWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    terrain: terrain,
  );

  /// Só o tipo e a ocupação da Tabela 4.13, sem gerar o covil em detalhe:
  /// a tela gera o detalhe do tipo uma vez, com as tabelas 4.14 a 4.24.
  (LairType, LairOccupation) lairTypeAndOccupation(
    int typeRoll,
    int occupationRoll,
  ) => (_getLairType(typeRoll), _getLairOccupation(occupationRoll));

  /// Versão determinística de [generateLair].
  Lair generateLairWithRolls(
    int typeRoll,
    int occupationRoll, {
    required HexTerrain terrain,
  }) {
    final type = _getLairType(typeRoll);
    final occupation = _getLairOccupation(occupationRoll);
    return Lair(
      type: type,
      description: '${type.description}: ${occupation.description}',
      details: _getLairDetails(type, occupation, terrain),
      occupation: occupation,
      occupant: _getLairOccupant(type),
    );
  }

  /// Gera masmorra (Tabela 4.14 e 4.15, Guia Ermos p. 56-57).
  Dungeon generateDungeon() {
    final entry = _getDungeonEntry(_dados.rollDice(1, 6));
    final floorsRoll = _dados.rollDice(1, 6);
    final levels = _getDungeonFloors(floorsRoll);
    final floorsText = _getDungeonFloorsDescription(floorsRoll, levels);
    final roomsRoll = _dados.rollDice(1, 6);
    final guardian = _getDungeonGuardian(_dados.rollDice(1, 6));
    final guardianDetails = guardian == 'Nenhum'
        ? ''
        : guardioes
              .generateGuardian(
                GuardianType.values.firstWhere(
                  (g) => g.description == guardian,
                ),
              )
              .description;

    // "Salas: … por andar": o dado da linha sorteada vale para cada nível.
    final roomsPerFloor = [
      for (var i = 0; i < levels; i++) _getDungeonRooms(roomsRoll),
    ];
    final totalRooms = roomsPerFloor.fold<int>(0, (a, b) => a + b);

    return Dungeon(
      entry: entry,
      floors: levels,
      rooms: totalRooms,
      guardian: guardian,
      guardianDetails: guardianDetails,
      description:
          'Masmorra de $floorsText, com ${quantidade(totalRooms, 'sala', 'salas')}',
      roomDetails: _generateRoomDetails(roomsPerFloor),
      floorsDescription: floorsText,
      roomsPerFloor: roomsPerFloor,
    );
  }

  /// Gera caverna (Tabelas 4.16 e 4.17, Guia Ermos p. 57-58). Entrada e
  /// morador usam um 1d6 cada (uma rolagem por coluna; o livro não diz
  /// que as colunas são ligadas). As câmaras são abertas até todas as
  /// direções terminarem em "Sem saída" (p. 56).
  Cave generateCave() {
    final entry = _getCaveEntry(_dados.rollDice(1, 6));
    final inhabitant = _getCaveInhabitant(_dados.rollDice(1, 6));
    final (chambers, planta) = _openCaveChambers();
    return _buildCave(entry, inhabitant, chambers, planta);
  }

  /// Caverna com linha fixa para entrada e morador (para testes). Se
  /// [inhabitantRoll] for omitido, usa a mesma linha.
  Cave generateCaveWithRoll(int entryRoll, [int? inhabitantRoll]) {
    final (chambers, planta) = _openCaveChambers();
    return _buildCave(
      _getCaveEntry(entryRoll),
      _getCaveInhabitant(inhabitantRoll ?? entryRoll),
      chambers,
      planta,
    );
  }

  /// Caverna com uma única câmara determinística (para testes). A coluna
  /// Especial só é consultada quando o Conteúdo manda ("Jogue na coluna
  /// Especial", linha 1).
  Cave generateCaveWithDetailedRolls(
    int entryRoll,
    int chamberTypeRoll,
    int contentRoll,
    int specialRoll,
  ) {
    final chamber = _cavechamber(chamberTypeRoll, contentRoll, specialRoll);
    return _buildCave(_getCaveEntry(entryRoll), _getCaveInhabitant(entryRoll), [
      chamber.text,
    ]);
  }

  Cave _buildCave(
    String entry,
    String inhabitant,
    List<String> chambers, [
    List<CamaraPlanta> planta = const [],
  ]) {
    return Cave(
      planta: planta,
      entry: entry,
      inhabitant: inhabitant,
      description: 'Caverna com entrada "$entry", habitada por $inhabitant',
      chamberDetails:
          '''
Detalhes da Caverna:
${chambers.join('\n')}

Tabelas Utilizadas:
• Tabela 4.16: Cavernas
• Tabela 4.17: Detalhando Cavernas
''',
      chambers: chambers,
    );
  }

  ({
    String text,
    bool deadEnd,
    int newDirections,
    FormaCamara forma,
    double largura,
    double comprimento,
  })
  _cavechamber(int typeRoll, int contentRoll, int specialRoll) {
    final (type, forma, largura, comprimento) = _getCaveChamberType(typeRoll);
    var newDirections = 0;
    String content;
    if (contentRoll == 1) {
      content = _getCaveChamberSpecial(specialRoll);
      if (specialRoll == 6) {
        final match = RegExp(r'para (\d+) nova').firstMatch(content);
        newDirections = int.parse(match!.group(1)!);
      }
    } else {
      content = _getCaveChamberContent(contentRoll);
    }
    return (
      text: '• Tipo de Câmara: $type | Conteúdo: $content',
      deadEnd: contentRoll >= 5,
      newDirections: newDirections,
      forma: forma,
      largura: largura,
      comprimento: comprimento,
    );
  }

  /// Abre câmaras até todas as direções terminarem em "Sem saída" (4.17).
  /// Cada câmara sai de uma direção aberta; se não for sem saída, segue
  /// por uma direção, e a encruzilhada abre mais 1d3. Devolve o texto de
  /// cada câmara e a planta, com a câmara de onde se chega a cada uma.
  (List<String>, List<CamaraPlanta>) _openCaveChambers({int maxChambers = 20}) {
    final chambers = <String>[];
    final planta = <CamaraPlanta>[];
    final abertas = <int?>[null];
    while (abertas.isNotEmpty && chambers.length < maxChambers) {
      final pai = abertas.removeLast();
      final chamber = _cavechamber(
        _dados.rollDice(1, 6),
        _dados.rollDice(1, 6),
        _dados.rollDice(1, 6),
      );
      final indice = chambers.length;
      chambers.add(chamber.text);
      planta.add(
        CamaraPlanta(
          pai: pai,
          forma: chamber.forma,
          largura: chamber.largura,
          comprimento: chamber.comprimento,
        ),
      );
      if (!chamber.deadEnd) abertas.add(indice);
      for (var k = 0; k < chamber.newDirections; k++) {
        abertas.add(indice);
      }
    }
    final openDirections = abertas.length;
    if (openDirections > 0) {
      chambers.add(
        '• ${openDirections == 1 ? 'Ainda há 1 passagem' : 'Ainda há $openDirections passagens'} '
        'por explorar.',
      );
    }
    return (chambers, planta);
  }

  /// Gera toca (Tabelas 4.18, 4.19 e 4.20, Guia Ermos p. 58-59).
  Burrow generateBurrow() => generateBurrowWithRoll(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

  /// Versão determinística de [generateBurrow].
  Burrow generateBurrowWithRoll(
    int entryRoll,
    int occupantRoll,
    int treasureRoll,
  ) {
    final entry = _getBurrowEntry(entryRoll);
    final occupant = _getBurrowOccupant(entryRoll, occupantRoll);
    final treasure = _getBurrowTreasure(treasureRoll);
    return Burrow(
      entry: entry,
      occupant: occupant,
      treasure: treasure,
      description: 'Toca: $entry Habitada por $occupant',
    );
  }

  /// Gera ninho (Tabela 4.21, Guia Ermos p. 60): 1d6 para o dono e 1d6
  /// para a característica.
  Nest generateNest() =>
      generateNestWithRoll(_dados.rollDice(1, 6), _dados.rollDice(1, 6));

  /// Ninho com linhas fixas (para testes). Se [characteristicRoll] for
  /// omitido, usa a mesma linha do dono.
  Nest generateNestWithRoll(int ownerRoll, [int? characteristicRoll]) {
    final owner = _getNestOwner(ownerRoll);
    final characteristic = _getNestCharacteristic(
      characteristicRoll ?? ownerRoll,
    );
    return Nest(
      owner: owner,
      characteristic: characteristic,
      description: 'Ninho de $owner: $characteristic',
    );
  }

  /// Gera acampamento (Tabela 4.22, Guia Ermos p. 60). A coluna Especial só
  /// é usada quando o Tipo é "Especial…"; "Jogue na tabela 4.23" é
  /// resolvido com o terreno, se informado.
  Camp generateCamp({HexTerrain? terrain}) => generateCampWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    terrain: terrain,
  );

  /// Versão determinística de [generateCamp].
  Camp generateCampWithRolls(
    int typeRoll,
    int specialRoll,
    int tentsRoll,
    int watchRoll,
    int defensesRoll, {
    HexTerrain? terrain,
  }) {
    final isSpecial = typeRoll == 6;
    final special = isSpecial
        ? _getCampSpecial(specialRoll, terrain)
        : 'Não se aplica';
    final type = isSpecial ? special : _getCampType(typeRoll);
    final tents = _getCampTents(tentsRoll);
    final watch = _getCampWatch(watchRoll);
    final defenses = _getCampDefenses(defensesRoll);
    return Camp(
      type: type,
      special: special,
      tents: tents,
      watch: watch,
      defenses: defenses,
      description: 'Acampamento de $type. Defesas: $defenses',
    );
  }

  /// Gera tribo (Tabelas 4.23 e 4.24, Guia Ermos p. 61).
  Tribe generateTribe(HexTerrain terrain) =>
      generateTribeWithRoll(terrain, _dados.rollDice(1, 6));

  /// Versão determinística de [generateTribe].
  Tribe generateTribeWithRoll(HexTerrain terrain, int roll) {
    final type = _getTribeType(terrain, roll);
    final members = _getTribeMembers(type);
    final soldiers = _getTribeSoldiers(type, members);
    final leaders = _getTribeLeaders(type);
    final religious = _getTribeReligious(type, members);
    // Tribo pequena pode não chegar a nenhum especial: os zerados saem.
    final specials = {
      for (final e in _getTribeSpecials(type, members).entries)
        if (e.value > 0) e.key: e.value,
    };
    final special = specials.values.fold<int>(0, (a, b) => a + b);
    final specialDescription = specials.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
    final religiousTitle = _getTribeReligiousTitle(type);
    return Tribe(
      type: type,
      members: members,
      soldiers: soldiers,
      leaders: leaders,
      religious: religious,
      special: special,
      religiousTitle: religiousTitle,
      specialDescription: specialDescription,
      description: 'Tribo de $type com $members membros',
    );
  }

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
    final age = castelos.getCastleFortAge(ageRoll, feminine: feminine);
    final condition = castelos.getCastleFortCondition(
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
          ? '\n• Guardião: ${guardioes.guaranteedGuardianText()}'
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
        'O guardião do templo\n• Guardião: ${guardioes.guaranteedGuardianText()}',
    };
    return '• Ocupantes: Religiosos\n'
        '• Seguidores: $followers\n'
        '• Liderança: $leadership';
  }

  // Métodos auxiliares para determinar tipos baseados em rolagens
  DiscoveryType _getDiscoveryType(int roll, bool isWilderness) {
    if (isWilderness) {
      // 1d6 para áreas selvagens (1-6)
      switch (roll) {
        case 1:
          return DiscoveryType.ancestralDiscoveries;
        case 2:
          return DiscoveryType.lairs;
        case 3:
          return DiscoveryType.riversRoadsIslands;
        case 4:
          return DiscoveryType.castlesForts;
        case 5:
          return DiscoveryType.templesSanctuaries;
        case 6:
          return DiscoveryType.naturalDangers;
        default:
          return DiscoveryType.ancestralDiscoveries;
      }
    } else {
      // 1d8 para áreas civilizadas (1-8)
      switch (roll) {
        case 1:
          return DiscoveryType.ancestralDiscoveries;
        case 2:
          return DiscoveryType.lairs;
        case 3:
          return DiscoveryType.riversRoadsIslands;
        case 4:
          return DiscoveryType.castlesForts;
        case 5:
          return DiscoveryType.templesSanctuaries;
        case 6:
          return DiscoveryType.naturalDangers;
        case 7:
        case 8:
          return DiscoveryType.civilization;
        default:
          return DiscoveryType.ancestralDiscoveries;
      }
    }
  }

  String _getDiscoveryDescription(DiscoveryType type) {
    return 'Descoberta: ${type.description}';
  }

  LairType _getLairType(int roll) {
    switch (roll) {
      case 1:
        return LairType.dungeons;
      case 2:
        return LairType.caves;
      case 3:
        return LairType.burrows;
      case 4:
        return LairType.nests;
      case 5:
        return LairType.camps;
      case 6:
        return LairType.tribes;
      default:
        return LairType.dungeons;
    }
  }

  LairOccupation _getLairOccupation(int roll) {
    switch (roll) {
      case 1:
        return LairOccupation.emptyAndAbandoned;
      case 2:
        return LairOccupation.empty;
      case 3:
        return LairOccupation.halfOccupied;
      case 4:
        return LairOccupation.halfOccupiedNests; // linha 4: 2 em 1d6
      case 5:
        return LairOccupation.occupied;
      case 6:
        return LairOccupation.occupied;
      default:
        return LairOccupation.emptyAndAbandoned;
    }
  }

  String _getDungeonEntry(int roll) {
    switch (roll) {
      case 1:
        return 'Pequena gruta';
      case 2:
        return 'Túnel secreto';
      case 3:
        return 'Fissura numa grande rocha';
      case 4:
        return 'Buraco no chão';
      case 5:
        return 'Atrás de trepadeiras';
      case 6:
        return 'Tronco de uma árvore oca';
      default:
        return 'Pequena gruta';
    }
  }

  int _getDungeonFloors(int roll) {
    switch (roll) {
      case 1:
        return 1;
      case 2:
        return 2; // 1 andar e 1 subnível
      case 3:
        return 2;
      case 4:
        return 3; // 2 andares e 1 subnível
      case 5:
        return _dados.rollDice(1, 4) + 1; // 1d4+1 andares
      case 6:
        return _dados.rollDice(1, 6) + 1; // 1d6+1 andares
      default:
        return 1;
    }
  }

  int _getDungeonRooms(int roll) {
    switch (roll) {
      case 1:
        return _dados.rollDice(1, 4);
      case 2:
        return _dados.rollDice(1, 4) + 1;
      case 3:
        return _dados.rollDice(1, 6) + 1;
      case 4:
        return _dados.rollDice(2, 6) + 2;
      case 5:
        return _dados.rollDice(3, 6) + 3;
      case 6:
        return _dados.rollDice(5, 6) + 5;
      default:
        return _dados.rollDice(1, 4);
    }
  }

  String _getDungeonGuardian(int roll) {
    switch (roll) {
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
  }

  /// Texto da coluna Andares da 4.14 (Guia Ermos p. 56).
  String _getDungeonFloorsDescription(int roll, int levels) {
    switch (roll) {
      case 1:
        return '1 andar';
      case 2:
        return '1 andar e 1 subnível';
      case 3:
        return '2 andares';
      case 4:
        return '2 andares e 1 subnível';
      default:
        return '$levels andares';
    }
  }

  /// Tabela 4.15 (Guia Ermos p. 56-57): cada sala tem tipo, conteúdo e
  /// ocorrência. A coluna Especial só entra quando o Conteúdo manda
  /// ("Jogue na coluna Especial", linha 6).
  String _generateRoomDetails(List<int> roomsPerFloor) {
    final details = <String>[];
    for (var level = 0; level < roomsPerFloor.length; level++) {
      for (var i = 0; i < roomsPerFloor[level]; i++) {
        final type = _getRoomType(_dados.rollDice(1, 6));
        final content = _getRoomContent(_dados.rollDice(1, 6));
        final occurrence = _getRoomOccurrence(_dados.rollDice(1, 6));
        details.add(
          'Nível ${level + 1}, Sala ${i + 1}: $type; conteúdo: $content; '
          'ocorrência: $occurrence',
        );
      }
    }
    return details.join('\n');
  }

  String _getRoomType(int roll) {
    switch (roll) {
      case 1:
        return 'Sala quadrada normal';
      case 2:
        return 'Corredor reto';
      case 3:
        return 'Corredor em curva para a esquerda';
      case 4:
        return 'Corredor em curva para a direita';
      case 5:
        return 'Sala retangular';
      case 6:
        return 'Grande salão';
      default:
        return 'Sala quadrada normal';
    }
  }

  String _getRoomContent(int roll) {
    switch (roll) {
      case 1:
        return 'Sala vazia';
      case 2:
        return 'Sala vazia';
      case 3:
        return 'Estátuas ou colunas antigas';
      case 4:
        return 'Móveis domésticos';
      case 5:
        return 'Altar religioso';
      case 6:
        // Jogue na coluna Especial - resolver automaticamente
        final specialRoll = _dados.rollDice(1, 6);
        return _getRoomSpecial(specialRoll);
      default:
        return 'Sala vazia';
    }
  }

  String _getRoomSpecial(int roll) {
    switch (roll) {
      case 1:
        return 'Sala vazia';
      case 2:
        return 'Encontro';
      case 3:
        return 'Encontro';
      case 4:
      case 5:
        // "Para Armadilha, veja a tabela A1.1" (Guia Ermos p. 57).
        final trap = guardioes.generateGuardian(GuardianType.traps).description;
        return 'Armadilha, ${trap[0].toLowerCase()}${trap.substring(1)}';
      case 6:
        // Jogue na coluna Ocorrência - resolver automaticamente
        final occurrenceRoll = _dados.rollDice(1, 6);
        return _getRoomOccurrence(occurrenceRoll);
      default:
        return 'Sala vazia';
    }
  }

  String _getRoomOccurrence(int roll) {
    switch (roll) {
      case 1:
        return 'Alarme dispara';
      case 2:
        return 'Fonte de água';
      case 3:
        return 'Porta secreta';
      case 4:
        return 'Desmoronamento';
      case 5:
        return 'Corpos em decomposição';
      case 6:
        return 'Porta dimensional';
      default:
        return 'Alarme dispara';
    }
  }

  String _getCaveEntry(int roll) {
    switch (roll) {
      case 1:
        return 'Buraco no chão';
      case 2:
        return 'Fissura numa grande rocha';
      case 3:
        return 'Abertura em arco';
      case 4:
        return 'Abertura estreita sob rocha';
      case 5:
        return 'Por cima de um grupo de pedras';
      case 6:
        return 'No fundo de um vau';
      default:
        return 'Buraco no chão';
    }
  }

  /// Coluna Morador do Covil da 4.16 (Guia Ermos p. 57).
  String _getCaveInhabitant(int roll) {
    switch (roll) {
      case 2:
        return _monstros(_dados.rollDice(1, 6), 'Aranha Negra Gigante');
      case 3:
        return _monstros(_dados.rollDice(1, 2), 'Urso Pardo');
      case 4:
        return _monstros(_dados.rollDice(1, 6), 'Urso-Coruja');
      case 5:
        return _monstros(_dados.rollDice(1, 4), 'Ettin');
      case 6:
        return _monstros(1, 'Dragão');
      default:
        return _monstros(_dados.rollDice(1, 10), 'Fungo Pigmeu');
    }
  }

  /// Plural dos monstros das tabelas de covis (4.16, 4.19 e 4.21).
  static const _pluralDeMonstro = {
    'Fungo Pigmeu': 'Fungos Pigmeus',
    'Aranha Negra Gigante': 'Aranhas Negras Gigantes',
    'Urso Pardo': 'Ursos Pardos',
    'Urso-Coruja': 'Ursos-Corujas',
    'Ettin': 'Ettins',
    'Dragão': 'Dragões',
    'Aranha Caçadora Gigante': 'Aranhas Caçadoras Gigantes',
    'Centopeia Gigante': 'Centopeias Gigantes',
    'Escorpião Gigante': 'Escorpiões Gigantes',
    'Víbora Gigante': 'Víboras Gigantes',
    'Lagarto Gigante': 'Lagartos Gigantes',
    'Aranha Camufladora Gigante': 'Aranhas Camufladoras Gigantes',
    'Besouro de Fogo Gigante': 'Besouros de Fogo Gigantes',
    'Besouro Bombardeiro Gigante': 'Besouros Bombardeiros Gigantes',
    'Sapo Gigante': 'Sapos Gigantes',
    'Rato Gigante': 'Ratos Gigantes',
    'Formiga Gigante': 'Formigas Gigantes',
    'Mosca Gigante': 'Moscas Gigantes',
    'Vespa Gigante': 'Vespas Gigantes',
    'Stirge': 'Stirges',
    'Abelha Assassina': 'Abelhas Assassinas',
    'Aranha Peluda Gigante': 'Aranhas Peludas Gigantes',
    'Águia Gigante': 'Águias Gigantes',
    'Pégaso': 'Pégasos',
    'Wyvern': 'Wyverns',
    'Grifo': 'Grifos',
    'Harpia': 'Harpias',
    'Mantícora': 'Mantícoras',
  };

  /// "1 Urso Pardo", "2 Ursos Pardos".
  String _monstros(int n, String singular) =>
      quantidade(n, singular, _pluralDeMonstro[singular] ?? singular);

  /// Coluna Tipo de Câmara da 4.17: o texto e a forma com as medidas em
  /// metros, para a planta.
  (String, FormaCamara, double, double) _getCaveChamberType(int roll) {
    switch (roll) {
      case 1:
        final width = _dados.rollDice(1, 10) + 10;
        final length = _dados.rollDice(1, 10) + 10;
        return (
          'Câmara larga ($width x $length metros)',
          FormaCamara.larga,
          width.toDouble(),
          length.toDouble(),
        );
      case 2:
        // 1d6+1 x 1d6+1 metros: duas rolagens (Guia Ermos p. 58).
        final width = _dados.rollDice(1, 6) + 1;
        final length = _dados.rollDice(1, 6) + 1;
        return (
          'Câmara pequena ($width x $length metros)',
          FormaCamara.pequena,
          width.toDouble(),
          length.toDouble(),
        );
      case 3:
        return (
          'Corredor em curva para a esquerda (1 metro de diâmetro)',
          FormaCamara.curvaEsquerda,
          1.0,
          1.0,
        );
      case 4:
        return (
          'Corredor em curva para a direita (1 metro de diâmetro)',
          FormaCamara.curvaDireita,
          1.0,
          1.0,
        );
      case 5:
        final width = _dados.rollDice(1, 6) + 2;
        return (
          'Túnel estreito (${width * 10} cm de largura)',
          FormaCamara.tunelEstreito,
          width / 10,
          1.0,
        );
      case 6:
        final height = _dados.rollDice(1, 6) + 2;
        return (
          'Túnel baixo (${height * 10} cm de altura)',
          FormaCamara.tunelBaixo,
          1.0,
          1.0,
        );
      default:
        final size = _dados.rollDice(1, 6) + 1;
        return (
          'Câmara pequena ($size x $size metros)',
          FormaCamara.pequena,
          size.toDouble(),
          size.toDouble(),
        );
    }
  }

  String _getCaveChamberContent(int roll) {
    switch (roll) {
      case 1:
        return 'Jogue na coluna Especial';
      case 2:
        return 'Câmara vazia';
      case 3:
        return 'Câmara vazia';
      case 4:
        return 'Encontro no subterrâneo';
      case 5:
        return 'Sem saída (fim da caverna)';
      case 6:
        return 'Sem saída (fim da caverna)';
      default:
        return 'Câmara vazia';
    }
  }

  String _getCaveChamberSpecial(int roll) {
    switch (roll) {
      case 1:
        final depth = _dados.rollDice(3, 6) + 10;
        final width = _dados.rollDice(1, 4) + 2;
        return 'Fosso para baixo ($depth metros e $width metros de largura)';
      case 2:
        final height = _dados.rollDice(3, 6) + 10;
        final diameter = _dados.rollDice(1, 3);
        return 'Túnel para cima ($height metros e '
            '${quantidade(diameter, 'metro', 'metros')} de diâmetro)';
      case 3:
        // "Relíquias (tabela 4.6)": resolvida na hora.
        return 'Relíquias: ${ancestrais.relicText(ancestrais.generateRelic())}';
      case 4:
        final width = _dados.rollDice(2, 6) + 1;
        return 'Riacho subterrâneo ($width metros de largura)';
      case 5:
        final depth = _dados.rollDice(1, 6) + 1;
        return 'Lago subterrâneo ($depth metros de profundidade)';
      case 6:
        final directions = _dados.rollDice(1, 3);
        return directions == 1
            ? 'Encruzilhada para 1 nova direção'
            : 'Encruzilhada para $directions novas direções';
      default:
        final depth = _dados.rollDice(3, 6) + 10;
        final width = _dados.rollDice(1, 4) + 2;
        return 'Fosso para baixo ($depth metros e $width metros de largura)';
    }
  }

  String _getBurrowEntry(int roll) {
    switch (roll) {
      case 1:
        final diameter = _dados.rollDice(2, 4) + 2;
        final depth = _dados.rollDice(3, 6) + 10;
        return 'Fenda Profunda no solo com $diameter metros de diâmetro e $depth metros de profundidade';
      case 2:
        final diameter = _dados.rollDice(1, 4) + 1;
        final depth = _dados.rollDice(1, 6) + 3;
        return 'Fenda Rasa no solo com $diameter metros de diâmetro e $depth metros de profundidade';
      case 3:
        final cells = _dados.rollDice(1, 10) * 3;
        return 'Colmeia Gigante em fenda na rocha com $cells células hexagonais';
      case 4:
        final cells = _dados.rollDice(1, 10) * 3;
        return 'Colmeia Gigante em túnel escavado com $cells células hexagonais';
      case 5:
        final diameter = _dados.rollDice(2, 4);
        final depth = _dados.rollDice(2, 6) + 2;
        return 'Toca Escavada na terra com $diameter metros de diâmetro e $depth metros de profundidade';
      case 6:
        final height = _dados.rollDice(1, 4) + 1;
        return 'Formigueiro Gigante com $height metros de altura';
      default:
        final diameter = _dados.rollDice(2, 4) + 2;
        final depth = _dados.rollDice(3, 6) + 10;
        return 'Fenda Profunda no solo com $diameter metros de diâmetro e $depth metros de profundidade';
    }
  }

  /// Tabela 4.19 (Guia Ermos p. 59): uma coluna por tipo de entrada, cada
  /// ocupante com a sua quantidade.
  static const Map<int, List<(String, int, int)>> _burrowOccupants = {
    1: [
      ('Aranha Caçadora Gigante', 1, 2),
      ('Centopeia Gigante', 2, 4),
      ('Escorpião Gigante', 1, 6),
      ('Víbora Gigante', 1, 4),
      ('Aranha Negra Gigante', 1, 3),
      ('Lagarto Gigante', 1, 3),
    ],
    2: [
      ('Aranha Camufladora Gigante', 1, 4),
      ('Besouro de Fogo Gigante', 1, 4),
      ('Besouro Bombardeiro Gigante', 1, 3),
      ('Centopeia Gigante', 2, 4),
      ('Sapo Gigante', 2, 6),
      ('Rato Gigante', 2, 8),
    ],
    3: [
      ('Formiga Gigante', 1, 6),
      ('Mosca Gigante', 2, 4),
      ('Vespa Gigante', 2, 4),
      ('Stirge', 1, 4),
      ('Abelha Assassina', 2, 4),
      ('Aranha Negra Gigante', 1, 3),
    ],
    5: [
      ('Aranha Peluda Gigante', 1, 2),
      ('Aranha Camufladora Gigante', 1, 4),
      ('Centopeia Gigante', 2, 4),
      ('Besouro Bombardeiro Gigante', 1, 3),
      ('Lagarto Gigante', 1, 3),
      ('Rato Gigante', 2, 8),
    ],
    6: [
      ('Besouro de Fogo Gigante', 1, 4),
      ('Formiga Gigante', 1, 6),
      ('Escorpião Gigante', 1, 6),
      ('Aranha Negra Gigante', 1, 3),
      ('Aranha Peluda Gigante', 1, 2),
      ('Centopeia Gigante', 2, 4),
    ],
  };

  String _getBurrowOccupant(int entryRoll, int occupantRoll) {
    // As duas colmeias (entradas 3 e 4) usam a mesma coluna.
    final column = entryRoll == 4 ? 3 : entryRoll.clamp(1, 6);
    final (name, dice, sides) =
        _burrowOccupants[column]![linhaDoD6(occupantRoll)];
    return _monstros(_dados.rollDice(dice, sides), name);
  }

  /// Tabela 4.20 (Guia Ermos p. 59), já com as relíquias, objetos, ossadas
  /// e itens mágicos sorteados.
  String _getBurrowTreasure(int roll) {
    List<String> rolar(int n, String Function() gerar) => [
      for (var i = 0; i < n; i++) gerar(),
    ];
    String relics(int n) =>
        '${n == 1 ? 'Relíquia' : 'Relíquias'}: '
        '${rolar(n, () => ancestrais.relicText(ancestrais.generateRelic())).join('; ')}';
    String objects(int n) =>
        '${n == 1 ? 'Objeto' : 'Objetos'}: '
        '${rolar(n, () => ancestrais.generateObject().subtype).join('; ')}';
    String bones(int n) =>
        'Ossadas: ${rolar(n, () => ancestrais.ossuaryText(ancestrais.generateOssuary())).join('; ')}';
    final partes = switch (roll) {
      2 => [relics(_dados.rollDice(1, 2))],
      3 => [relics(_dados.rollDice(1, 3))],
      4 => [relics(_dados.rollDice(1, 2)), objects(_dados.rollDice(1, 2))],
      5 => [
        relics(_dados.rollDice(1, 2)),
        objects(_dados.rollDice(1, 2)),
        bones(_dados.rollDice(1, 2)),
      ],
      6 => [
        relics(_dados.rollDice(1, 2)),
        'Item mágico: ${ancestrais.generateMagicalItem().power}',
      ],
      _ => <String>[],
    };
    return partes.isEmpty ? 'Nada encontrado' : partes.join('. ');
  }

  String _getNestOwner(int roll) {
    const owners = [
      ('Águia Gigante', 6),
      ('Pégaso', 6),
      ('Wyvern', 4),
      ('Grifo', 4),
      ('Harpia', 4),
      ('Mantícora', 4),
    ];
    final (name, sides) = owners[linhaDoD6(roll)];
    return _monstros(_dados.rollDice(1, sides), name);
  }

  String _getNestCharacteristic(int roll) {
    switch (roll) {
      case 1:
        return 'Plataforma rochosa';
      case 2:
        return 'Oco no topo de árvores';
      case 3:
        return 'Grutas de pedra';
      case 4:
        return 'Ninho de gravetos';
      case 5:
        return 'Contém ${quantidade(_dados.rollDice(1, 3), 'ovo', 'ovos')}';
      case 6:
        return 'Contém ${quantidade(_dados.rollDice(1, 2), 'filhote', 'filhotes')}';
      default:
        return 'Plataforma rochosa';
    }
  }

  /// Coluna Tipo da 4.22 (Guia Ermos p. 60), com a quantidade rolada.
  String _getCampType(int roll) {
    switch (roll) {
      case 2:
        return '${milhar(_dados.rollDice(3, 10) * 10)} bárbaros';
      case 3:
        return '${_dados.rollDice(2, 4)} cultistas';
      case 4:
        return '${_dados.rollDice(7, 6)} mercenários';
      case 5:
        return 'uma patrulha de ${_dados.rollDice(2, 6)} membros';
      case 6:
        return 'Especial';
      default:
        return '${_dados.rollDice(2, 4) * 10} bandidos';
    }
  }

  /// Coluna Especial da 4.22 (Guia Ermos p. 60). "…Jogue na tabela 4.23"
  /// dá só o povo, pela coluna do terreno; o livro não dá quantidade, e um
  /// acampamento é "nitidamente menor" que uma tribo (p. 56), então a
  /// população da 4.24 não entra aqui.
  String _getCampSpecial(int roll, HexTerrain? terrain) {
    switch (roll) {
      case 1:
        return '${_dados.rollDice(2, 10) * 10} elfos';
      case 2:
        return '${_dados.rollDice(4, 10) * 10} anões';
      default:
        if (terrain == null) return 'um povo tribal da região';
        final type = _getTribeType(terrain, _dados.rollDice(1, 6));
        return tribePeoplePlural(type).toLowerCase();
    }
  }

  /// Nome do povo da 4.23 no plural ("Goblin" → "Goblins").
  static String tribePeoplePlural(String type) =>
      const {
        'Orc': 'Orcs',
        'Ogro': 'Ogros',
        'Goblin': 'Goblins',
        'Hobgoblin': 'Hobgoblins',
        'Drakold': 'Drakolds',
        'Homem das Cavernas': 'Homens das Cavernas',
        'Sahuagin': 'Sahuagins',
        'Homem Lagarto': 'Homens Lagarto',
        'Gnoll': 'Gnolls',
        'Kobold': 'Kobolds',
        'Bugbear': 'Bugbears',
      }[type] ??
      type;

  String _getCampTents(int roll) {
    switch (roll) {
      case 1:
        return '1 a cada 25 membros';
      case 2:
        return '1 a cada 10 membros';
      case 3:
        return '1 a cada 5 membros';
      case 4:
        return 'Apenas uma grande tenda';
      case 5:
        return 'Não há tendas';
      case 6:
        return 'Não há tendas';
      default:
        return '1 a cada 25 membros';
    }
  }

  String _getCampWatch(int roll) {
    switch (roll) {
      case 1:
        return 'Guardas dormindo';
      case 2:
        return 'Sentinelas alertas';
      case 3:
        return 'Vigias em ronda';
      case 4:
        return 'Cães de guarda';
      case 5:
        return 'Patrulha montada';
      case 6:
        return 'Sem vigília';
      default:
        return 'Guardas dormindo';
    }
  }

  String _getCampDefenses(int roll) {
    switch (roll) {
      case 1:
        return 'Paliçada';
      case 2:
        return 'Muro de terra';
      case 3:
        return 'Forte abandonado';
      case 4:
        return 'Torre de vigília';
      case 5:
        return 'Sem defesas';
      case 6:
        return 'Sem defesas';
      default:
        return 'Paliçada';
    }
  }

  /// Tabela 4.23 (Guia Ermos p. 61).
  static const Map<HexTerrain, List<String>> _tribeTable = {
    HexTerrain.ocean: [
      'Orc',
      'Hobgoblin',
      'Goblin',
      'Drakold',
      'Homem das Cavernas',
      'Sahuagin',
    ],
    HexTerrain.glacier: [
      'Ogro',
      'Orc',
      'Goblin',
      'Drakold',
      'Hobgoblin',
      'Homem das Cavernas',
    ],
    HexTerrain.swamp: [
      'Orc',
      'Hobgoblin',
      'Goblin',
      'Drakold',
      'Sibilantes',
      'Homem Lagarto',
    ],
    HexTerrain.forest: [
      'Orc',
      'Goblin',
      'Ogro',
      'Hobgoblin',
      'Sibilantes',
      'Gnoll',
    ],
    HexTerrain.plain: [
      'Orc',
      'Goblin',
      'Ogro',
      'Hobgoblin',
      'Homem Lagarto',
      'Gnoll',
    ],
    HexTerrain.desert: [
      'Ogro',
      'Goblin',
      'Orc',
      'Drakold',
      'Homem das Cavernas',
      'Sibilantes',
    ],
    HexTerrain.hill: [
      'Goblin',
      'Hobgoblin',
      'Ogro',
      'Orc',
      'Kobold',
      'Bugbear',
    ],
    HexTerrain.mountain: [
      'Ogro',
      'Orc',
      'Goblin',
      'Trogloditas',
      'Kobold',
      'Bugbear',
    ],
  };

  String _getTribeType(HexTerrain terrain, int roll) =>
      _tribeTable[terrain]![linhaDoD6(roll)];

  /// Tabela 4.24 (Guia Ermos p. 61): membros.
  int _getTribeMembers(String type) {
    switch (type) {
      case 'Bugbear':
        return _dados.rollDice(6, 6);
      case 'Drakold':
      case 'Goblin':
      case 'Kobold':
        return _dados.rollDice(4, 10) * 10;
      case 'Gnoll':
      case 'Hobgoblin':
        return _dados.rollDice(2, 10) * 10;
      case 'Homem das Cavernas':
      case 'Orc':
        return _dados.rollDice(3, 10) * 10;
      case 'Homem Lagarto':
      case 'Trogloditas':
        return _dados.rollDice(1, 4) * 10;
      case 'Ogro':
        return _dados.rollDice(2, 10);
      case 'Sahuagin':
        return _dados.rollDice(4, 6);
      case 'Sibilantes':
        return _dados.rollDice(1, 6) * 10;
      default:
        return _dados.rollDice(2, 10) * 10;
    }
  }

  /// Tabela 4.24: soldados ("1 a cada 5", "2 a cada 5", "3 a cada 5",
  /// "1 a cada 10").
  int _getTribeSoldiers(String type, int members) {
    switch (type) {
      case 'Bugbear':
      case 'Homem Lagarto':
      case 'Sahuagin':
      case 'Sibilantes':
      case 'Trogloditas':
        return (members * 2) ~/ 5;
      case 'Gnoll':
      case 'Goblin':
      case 'Hobgoblin':
        return members ~/ 5;
      case 'Ogro':
      case 'Orc':
        return (members * 3) ~/ 5;
      case 'Drakold':
      case 'Homem das Cavernas':
      case 'Kobold':
        return members ~/ 10;
      default:
        return members ~/ 5;
    }
  }

  /// Tabela 4.24: Drakold e Kobold não têm Líder ("-"); os demais têm 1.
  int _getTribeLeaders(String type) =>
      type == 'Drakold' || type == 'Kobold' ? 0 : 1;

  /// Tabela 4.24: religiosos (Xamã ou Cultista).
  int _getTribeReligious(String type, int members) {
    switch (type) {
      case 'Drakold':
      case 'Goblin':
      case 'Kobold':
      case 'Orc':
        return members ~/ 100;
      case 'Homem Lagarto':
      case 'Trogloditas':
        return members ~/ 20;
      case 'Sibilantes':
        return members ~/ 10;
      default:
        return 0;
    }
  }

  String _getTribeReligiousTitle(String type) {
    if (type == 'Sibilantes') return 'Cultista';
    return _getTribeReligious(type, 1000) > 0 ? 'Xamã' : '';
  }

  /// Tabela 4.24: especiais por nome.
  Map<String, int> _getTribeSpecials(String type, int members) {
    switch (type) {
      case 'Goblin':
      case 'Orc':
        return {'Batedor': members ~/ 50};
      case 'Hobgoblin':
        return {
          'Batedor': members ~/ 20,
          'Montado': members ~/ 25,
          'Campeão': members ~/ 25,
        };
      case 'Homem Lagarto':
      case 'Sahuagin':
        return {'Campeão': members ~/ 10};
      case 'Sibilantes':
        return {'Campeão': members ~/ 15};
      default:
        return {};
    }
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

  String _getLairOccupant(LairType type) {
    switch (type) {
      case LairType.dungeons:
        return 'Vários monstros';
      case LairType.caves:
        return 'Monstros subterrâneos';
      case LairType.burrows:
        return 'Animais gigantes';
      case LairType.nests:
        return 'Criaturas aladas';
      case LairType.camps:
        return 'Humanos ou monstros';
      case LairType.tribes:
        return 'Tribos organizadas';
    }
  }

  String _getLairDetails(
    LairType type,
    LairOccupation occupation,
    HexTerrain terrain,
  ) {
    switch (type) {
      case LairType.dungeons:
        final dungeon = generateDungeon();
        return """
Detalhes da Masmorra:
• Entrada: ${dungeon.entry}
• Andares: ${dungeon.floorsDescription}${dungeon.floorsDescription.contains('subnível') ? ' (${dungeon.floors} níveis)' : ''}
• Salas: ${dungeon.rooms} (${dungeon.roomsPerFloor.join(' + ')} por nível)
• Guardião: ${dungeon.guardian}${dungeon.guardianDetails.isEmpty ? '' : ' (${dungeon.guardianDetails})'}
• Detalhes das Salas:
${dungeon.roomDetails}

Tabelas Utilizadas:
• Tabela 4.14: Masmorras
• Tabela 4.15: Detalhando Salas
• Tabela A1.1: Guardião
""";
      case LairType.caves:
        final cave = generateCave();
        return """
Detalhes da Caverna:
• Entrada: ${cave.entry}
• Morador: ${cave.inhabitant}
• Câmaras:
${cave.chambers.join('\n')}

Tabelas Utilizadas:
• Tabela 4.16: Cavernas
• Tabela 4.17: Detalhando Cavernas
""";
      case LairType.burrows:
        final burrow = generateBurrow();
        return """
Detalhes da Toca:
• Entrada: ${burrow.entry}
• Ocupante: ${burrow.occupant}
• Tesouro: ${burrow.treasure}

Tabelas Utilizadas:
• Tabela 4.18: Tocas
• Tabela 4.19: Ocupantes das Tocas
• Tabela 4.20: Tesouros em Fundo de Tocas
""";
      case LairType.nests:
        final nest = generateNest();
        return """
Detalhes do Ninho:
• Dono: ${nest.owner}
• Característica: ${nest.characteristic}

Tabelas Utilizadas:
• Tabela 4.21: Ninhos
""";
      case LairType.camps:
        final camp = generateCamp(terrain: terrain);
        return """
Detalhes do Acampamento:
• Tipo: ${camp.type}
• Tendas: ${camp.tents}
• Vigília: ${camp.watch}
• Defesas: ${camp.defenses}

Tabelas Utilizadas:
• Tabela 4.22: Acampamentos
""";
      case LairType.tribes:
        final tribe = generateTribe(terrain);
        return """
Detalhes da Tribo (${terrain.description}):
• Tipo: ${tribe.type}
• Membros: ${tribe.members}
• Soldados: ${tribe.soldiers}
• Líderes: ${tribe.leaders}
• Religiosos: ${tribe.religious}${tribe.religiousTitle.isEmpty ? '' : ' (${tribe.religiousTitle})'}
• Especiais: ${tribe.specialDescription.isEmpty ? 'nenhum' : tribe.specialDescription}

Tabelas Utilizadas:
• Tabela 4.23: Tribos
• Tabela 4.24: Detalhando Membros
""";
    }
  }

  /// ========================================
  /// MÉTODOS PARA GUARDIÕES (Tabela A1.1)
  /// ========================================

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
        detailSub = guardioes
            .generateGuardian(GuardianType.values[detailSubRoll - 1])
            .description;
      } else if (detailTypeRoll == 6 && detailSubRoll == 5) {
        final ruin = ancestrais.generateRuin();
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

  // Repasse para [GeradorDeGuardioes].
  Guardian generateGuardian(GuardianType type) =>
      guardioes.generateGuardian(type);
  Guardian generateRandomGuardian() => guardioes.generateRandomGuardian();

  // Repasse para [GeradorDeCastelos].
  CastleFort generateCastleFort({required HexTerrain terrain}) =>
      castelos.generateCastleFort(terrain: terrain);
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
  }) => castelos.generateCastleFortWithRolls(
    terrain: terrain,
    typeRoll: typeRoll,
    columnRoll: columnRoll,
    ageRoll: ageRoll,
    conditionRoll: conditionRoll,
    occupantsRoll: occupantsRoll,
    lordRoll: lordRoll,
    garrisonRoll: garrisonRoll,
    specialRoll: specialRoll,
    otherOccupantsRoll: otherOccupantsRoll,
  );

  // Repasse para [GeradorDePerigos].
  NaturalDanger generateNaturalDanger(HexTerrain terrain) =>
      perigos.generateNaturalDanger(terrain);
  NaturalDanger generateNaturalDangerWithRoll(HexTerrain terrain, int roll) =>
      perigos.generateNaturalDangerWithRoll(terrain, roll);
  NaturalDanger describeNaturalDanger(
    NaturalDangerType type, {
    HexTerrain? terrain,
    int Function()? optionRoll,
  }) => perigos.describeNaturalDanger(
    type,
    terrain: terrain,
    optionRoll: optionRoll,
  );

  // Repasse para [GeradorDeCivilizacoes].
  Civilization generateCivilization() => civilizacoes.generateCivilization();
  Civilization generateCivilizationWithRolls({
    required int typeRoll,
    required int columnRoll,
  }) => civilizacoes.generateCivilizationWithRolls(
    typeRoll: typeRoll,
    columnRoll: columnRoll,
  );
  Settlement generateSettlement() => civilizacoes.generateSettlement();

  // Repasse para [GeradorDeAncestrais].
  AncestralDiscovery generateAncestralDiscovery() =>
      ancestrais.generateAncestralDiscovery();
  Ruin generateRuin() => ancestrais.generateRuin();
  Ruin generateRuinWithRolls(int typeRoll, int columnRoll) =>
      ancestrais.generateRuinWithRolls(typeRoll, columnRoll);
  Relic generateRelic() => ancestrais.generateRelic();
  Relic generateRelicWithRolls(
    int typeRoll,
    int itemRoll,
    int complementRoll,
  ) => ancestrais.generateRelicWithRolls(typeRoll, itemRoll, complementRoll);
  Object generateObject() => ancestrais.generateObject();
  Vestige generateVestige() => ancestrais.generateVestige();
  Vestige generateVestigeWithRolls(int typeRoll, int detailRoll) =>
      ancestrais.generateVestigeWithRolls(typeRoll, detailRoll);
  Ossuary generateOssuary() => ancestrais.generateOssuary();
  MagicalItem generateMagicalItem() => ancestrais.generateMagicalItem();
  MagicalItem generateMagicalItemWithRolls(int typeRoll, int itemRoll) =>
      ancestrais.generateMagicalItemWithRolls(typeRoll, itemRoll);
}
