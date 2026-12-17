import '../enums/exploration_enums.dart';
import '../models/exploration.dart';
import '../models/receita_mapa.dart';
import '../utils/dice_roller.dart';
part 'exploration/ancestral_detailed.dart';
part 'exploration/ruins_detailed.dart';
part 'exploration/relics_detailed.dart';
part 'exploration/objects_detailed.dart';
part 'exploration/vestiges_detailed.dart';
part 'exploration/ossuaries_detailed.dart';
part 'exploration/magical_items_detailed.dart';
part 'exploration/lairs_detailed.dart';
part 'exploration/rivers_roads_islands_detailed.dart';
part 'exploration/castle_fort_detailed.dart';
part 'exploration/temple_sanctuary_detailed.dart';
part 'exploration/civilization_detailed.dart';
part 'exploration/natural_danger_rules.dart';
// Basic generators split
part 'exploration_basic/ancestral_basic.dart';

/// Função utilitária para calcular e substituir fórmulas de dados nos textos
String _calculateDiceFormulas(String text, DiceRoller dados) {
  // Regex para encontrar padrões como "1d4+1", "2d6", "1d10+5", etc.
  final dicePattern = RegExp(r'(\d+)d(\d+)([+-]\d+)?');

  return text.replaceAllMapped(dicePattern, (match) {
    final quantity = int.parse(match.group(1)!);
    final sides = int.parse(match.group(2)!);
    final modifier = match.group(3) != null ? int.parse(match.group(3)!) : 0;

    // Calcular o resultado
    int result = 0;
    for (int i = 0; i < quantity; i++) {
      result += dados.rollDice(1, sides);
    }
    result += modifier;

    return result.toString();
  });
}

/// Serviço responsável pela geração de descobertas de exploração dos Ermos
class ExplorationService {
  /// Dados de todas as rolagens. Com [DiceRoller.withSeed] a mesma semente
  /// repete os resultados; nos testes, um DiceRoller falso fixa cada dado.
  ExplorationService({DiceRoller? dados}) : _dados = dados ?? DiceRoller();

  final DiceRoller _dados;
  DiceRoller get dados => _dados;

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

  /// Gera descoberta ancestral (Tabela 4.4)
  AncestralDiscovery generateAncestralDiscovery() =>
      generateAncestralDiscoveryBasicImpl(this);

  /// Gera ruínas (Tabela 4.5, Guia Ermos p. 51): 1d6 para o tipo e 1d6 na
  /// coluna do tipo.
  Ruin generateRuin() => generateRuinWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

  /// "uma casa", "um forte": artigo da coluna Tipo da 4.5.
  String _ruinArticle(RuinType type) => switch (type) {
    RuinType.fort || RuinType.castle || RuinType.temple => 'um',
    _ => 'uma',
  };

  /// Versão determinística de [generateRuin].
  Ruin generateRuinWithRolls(int typeRoll, int columnRoll) {
    final type = _getRuinType(typeRoll);
    final size = _getRuinSizeWithRolls(columnRoll, type);
    return Ruin(
      type: type,
      description:
          'Ruínas de ${_ruinArticle(type)} ${type.description.toLowerCase()}',
      details: _getRuinDetailsWithRolls(type, size),
      size: size,
      defenses: _ruinDefensesFromCell(size),
    );
  }

  /// Gera relíquias (Tabelas 4.6 e 4.7, Guia Ermos p. 51-52).
  Relic generateRelic() => generateRelicWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

  /// Versão determinística de [generateRelic]: tipo, item na coluna do tipo
  /// e complemento da 4.7 (usado só por armas, armaduras e recipientes).
  Relic generateRelicWithRolls(int typeRoll, int itemRoll, int complementRoll) {
    final type = _getRelicType(typeRoll);
    final item = _getRelicDetails(type, itemRoll);
    final condition = _relicComplementFor(type, item, complementRoll);
    final itemText = _relicItemText(item, condition);
    return Relic(
      type: type,
      description: '${type.description}: $itemText',
      details: _getRelicDetailsWithRolls(type, itemText, condition),
      condition: condition,
    );
  }

  /// Gera objetos (Tabela 4.8, Guia Ermos p. 52).
  Object generateObject() {
    final type = _getObjectType(_dados.rollDice(1, 6));
    final subtype = _getObjectSubtype(type, _dados.rollDice(1, 6));
    return Object(
      type: type,
      description: '${type.description}: $subtype',
      details: _formatAncestralItem('Objeto', type.description, subtype, [
        'Tabela 4.8: Objetos',
      ]),
      subtype: subtype,
    );
  }

  /// Gera vestígios (Tabelas 4.9 e 4.10, Guia Ermos p. 53).
  Vestige generateVestige() => generateVestigeWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

  /// Versão determinística de [generateVestige].
  Vestige generateVestigeWithRolls(int typeRoll, int detailRoll) {
    final type = _getVestigeType(typeRoll);
    final detail = _getVestigeDetail(type, detailRoll);
    return Vestige(
      type: type,
      description: '${type.description}: $detail',
      details: _formatAncestralItem('Vestígio', type.description, detail, [
        'Tabela 4.9: Vestígios',
        if (type == VestigeType.source) 'Tabela 4.10: Detalhando Fontes',
      ]),
      detail: detail,
    );
  }

  /// Gera ossadas (Tabela 4.11, Guia Ermos p. 54).
  Ossuary generateOssuary() {
    final type = _getOssuaryType(_dados.rollDice(1, 6));
    final size = _getOssuarySizeByType(type, _dados.rollDice(1, 6));
    return Ossuary(
      type: type,
      description: '${type.description}: $size',
      details: _formatAncestralItem('Ossada', type.description, size, [
        'Tabela 4.11: Ossadas',
      ]),
      size: size,
    );
  }

  /// Gera itens mágicos (Tabela 4.12, Guia Ermos p. 54).
  MagicalItem generateMagicalItem() => generateMagicalItemWithRolls(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

  /// Versão determinística de [generateMagicalItem]: tipo e item na coluna
  /// do tipo.
  MagicalItem generateMagicalItemWithRolls(int typeRoll, int itemRoll) {
    final type = _getMagicalItemType(typeRoll);
    final power = _getMagicalItemPowerWithRolls(itemRoll, type);
    return MagicalItem(
      type: type,
      description: '${type.description}: $power',
      details: _getMagicalItemDetailsWithRolls(type, power),
      power: power,
    );
  }

  String _formatAncestralItem(
    String label,
    String type,
    String item,
    List<String> tables,
  ) {
    return """
Detalhes do $label:
• Tipo: $type
• Resultado: $item

Tabelas Utilizadas:
${tables.map((t) => '• $t').join('\n')}
""";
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
        : generateGuardian(
            GuardianType.values.firstWhere((g) => g.description == guardian),
          ).description;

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
          'Masmorra de $floorsText, com ${_qtd(totalRooms, 'sala', 'salas')}',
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

  ({String text, bool deadEnd, int newDirections, FormaCamara forma, double largura, double comprimento}) _cavechamber(
    int typeRoll,
    int contentRoll,
    int specialRoll,
  ) {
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
      planta.add(CamaraPlanta(
        pai: pai,
        forma: chamber.forma,
        largura: chamber.largura,
        comprimento: chamber.comprimento,
      ));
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
  Nest generateNest() => generateNestWithRoll(
    _dados.rollDice(1, 6),
    _dados.rollDice(1, 6),
  );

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

  /// Próximo trecho de um rio ou estrada já encontrado. Só o texto; veja
  /// [continueCourse].
  String continueRiverOrRoad(RiversRoadsIslandsType type) =>
      continueCourse(type).text;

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
    final cell = _castleColumns[type]![_row(columnRoll)];
    final size = _calculateDiceFormulas(cell.$1, _dados);
    final defenses = _pluralBalestra(_calculateDiceFormulas(cell.$2, _dados));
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
    final age = _getCastleFortAge(ageRoll, feminine: feminine);
    final condition = _getCastleFortCondition(
      conditionRoll,
      feminine: feminine,
    );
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
      _otherOccupantsTable[terrain]![_row(roll)];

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
    final age = _getCastleFortAge(ageRoll, feminine: feminine);
    final condition = _getCastleFortCondition(
      conditionRoll,
      feminine: feminine,
    );
    final material = _templeMaterials[_row(materialRoll)];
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
    String floors(int n) => _qtd(n, 'andar', 'andares');
    String under(int n) => _qtd(n, 'subterrâneo', 'subterrâneos');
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
        return '${chaos[_row(_dados.rollDice(1, 6))]}, do Caos';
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
        return 'Itens sagrados: ${items[_row(_dados.rollDice(1, 6))]}';
      case 3:
        return 'Mártir ou santos sepultados';
      case 4:
        return 'Criatura mística aprisionada';
      case 5:
        return 'Local sagrado: ${places[_row(_dados.rollDice(1, 6))]}';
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
          ? '\n• Guardião: ${_generateGuardian()}'
          : '';
      return '• Ocupantes: ${withGuardian ? 'Abandonado com guardião' : 'Abandonado'}\n'
          '• Seguidores: Nenhum\n'
          '• Liderança: Nenhuma$guardian';
    }
    const followersDice = [1, 2, 3, 5, 7, 10];
    final followers =
        _dados.rollDice(followersDice[_row(followersRoll)], 6) * 10;
    final leadership = switch (leadershipRoll) {
      1 => 'Não há',
      2 => 'Clérigo de nível ${2 + _dados.rollDice(1, 4)}',
      3 => 'Clérigo de nível ${4 + _dados.rollDice(1, 6)}',
      4 => 'Clérigo de nível ${5 + _dados.rollDice(1, 6)}',
      5 => 'Clérigo de nível ${10 + _dados.rollDice(2, 6)}',
      _ => 'O guardião do templo\n• Guardião: ${_generateGuardian()}',
    };
    return '• Ocupantes: Religiosos\n'
        '• Seguidores: $followers\n'
        '• Liderança: $leadership';
  }

  /// Gera perigo natural (Tabela 4.38, Guia Ermos p. 73) no terreno do Hex,
  /// com as regras, desdobramentos e variações do Apêndice B.
  NaturalDanger generateNaturalDanger(HexTerrain terrain) =>
      generateNaturalDangerWithRoll(terrain, _dados.rollDice(1, 6));

  /// Versão determinística do sorteio do tipo; desdobramentos e variações
  /// continuam aleatórios.
  NaturalDanger generateNaturalDangerWithRoll(HexTerrain terrain, int roll) =>
      describeNaturalDanger(
        _naturalDangerTable[terrain]![_row(roll)],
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

  AncestralThingType _getAncestralThingType(int roll) {
    switch (roll) {
      case 1:
        return AncestralThingType.ruins;
      case 2:
        return AncestralThingType.relics;
      case 3:
        return AncestralThingType.objects;
      case 4:
        return AncestralThingType.vestiges;
      case 5:
        return AncestralThingType.ossuaries;
      case 6:
        return AncestralThingType.magicalItems;
      default:
        return AncestralThingType.ruins;
    }
  }

  AncestralCondition _getAncestralCondition(int roll) {
    switch (roll) {
      case 1:
        return AncestralCondition.partiallyCovered;
      case 2:
        return AncestralCondition.totallyCovered;
      case 3:
        return AncestralCondition.overgrown;
      case 4:
        return AncestralCondition.inCrevice;
      case 5:
        return AncestralCondition.inCrater;
      case 6:
        return AncestralCondition.inCave;
      default:
        return AncestralCondition.partiallyCovered;
    }
  }

  AncestralMaterial _getAncestralMaterial(int roll) {
    switch (roll) {
      case 1:
        return AncestralMaterial.ashes;
      case 2:
        return AncestralMaterial.sandOrEarth;
      case 3:
        return AncestralMaterial.vegetation;
      case 4:
        return AncestralMaterial.stone;
      case 5:
        return AncestralMaterial.vines;
      case 6:
        return AncestralMaterial.webs;
      default:
        return AncestralMaterial.ashes;
    }
  }

  AncestralState _getAncestralState(int roll) {
    switch (roll) {
      case 1:
        return AncestralState.veryDeteriorated;
      case 2:
        return AncestralState.partiallyDeteriorated;
      case 3:
        return AncestralState.ruinedAndFallen;
      case 4:
        return AncestralState.partiallyOperational;
      case 5:
        return AncestralState.fullyOperational;
      case 6:
        return AncestralState.almostUntouched;
      default:
        return AncestralState.veryDeteriorated;
    }
  }

  AncestralGuardian _getAncestralGuardian(int roll) {
    switch (roll) {
      case 1:
        return AncestralGuardian.none;
      case 2:
        return AncestralGuardian.traps;
      case 3:
        return AncestralGuardian.giants;
      case 4:
        return AncestralGuardian.undead;
      case 5:
        return AncestralGuardian.others;
      case 6:
        return AncestralGuardian.dragons;
      default:
        return AncestralGuardian.none;
    }
  }

  /// Ruínas, relíquias e ossadas são femininas; objetos, vestígios e itens
  /// mágicos, masculinos. Todos no plural, como na coluna Tipo da 4.4.
  bool _ancestralIsFeminine(AncestralThingType type) =>
      type == AncestralThingType.ruins ||
      type == AncestralThingType.relics ||
      type == AncestralThingType.ossuaries;

  /// "Parcialmente cobertas de cinzas", "Sobre pedras", "Dentro de uma
  /// fenda". O "…Detalhe" só complementa as condições terminadas em "…"
  /// (linhas 1-3 da 4.4, Guia Ermos p. 50).
  String _ancestralConditionText(
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralThingType type,
  ) {
    final what = material.description.toLowerCase();
    final covered = _ancestralIsFeminine(type) ? 'cobertas' : 'cobertos';
    return switch (condition) {
      AncestralCondition.partiallyCovered => 'Parcialmente $covered de $what',
      AncestralCondition.totallyCovered => 'Totalmente $covered de $what',
      AncestralCondition.overgrown => 'Sobre $what',
      _ => condition.description,
    };
  }

  /// Coluna Estado da 4.4 concordando com o tipo ("muito deteriorados").
  String _ancestralStateText(AncestralState state, AncestralThingType type) {
    final f = _ancestralIsFeminine(type);
    return switch (state) {
      AncestralState.veryDeteriorated =>
        f ? 'Muito deterioradas' : 'Muito deteriorados',
      AncestralState.partiallyDeteriorated =>
        f ? 'Parcialmente deterioradas' : 'Parcialmente deteriorados',
      AncestralState.ruinedAndFallen =>
        f ? 'Ruídas e tombadas' : 'Ruídos e tombados',
      AncestralState.partiallyOperational => 'Parcialmente operacionais',
      AncestralState.fullyOperational => 'Totalmente operacionais',
      AncestralState.almostUntouched =>
        f ? 'Quase intocadas' : 'Quase intocados',
    };
  }

  /// Guardião da tabela 4.4 detalhado pela tabela A1.1 (Guia Ermos p. 76).
  String _resolveAncestralGuardian(AncestralGuardian guardian) {
    if (guardian == AncestralGuardian.none) return 'Nenhum';
    final resolved = generateGuardian(GuardianType.values[guardian.index]);
    return resolved.description;
  }

  String _getAncestralDescription(
    AncestralThingType type,
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralState state,
    String guardianText,
  ) {
    return '${type.description}: '
        '${_ancestralConditionText(condition, material, type).toLowerCase()}, '
        '${_ancestralStateText(state, type).toLowerCase()}. '
        'Guardião: $guardianText.';
  }

  String _getAncestralDetails(
    AncestralThingType type,
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralState state,
    String guardianText,
  ) {
    return '''
Detalhes da Descoberta Ancestral:
• Tipo Ancestral: ${type.description}
• Condição: ${_ancestralConditionText(condition, material, type)}
• Estado Geral: ${_ancestralStateText(state, type)}
• Guardião: $guardianText

Tabelas Utilizadas:
• Tabela 4.4: Coisa Ancestral
• Tabela A1.1: Guardião (se houver)
''';
  }

  // ---------------------------------------------------------------------
  // 4.5 Ruínas (Guia Ermos p. 51)
  // ---------------------------------------------------------------------

  /// Defesas citadas na própria célula da 4.5 (paliçada, muralha, fosso,
  /// torres). A tabela não tem uma coluna de defesas separada.
  String _ruinDefensesFromCell(String cell) {
    final parts = cell.split('+').map((p) => p.trim()).toList();
    if (parts.length <= 1) return 'Nenhuma';
    return parts.skip(1).join(', ');
  }

  String _getRuinDetailsWithRolls(RuinType type, String size) {
    return """
Detalhes da Ruína:
• Tipo: ${type.description}
• Tamanho: $size
• Defesas: ${_ruinDefensesFromCell(size)}

Tabelas Utilizadas:
• Tabela 4.5: Ruínas (1d6 no tipo e 1d6 na coluna do tipo)
""";
  }

  // ---------------------------------------------------------------------
  // 4.6 Relíquias e 4.7 Detalhando Armas, Armaduras e Recipientes
  // (Guia Ermos p. 51-52)
  // ---------------------------------------------------------------------

  String _getRelicDetails(RelicType type, int roll) {
    const table = {
      RelicType.tools: [
        'Escada',
        'Pá',
        'Picareta',
        'Martelo',
        'Serrote',
        'Machado',
      ],
      RelicType.mechanisms: [
        'Relógio solar',
        'Balança',
        'Tear',
        'Rebolo',
        'Mós',
        'Ábaco',
      ],
      RelicType.tombs: [
        'Monte de terra',
        'Pilha de pedras',
        'Pira crematória',
        'Sarcófago de pedra',
        'Lápide com escrita',
        'Cripta subterrânea',
      ],
      RelicType.armors: [
        'Escudo',
        'Armadura de couro',
        'Cota de malha',
        'Cota de malha',
        'Armadura de placas',
        'Armadura completa',
      ],
      RelicType.weapons: [
        'Adaga',
        'Espada curta',
        'Machado',
        'Tridente',
        'Espada longa',
        'Lança',
      ],
      RelicType.containers: [
        'Barril',
        'Arca',
        'Caixa de madeira',
        'Jarros de cerâmica',
        'Mochila',
        'Sacos de couro',
      ],
    };
    return table[type]![_row(roll)];
  }

  /// Só os resultados com "…" (armaduras, armas e recipientes) seguem para a
  /// tabela 4.7; recipientes usam a coluna própria.
  bool _relicHasComplement(RelicType type) =>
      type == RelicType.armors ||
      type == RelicType.weapons ||
      type == RelicType.containers;

  /// Gênero e número dos itens da 4.6 que levam complemento da 4.7, para o
  /// complemento concordar ("Escudo danificado", "Sacos de couro vazios").
  static const _relicGender = {
    'Escudo': (feminino: false, plural: false),
    'Machado': (feminino: false, plural: false),
    'Tridente': (feminino: false, plural: false),
    'Barril': (feminino: false, plural: false),
    'Jarros de cerâmica': (feminino: false, plural: true),
    'Sacos de couro': (feminino: false, plural: true),
  };

  /// Complemento da 4.7 (Guia Ermos p. 52), concordando com [item].
  String _relicComplementFor(RelicType type, String item, int roll) {
    if (!_relicHasComplement(type)) {
      return 'Sem complemento';
    }
    final g = _relicGender[item] ?? (feminino: true, plural: false);
    String flex(String masc, String fem) {
      final base = g.feminino ? fem : masc;
      return g.plural ? '${base}s' : base;
    }

    if (type == RelicType.containers) {
      return [
        'totalmente ${flex('vazio', 'vazia')}',
        'com comida estragada',
        'com comida conservada',
        'com bebida alcoólica',
        'com tesouro do tipo B',
        'com um item mágico',
      ][_row(roll)];
    }
    return [
      '${flex('danificado', 'danificada')} e '
          '${flex('inutilizado', 'inutilizada')}',
      '${flex('danificado', 'danificada')}, mas reparável',
      'perfeitamente funcional',
      'de prata',
      'de mitral',
      flex('mágico', 'mágica'),
    ][_row(roll)];
  }

  String _relicItemText(String item, String complement) =>
      complement == 'Sem complemento' ? item : '$item $complement';

  /// Texto da relíquia com inicial minúscula, para usar no meio da frase.
  String _relicText(Relic relic) {
    final t = relic.description.substring(relic.type.description.length + 2);
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  /// "ossadas de halfling", "ossadas com tesouro do tipo B".
  String _ossuaryText(Ossuary o) {
    final what = o.size;
    if (o.type == OssuaryType.special) {
      final low = '${what[0].toLowerCase()}${what.substring(1)}';
      return what.startsWith('Só') ? low : 'ossadas $low';
    }
    return 'ossadas de ${what.toLowerCase()}';
  }

  String _getRelicDetailsWithRolls(
    RelicType type,
    String itemText,
    String complement,
  ) {
    return """
Detalhes da Relíquia:
• Tipo: ${type.description}
• Item: $itemText
• Condição: $complement

Tabelas Utilizadas:
• Tabela 4.6: Relíquias
${_relicHasComplement(type) ? '• Tabela 4.7: Detalhando Armas, Armaduras e Recipientes\n' : ''}${RegExp(r'mágic[oa]s?$').hasMatch(complement) ? '• LB2: para desdobramentos mágicos\n' : ''}""";
  }

  /// Converte uma rolagem de 1d6 no índice da linha (0-5).
  int _row(int roll) => (roll.clamp(1, 6)) - 1;

  /// "1 sala", "3 salas".
  String _qtd(int n, String singular, String plural) =>
      '${_milhar(n)} ${n == 1 ? singular : plural}';

  /// Número com separador de milhar, como no livro ("2.000 habitantes").
  String _milhar(int n) {
    final digitos = n.abs().toString();
    final buf = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < digitos.length; i++) {
      if (i > 0 && (digitos.length - i) % 3 == 0) buf.write('.');
      buf.write(digitos[i]);
    }
    return buf.toString();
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
        final trap = generateGuardian(GuardianType.traps).description;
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
      _qtd(n, singular, _pluralDeMonstro[singular] ?? singular);

  /// Coluna Tipo de Câmara da 4.17: o texto e a forma com as medidas em
  /// metros, para a planta.
  (String, FormaCamara, double, double) _getCaveChamberType(int roll) {
    switch (roll) {
      case 1:
        final width = _dados.rollDice(1, 10) + 10;
        final length = _dados.rollDice(1, 10) + 10;
        return ('Câmara larga ($width x $length metros)', FormaCamara.larga, width.toDouble(), length.toDouble());
      case 2:
        // 1d6+1 x 1d6+1 metros: duas rolagens (Guia Ermos p. 58).
        final width = _dados.rollDice(1, 6) + 1;
        final length = _dados.rollDice(1, 6) + 1;
        return ('Câmara pequena ($width x $length metros)', FormaCamara.pequena, width.toDouble(), length.toDouble());
      case 3:
        return ('Corredor em curva para a esquerda (1 metro de diâmetro)', FormaCamara.curvaEsquerda, 1.0, 1.0);
      case 4:
        return ('Corredor em curva para a direita (1 metro de diâmetro)', FormaCamara.curvaDireita, 1.0, 1.0);
      case 5:
        final width = _dados.rollDice(1, 6) + 2;
        return ('Túnel estreito (${width * 10} cm de largura)', FormaCamara.tunelEstreito, width / 10, 1.0);
      case 6:
        final height = _dados.rollDice(1, 6) + 2;
        return ('Túnel baixo (${height * 10} cm de altura)', FormaCamara.tunelBaixo, 1.0, 1.0);
      default:
        final size = _dados.rollDice(1, 6) + 1;
        return ('Câmara pequena ($size x $size metros)', FormaCamara.pequena, size.toDouble(), size.toDouble());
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
            '${_qtd(diameter, 'metro', 'metros')} de diâmetro)';
      case 3:
        // "Relíquias (tabela 4.6)": resolvida na hora.
        return 'Relíquias: ${_relicText(generateRelic())}';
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
    final (name, dice, sides) = _burrowOccupants[column]![_row(occupantRoll)];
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
        '${rolar(n, () => _relicText(generateRelic())).join('; ')}';
    String objects(int n) =>
        '${n == 1 ? 'Objeto' : 'Objetos'}: '
        '${rolar(n, () => generateObject().subtype).join('; ')}';
    String bones(int n) =>
        'Ossadas: ${rolar(n, () => _ossuaryText(generateOssuary())).join('; ')}';
    final partes = switch (roll) {
      2 => [relics(_dados.rollDice(1, 2))],
      3 => [relics(_dados.rollDice(1, 3))],
      4 => [
        relics(_dados.rollDice(1, 2)),
        objects(_dados.rollDice(1, 2)),
      ],
      5 => [
        relics(_dados.rollDice(1, 2)),
        objects(_dados.rollDice(1, 2)),
        bones(_dados.rollDice(1, 2)),
      ],
      6 => [
        relics(_dados.rollDice(1, 2)),
        'Item mágico: ${generateMagicalItem().power}',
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
    final (name, sides) = owners[_row(roll)];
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
        return 'Contém ${_qtd(_dados.rollDice(1, 3), 'ovo', 'ovos')}';
      case 6:
        return 'Contém ${_qtd(_dados.rollDice(1, 2), 'filhote', 'filhotes')}';
      default:
        return 'Plataforma rochosa';
    }
  }

  /// Coluna Tipo da 4.22 (Guia Ermos p. 60), com a quantidade rolada.
  String _getCampType(int roll) {
    switch (roll) {
      case 2:
        return '${_milhar(_dados.rollDice(3, 10) * 10)} bárbaros';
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
      _tribeTable[terrain]![_row(roll)];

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

  CastleFortType _getCastleFortType(int roll) {
    switch (roll) {
      case 1:
        return CastleFortType.palisade;
      case 2:
        return CastleFortType.tower;
      case 3:
        return CastleFortType.tower;
      case 4:
        return CastleFortType.fort;
      case 5:
        return CastleFortType.fort;
      case 6:
        return CastleFortType.castle;
      default:
        return CastleFortType.palisade;
    }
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
        return '${_milhar(400 + 100 * r)} habitantes';
      case CivilizationType.city:
        final thousands = r == 6 ? 6 + _dados.rollDice(1, 4) : r + 1;
        return '${_milhar(thousands * 1000)} habitantes';
      case CivilizationType.metropolis:
        final tenThousands = r == 6 ? 6 + _dados.rollDice(1, 4) : r;
        return '${_milhar(tenThousands * 10000)} habitantes';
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
    return columns[type]![_row(roll)];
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
        return _specialRaces[_row(roll)];
    }
  }

  /// Gera descoberta ancestral com detalhamento completo (Tabela 4.4)
  AncestralDiscovery generateDetailedAncestralDiscovery() =>
      generateDetailedAncestralDiscoveryImpl(this);

  /// Gera ruína com detalhamento completo (Tabela 4.5)
  Ruin generateDetailedRuin() => generateDetailedRuinImpl(this);

  /// Gera relíquia com detalhamento completo (Tabela 4.6)
  Relic generateDetailedRelic() => generateDetailedRelicImpl(this);

  /// Gera objeto com detalhamento completo (Tabela 4.8)
  Object generateDetailedObject() => generateDetailedObjectImpl(this);

  /// Gera vestígio com detalhamento completo (Tabela 4.9)
  Vestige generateDetailedVestige() => generateDetailedVestigeImpl(this);

  /// Gera ossada com detalhamento completo (Tabela 4.11)
  Ossuary generateDetailedOssuary() => generateDetailedOssuaryImpl(this);

  /// Gera item mágico com detalhamento completo (Tabela 4.12)
  MagicalItem generateDetailedMagicalItem() =>
      generateDetailedMagicalItemImpl(this);

  /// Gera covil com detalhamento completo (Tabela 4.13)
  Lair generateDetailedLair({required HexTerrain terrain}) =>
      generateDetailedLairImpl(this, terrain: terrain);

  /// Gera rios, estradas e ilhas com detalhamento completo (Tabela 4.25)
  RiversRoadsIslands generateDetailedRiversRoadsIslands() =>
      generateDetailedRiversRoadsIslandsImpl(this);

  /// Gera castelo/forte com detalhamento completo (Tabela 4.30)
  CastleFort generateDetailedCastleFort({required HexTerrain terrain}) =>
      generateDetailedCastleFortImpl(this, terrain: terrain);

  /// Gera templo/santuário com detalhamento completo (Tabelas 4.33-4.37)
  TempleSanctuary generateDetailedTempleSanctuary() =>
      generateDetailedTempleSanctuaryImpl(this);

  /// Gera perigo natural com detalhamento completo (Tabela 4.38)
  NaturalDanger generateDetailedNaturalDanger({required HexTerrain terrain}) =>
      generateNaturalDanger(terrain);

  /// Gera civilização com detalhamento completo (Tabela 4.39)
  Civilization generateDetailedCivilization() =>
      generateDetailedCivilizationImpl(this);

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

  // Métodos auxiliares para geração de descrições detalhadas
  String _generateDetailedAncestralDescription(
    AncestralThingType type,
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralState state,
    String guardianText,
  ) {
    return '''
Tipo: ${type.description}
Condição: ${_ancestralConditionText(condition, material, type)}
Estado: ${_ancestralStateText(state, type)}
Guardião: $guardianText
''';
  }

  String _generateDetailedAncestralDetails(
    AncestralThingType type,
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralState state,
    String guardianText,
  ) => _getAncestralDetails(type, condition, material, state, guardianText);

  /// Gera detalhes específicos baseados no tipo de descoberta ancestral
  Map<String, String?> _generateAncestralSpecificDetails(
    AncestralThingType type,
  ) {
    switch (type) {
      case AncestralThingType.ruins:
        return _generateRuinSpecificDetails();
      case AncestralThingType.relics:
        return _generateRelicSpecificDetails();
      case AncestralThingType.objects:
        return _generateObjectSpecificDetails();
      case AncestralThingType.vestiges:
        return _generateVestigeSpecificDetails();
      case AncestralThingType.ossuaries:
        return _generateOssuarySpecificDetails();
      case AncestralThingType.magicalItems:
        return _generateMagicalItemSpecificDetails();
    }
  }

  Map<String, String?> _generateRuinSpecificDetails() {
    final ruin = generateRuin();
    return {
      'type': ruin.type.description,
      'size': ruin.size,
      'condition': null,
      'power': null,
      'subtype': ruin.defenses,
    };
  }

  Map<String, String?> _generateRelicSpecificDetails() {
    final relic = generateRelic();
    return {
      'type': relic.type.description,
      'size': null,
      'condition': relic.description.substring(
        relic.type.description.length + 2,
      ),
      'power': null,
      'subtype': null,
    };
  }

  Map<String, String?> _generateObjectSpecificDetails() {
    final object = generateObject();
    return {
      'type': object.type.description,
      'size': null,
      'condition': null,
      'power': null,
      'subtype': object.subtype,
    };
  }

  Map<String, String?> _generateVestigeSpecificDetails() {
    final vestige = generateVestige();
    return {
      'type': vestige.type.description,
      'size': null,
      'condition': null,
      'power': null,
      'subtype': vestige.detail,
    };
  }

  Map<String, String?> _generateOssuarySpecificDetails() {
    final ossuary = generateOssuary();
    return {
      'type': ossuary.type.description,
      'size': ossuary.size,
      'condition': null,
      'power': null,
      'subtype': null,
    };
  }

  Map<String, String?> _generateMagicalItemSpecificDetails() {
    final item = generateMagicalItem();
    return {
      'type': item.type.description,
      'size': null,
      'condition': null,
      'power': item.power,
      'subtype': null,
    };
  }

  // removed unused: _generateDetailedCivilizationDetails

  // Métodos auxiliares para obter tipos e detalhes
  RuinType _getRuinType(int roll) {
    switch (roll) {
      case 1:
        return RuinType.house;
      case 2:
        return RuinType.village;
      case 3:
        return RuinType.city;
      case 4:
        return RuinType.fort;
      case 5:
        return RuinType.castle;
      case 6:
        return RuinType.temple;
      default:
        return RuinType.house;
    }
  }

  String _getRuinSizeWithRolls(int roll, RuinType type) {
    // Tabela 4.5 - Ruínas
    switch (type) {
      case RuinType.house:
        return _getHouseSize(roll);
      case RuinType.village:
        return _getVillageSize(roll);
      case RuinType.city:
        return _getCitySize(roll);
      case RuinType.fort:
        return _getFortSize(roll);
      case RuinType.castle:
        return _getCastleSize(roll);
      case RuinType.temple:
        return _getTempleSize(roll);
    }
  }

  String _getHouseSize(int roll) {
    // Tabela 4.5 - Coluna "Casa"
    switch (roll) {
      case 1:
        return 'Cabana';
      case 2:
        return 'Casebre';
      case 3:
        return 'Casa grande';
      case 4:
        return 'Mansão';
      case 5:
        return 'Fazenda';
      case 6:
        return 'Palácio';
      default:
        return 'Casa';
    }
  }

  String _getVillageSize(int roll) {
    // Tabela 4.5 - Coluna "Vila"
    switch (roll) {
      case 1:
        final houses = _dados.rollDice(2, 4);
        return '$houses casas';
      case 2:
        final houses = _dados.rollDice(2, 6);
        return '$houses casas';
      case 3:
        final houses = _dados.rollDice(4, 4);
        return '$houses casas';
      case 4:
        final houses = _dados.rollDice(4, 6);
        return '$houses casas';
      case 5:
        final houses = _dados.rollDice(4, 8);
        return '$houses casas';
      case 6:
        final houses = _dados.rollDice(8, 6);
        return '$houses casas';
      default:
        final houses = _dados.rollDice(2, 4);
        return '$houses casas';
    }
  }

  String _getCitySize(int roll) {
    // Tabela 4.5 - Coluna "Cidade"
    switch (roll) {
      case 1:
        final houses = _dados.rollDice(10, 6);
        return '$houses casas';
      case 2:
        final houses = _dados.rollDice(20, 6);
        return '$houses casas';
      case 3:
        final houses = _dados.rollDice(10, 6);
        return '$houses casas + paliçada';
      case 4:
        final houses = _dados.rollDice(20, 6);
        return '$houses casas + muralha';
      case 5:
        final houses = _dados.rollDice(30, 6);
        return '$houses casas + muralha';
      case 6:
        final houses = _dados.rollDice(30, 6);
        return '$houses casas + muralha + forte';
      default:
        final houses = _dados.rollDice(10, 6);
        return '$houses casas';
    }
  }

  String _getFortSize(int roll) {
    // Tabela 4.5 - Coluna "Forte"
    switch (roll) {
      case 1:
        return 'Torre';
      case 2:
        return 'Torre + muralha';
      case 3:
        return 'Forte pequeno';
      case 4:
        return 'Forte + torre';
      case 5:
        return 'Forte + 2 torres';
      case 6:
        return 'Forte + 2 torres + muralha';
      default:
        return 'Forte';
    }
  }

  String _getCastleSize(int roll) {
    // Tabela 4.5 - Coluna "Castelo"
    switch (roll) {
      case 1:
        return 'Castelo + paliçada';
      case 2:
        return 'Castelo + paliçada + fosso';
      case 3:
        return 'Castelo + 2 torres + paliçada + fosso';
      case 4:
        return 'Castelo + 4 torres + paliçada + fosso';
      case 5:
        return 'Castelo + 4 torres + muralha + fosso';
      case 6:
        return 'Castelo + 6 torres + 2 muralhas + fosso';
      default:
        return 'Castelo';
    }
  }

  String _getTempleSize(int roll) {
    // Tabela 4.5 - Coluna "Templo"
    switch (roll) {
      case 1:
        return 'Pequeno altar';
      case 2:
        return 'Santuário';
      case 3:
        return 'Igreja pequena';
      case 4:
        return 'Igreja grande';
      case 5:
        return 'Catedral';
      case 6:
        return 'Mosteiro';
      default:
        return 'Templo';
    }
  }

  RelicType _getRelicType(int roll) {
    switch (roll) {
      case 1:
        return RelicType.tools;
      case 2:
        return RelicType.mechanisms;
      case 3:
        return RelicType.tombs;
      case 4:
        return RelicType.armors;
      case 5:
        return RelicType.weapons;
      case 6:
        return RelicType.containers;
      default:
        return RelicType.tools;
    }
  }

  ObjectType _getObjectType(int roll) {
    switch (roll) {
      case 1:
        return ObjectType.utensils;
      case 2:
        return ObjectType.clothes;
      case 3:
        return ObjectType.furniture;
      case 4:
        return ObjectType.toys;
      case 5:
        return ObjectType.vehicles;
      case 6:
        return ObjectType.books;
      default:
        return ObjectType.utensils;
    }
  }

  String _getObjectSubtype(ObjectType type, int roll) {
    switch (type) {
      case ObjectType.utensils:
        switch (roll) {
          case 1:
            return 'Talheres';
          // "Para costura" etc. completam "Utensílios" (4.8, p. 52).
          case 2:
            return 'Utensílios para costura';
          case 3:
            return 'Utensílios para escrever';
          case 4:
            return 'Instrumento musical';
          case 5:
            return 'Utensílios para navegação';
          case 6:
            return 'Utensílios para primeiros socorros';
          default:
            return 'Talheres';
        }
      case ObjectType.clothes:
        switch (roll) {
          case 1:
            return 'Túnicas e camisas';
          case 2:
            return 'Roupas de cama';
          case 3:
            return 'Roupas íntimas';
          case 4:
            return 'Traje de exploração';
          case 5:
            return 'Trajes para inverno';
          case 6:
            return 'Trajes nobres';
          default:
            return 'Túnicas e camisas';
        }
      case ObjectType.furniture:
        switch (roll) {
          case 1:
            return 'Trono';
          case 2:
            return 'Cama';
          case 3:
            return 'Mesa';
          case 4:
            return 'Cofre';
          // "Vários gigantes/em miniatura" completam "Móveis" (4.8).
          case 5:
            return 'Vários móveis gigantes';
          case 6:
            return 'Vários móveis em miniatura';
          default:
            return 'Trono';
        }
      case ObjectType.toys:
        switch (roll) {
          case 1:
            return 'Boneca de pano';
          case 2:
            return 'Boneca de louça';
          case 3:
            return 'Cavalo de madeira';
          case 4:
            return 'Soldado de chumbo';
          case 5:
            return 'Arma de madeira';
          case 6:
            return 'Jogo de tabuleiro';
          default:
            return 'Boneca de pano';
        }
      case ObjectType.vehicles:
        switch (roll) {
          case 1:
            return 'Carroça';
          case 2:
            return 'Carruagem';
          case 3:
            return 'Sela e arreio de cavalo';
          case 4:
            return 'Barcaça';
          case 5:
            return 'Canoa';
          case 6:
            return 'Balão';
          default:
            return 'Carroça';
        }
      case ObjectType.books:
        switch (roll) {
          case 1:
            return 'Mapa de tesouro';
          case 2:
            return 'Dicionário de 2 idiomas';
          case 3:
            return 'Enciclopédia';
          case 4:
            return 'Romance picante';
          case 5:
            return 'Caderno com anotações';
          case 6:
            return 'Pergaminho mágico';
          default:
            return 'Mapa de tesouro';
        }
    }
  }

  VestigeType _getVestigeType(int roll) {
    switch (roll) {
      case 1:
        return VestigeType.religious;
      case 2:
        return VestigeType.signs;
      case 3:
        return VestigeType.ancient;
      case 4:
        return VestigeType.source;
      case 5:
        return VestigeType.structure;
      case 6:
        return VestigeType.paths;
      default:
        return VestigeType.religious;
    }
  }

  String _getVestigeDetail(VestigeType type, int roll) {
    switch (type) {
      case VestigeType.religious:
        switch (roll) {
          case 1:
            return 'Pirâmide';
          case 2:
            return 'Observatório lunar';
          case 3:
            return 'Círculo de pedra';
          case 4:
            return 'Monolito';
          case 5:
            return 'Totem';
          case 6:
            return 'Altar';
          default:
            return 'Pirâmide';
        }
      case VestigeType.signs:
        switch (roll) {
          case 1:
            return 'Marco de fronteira';
          case 2:
            return 'Aviso de água potável';
          case 3:
            return 'Perigo. Monstros';
          case 4:
            return 'Refúgio seguro';
          case 5:
            return 'Magia à frente';
          case 6:
            return 'Perigo. Vá embora';
          default:
            return 'Marco de fronteira';
        }
      case VestigeType.ancient:
        switch (roll) {
          case 1:
            return 'Pontas de flecha';
          case 2:
            return 'Ídolo monstruoso';
          case 3:
            return 'Desenhos rupestres';
          case 4:
            return 'Artesanato de ossos';
          case 5:
            return 'Cestos de palha';
          case 6:
            return 'Cerâmica';
          default:
            return 'Pontas de flecha';
        }
      case VestigeType.source:
        final sourceType = _getSourceType(roll);
        final waterType = _getSourceWaterType(_dados.rollDice(1, 6));
        return '$sourceType ($waterType)';
      case VestigeType.structure:
        switch (roll) {
          case 1:
            return 'Dique';
          case 2:
            return 'Muro';
          case 3:
            return 'Moinho';
          case 4:
            return 'Aqueduto';
          case 5:
            return 'Mina abandonada';
          case 6:
            return 'Escadaria';
          default:
            return 'Dique';
        }
      case VestigeType.paths:
        switch (roll) {
          case 1:
            return 'Trilha';
          case 2:
            return 'Trilhos';
          case 3:
            return 'Caminho pavimentado';
          case 4:
            return 'Ponte de madeira';
          case 5:
            return 'Ponte de pedras';
          case 6:
            return 'Ponte de cordas';
          default:
            return 'Trilha';
        }
    }
  }

  OssuaryType _getOssuaryType(int roll) {
    switch (roll) {
      case 1:
        return OssuaryType.small;
      case 2:
        return OssuaryType.humanoid;
      case 3:
        return OssuaryType.medium;
      case 4:
        return OssuaryType.large;
      case 5:
        return OssuaryType.colossal;
      case 6:
        return OssuaryType.special;
      default:
        return OssuaryType.small;
    }
  }

  // Método removido - implementação incorreta da tabela 4.11
  // A tabela 4.11 usa tipo (coluna 1) e depois tamanho específico (colunas 2-7)

  MagicalItemType _getMagicalItemType(int roll) {
    switch (roll) {
      case 1:
        return MagicalItemType.weapons;
      case 2:
        return MagicalItemType.armors;
      case 3:
        return MagicalItemType.potions;
      case 4:
        return MagicalItemType.rings;
      case 5:
        return MagicalItemType.staves;
      case 6:
        return MagicalItemType.others;
      default:
        return MagicalItemType.weapons;
    }
  }

  String _getMagicalItemPowerWithRolls(int roll, MagicalItemType type) {
    switch (type) {
      case MagicalItemType.weapons:
        return _getMagicalWeaponPower(roll);
      case MagicalItemType.armors:
        return _getMagicalArmorPower(roll);
      case MagicalItemType.potions:
        return _getMagicalPotionPower(roll);
      case MagicalItemType.rings:
        return _getMagicalRingPower(roll);
      case MagicalItemType.staves:
        return _getMagicalStaffPower(roll);
      case MagicalItemType.others:
        return _getMagicalOtherPower(roll);
    }
  }

  String _getMagicalWeaponPower(int roll) {
    switch (roll) {
      case 1:
        return 'Espada Longa -1 Amaldiçoada (Caótica)';
      case 2:
        return 'Espada Longa +1';
      case 3:
        return 'Espada Longa +2';
      case 4:
        return 'Adaga +1';
      case 5:
        return 'Machado de Batalha +1';
      case 6:
        return 'Flechas +1 (10 unidades)';
      default:
        return 'Arma mágica';
    }
  }

  String _getMagicalArmorPower(int roll) {
    switch (roll) {
      case 1:
        return 'Armadura -1 Amaldiçoada (Caótica)';
      case 2:
        return 'Armadura Acolchoada +1';
      case 3:
        return 'Armadura de Couro +1';
      case 4:
        return 'Armadura de Couro Batido +1';
      case 5:
        return 'Cota de Malha +1';
      case 6:
        return 'Escudo +1';
      default:
        return 'Armadura mágica';
    }
  }

  String _getMagicalPotionPower(int roll) {
    switch (roll) {
      case 1:
        return 'Poção Amaldiçoada (Caótica)';
      case 2:
        return 'Poção de Cura';
      case 3:
        return 'Poção da Diminuição';
      case 4:
        return 'Poção da Forma Gasosa';
      case 5:
        return 'Poção da Força Gigante';
      case 6:
        return 'Venenos';
      default:
        return 'Poção mágica';
    }
  }

  String _getMagicalRingPower(int roll) {
    switch (roll) {
      case 1:
        return 'Anel Amaldiçoado';
      case 2:
        return 'Anel de Proteção +1';
      case 3:
        return 'Anel do Controle de Animais';
      case 4:
        return 'Anel da Regeneração';
      case 5:
        return 'Anel da Invisibilidade';
      case 6:
        // Jogue 2 vezes nesta tabela
        final roll1 = _dados.rollDice(1, 6);
        final roll2 = _dados.rollDice(1, 6);
        final item1 = _getMagicalRingPower(roll1);
        final item2 = _getMagicalRingPower(roll2);
        return '$item1 e $item2';
      default:
        return 'Anel mágico';
    }
  }

  String _getMagicalStaffPower(int roll) {
    switch (roll) {
      case 1:
        return 'Varinha de Detecção de Magia';
      case 2:
        return 'Varinha de Paralisação';
      case 3:
        return 'Varinha de Bolas de Fogo';
      case 4:
        return 'Cajado da Cura';
      case 5:
        return 'Cajado de Ataque';
      case 6:
        return 'Bastão do Cancelamento';
      default:
        return 'Varinha mágica';
    }
  }

  String _getMagicalOtherPower(int roll) {
    switch (roll) {
      case 1:
        return 'Sacola Devoradora (Caótica)';
      case 2:
        return 'Bola de Cristal';
      case 3:
        return 'Manto Élfico';
      case 4:
        return 'Botas Élficas';
      case 5:
        return 'Manoplas da Força do Ogro';
      case 6:
        // Jogue 2 vezes nesta tabela
        final roll1 = _dados.rollDice(1, 6);
        final roll2 = _dados.rollDice(1, 6);
        final item1 = _getMagicalOtherPower(roll1);
        final item2 = _getMagicalOtherPower(roll2);
        return '$item1 e $item2';
      default:
        return 'Item mágico';
    }
  }

  String _getMagicalItemDetailsWithRolls(MagicalItemType type, String power) {
    return """
Detalhes do Item Mágico:
• Tipo: ${type.description}
• Item: $power

Tabelas Utilizadas:
• Tabela 4.12: Itens Mágicos
• LB2: para desdobramentos mágicos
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

  /// Coluna Idade da 4.31 e da 4.33 (Guia Ermos p. 68 e 70).
  String _getCastleFortAge(int roll, {bool feminine = false}) {
    final built = feminine ? 'Construída' : 'Construído';
    switch (roll) {
      case 1:
        return 'Obra terminará em '
            '${_qtd(_dados.rollDice(1, 6), 'ano', 'anos')}';
      case 2:
        return '$built há ${_dados.rollDice(1, 10) + 5} anos';
      case 3:
        return '$built há ${_dados.rollDice(1, 4) + 1} décadas';
      case 4:
        return '$built há '
            '${_qtd(_dados.rollDice(1, 4), 'século', 'séculos')}';
      case 5:
        return '$built há ${_dados.rollDice(1, 6) + 4} séculos';
      default:
        return '$built em eras ancestrais';
    }
  }

  /// Coluna Condições da 4.31 e Condição da 4.33.
  String _getCastleFortCondition(int roll, {bool feminine = false}) {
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
        return feminine ? 'Bem conservada' : 'Bem conservado';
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
      default:
        return 'Mago de nível ${_dados.rollDice(1, 4) + 10}';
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
        final count = _dados.rollDice(2, 6) * 10;
        return '$count soldados';
    }
  }

  /// Coluna Especial da 4.31 (Guia Ermos p. 68).
  String _getCastleFortSpecial(int roll, {bool feminine = false}) {
    switch (roll) {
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
            'de ${_qtd(floors, 'andar', 'andares')}';
      default:
        return 'Nenhum';
    }
  }

  /// Rumores da coluna Tipo da 4.30 (Guia Ermos p. 67). "Rumores Falsos:
  /// transforme metade dos rumores obtidos em rumores falsos."
  String _getCastleFortRumors(int roll) {
    final n = switch (roll) {
      3 => _dados.rollDice(1, 3),
      4 || 5 => _dados.rollDice(1, 3) + 1,
      6 => _dados.rollDice(1, 4) + 1,
      _ => 0,
    };
    return n == 0 ? 'Nenhum' : _qtd(n, 'rumor', 'rumores');
  }

  /// Guardião já garantido pela tabela de origem ("Abandonado com Guardião",
  /// Liderança "Guardião" da 4.35). A A1.1 só escolhe o tipo, então a linha
  /// "Nenhum" não vale aqui: o 1 é rolado de novo (Guia Ermos p. 71 e 76).
  String _generateGuardian() {
    var roll = _dados.rollDice(1, 6);
    while (roll == 1) {
      roll = _dados.rollDice(1, 6);
    }
    return generateGuardian(_getGuardianType(roll)).description;
  }

  /// Tabela 4.36 (Guia Ermos p. 71): alinhamento com 1 ou 2 aspectos,
  /// aparência ("Animal…" detalhado na coluna seguinte) e descrição.
  String _generateAncientDeity() {
    final alignmentRoll = _dados.rollDice(1, 6);
    final appearance = _getAncientDeityAppearance(
      _dados.rollDice(1, 6),
      _dados.rollDice(1, 6),
    );
    final description = _getAncientDeityDescription(
      _dados.rollDice(1, 6),
    );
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
    return alignments[_row(roll)];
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

  /// Gera um guardião baseado no tipo
  Guardian generateGuardian(GuardianType type) {
    switch (type) {
      case GuardianType.none:
        return Guardian(
          type: type,
          description: 'Nenhum guardião presente',
          details: 'O local não possui proteção ativa.',
        );
      case GuardianType.traps:
        return _generateTrapGuardian();
      case GuardianType.giants:
        return _generateGiantGuardian();
      case GuardianType.undead:
        return _generateUndeadGuardian();
      case GuardianType.others:
        return _generateOtherGuardian();
      case GuardianType.dragons:
        return _generateDragonGuardian();
    }
  }

  /// Armadilha da A1.1 (Guia Ermos p. 76), com o dano da própria tabela. O
  /// dano fica em notação de dados: é rolado quando a armadilha dispara.
  Guardian _generateTrapGuardian() {
    final trap = _getTrapType(_dados.rollDice(1, 6));
    final damage = _getTrapDamage(trap);
    return Guardian(
      type: GuardianType.traps,
      description: '${trap.description} ($damage)',
      details: 'Dano: $damage\n${_getTrapDetails(trap)}',
    );
  }

  /// Gigante da A1.1.
  Guardian _generateGiantGuardian() {
    final giant = _getGiantType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.giants,
      description: giant.description,
      details: _getGiantDetails(giant),
    );
  }

  /// Morto-vivo da A1.1.
  Guardian _generateUndeadGuardian() {
    final undead = _getUndeadType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.undead,
      description: undead.description,
      details: _getUndeadDetails(undead),
    );
  }

  /// Coluna Outros da A1.1.
  Guardian _generateOtherGuardian() {
    final other = _getOtherGuardianType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.others,
      description: other.description,
      details: _getOtherGuardianDetails(other),
    );
  }

  /// Dragão da A1.1.
  Guardian _generateDragonGuardian() {
    final dragon = _getDragonType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.dragons,
      description: dragon.description,
      details: _getDragonDetails(dragon),
    );
  }

  /// Obtém o tipo de armadilha baseado na rolagem
  TrapType _getTrapType(int roll) {
    switch (roll) {
      case 1:
        return TrapType.poisonedDarts;
      case 2:
        return TrapType.pitWithStakes;
      case 3:
        return TrapType.fallingBlock;
      case 4:
        return TrapType.hiddenGuillotine;
      case 5:
        return TrapType.acidSpray;
      case 6:
        return TrapType.retractableCeiling;
      default:
        return TrapType.poisonedDarts;
    }
  }

  /// Dano da A1.1 (Guia Ermos p. 76), na notação do livro.
  String _getTrapDamage(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return '1d6 dardos de 1d4 de dano cada';
      case TrapType.pitWithStakes:
        return '2d6 de dano';
      case TrapType.fallingBlock:
        return '1d10 de dano';
      case TrapType.hiddenGuillotine:
        return '1d8 de dano';
      case TrapType.acidSpray:
        return '1d4 de dano ácido';
      case TrapType.retractableCeiling:
        return 'morte';
    }
  }

  /// Descrição das armadilhas do LB1 (Cap. 9, p. 147).
  String _getTrapDetails(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return 'Dardos saem das paredes; o veneno faz o que o Mestre '
            'decidir.';
      case TrapType.pitWithStakes:
        return 'O chão se abre sobre estacas afiadas. Com 1-2 em 1d6 não há '
            'estacas: o buraco desce a um nível inferior.';
      case TrapType.fallingBlock:
        return 'Um bloco cai do teto sobre quem passa.';
      case TrapType.hiddenGuillotine:
        return 'Uma lâmina escondida desce de repente.';
      case TrapType.acidSpray:
        return 'Atinge todos até 6 metros da armadilha.';
      case TrapType.retractableCeiling:
        return 'O teto desce até esmagar todos na sala. Um Ladrão precisa '
            'Desarmar Armadilhas, ou todos morrem em até 1d8 turnos.';
    }
  }

  /// Obtém o tipo de gigante baseado na rolagem
  GiantType _getGiantType(int roll) {
    switch (roll) {
      case 1:
        return GiantType.ettin;
      case 2:
        return GiantType.hillGiant;
      case 3:
        return GiantType.mountainGiant;
      case 4:
        return GiantType.stormGiant;
      case 5:
        return GiantType.fireGiant;
      case 6:
        return GiantType.iceGiant;
      default:
        return GiantType.ettin;
    }
  }

  /// Obtém os detalhes do gigante
  String _getGiantDetails(GiantType giant) {
    switch (giant) {
      case GiantType.ettin:
        return 'Criatura com duas cabeças, força bruta e resistência.';
      case GiantType.hillGiant:
        return 'Gigante das colinas, usa clavas e pedras como armas.';
      case GiantType.mountainGiant:
        return 'Gigante das montanhas, resistente ao frio e à altitude.';
      case GiantType.stormGiant:
        return 'Gigante das tempestades, controla raios e trovões.';
      case GiantType.fireGiant:
        return 'Gigante do fogo, imune ao calor e usa armas flamejantes.';
      case GiantType.iceGiant:
        return 'Gigante do gelo, imune ao frio e usa armas congelantes.';
    }
  }

  /// Obtém o tipo de morto-vivo baseado na rolagem
  UndeadType _getUndeadType(int roll) {
    switch (roll) {
      case 1:
        return UndeadType.specter;
      case 2:
        return UndeadType.ghost;
      case 3:
        return UndeadType.banshee;
      case 4:
        return UndeadType.mummy;
      case 5:
        return UndeadType.vampire;
      case 6:
        return UndeadType.lich;
      default:
        return UndeadType.specter;
    }
  }

  /// Obtém os detalhes do morto-vivo
  String _getUndeadDetails(UndeadType undead) {
    switch (undead) {
      case UndeadType.specter:
        return 'Espírito incorpóreo que pode atravessar paredes e drenar vida.';
      case UndeadType.ghost:
        return 'Alma atormentada que assombra o local de sua morte.';
      case UndeadType.banshee:
        return 'Espírito feminino que grita e causa terror.';
      case UndeadType.mummy:
        return 'Cadáver preservado com poderes mágicos.';
      case UndeadType.vampire:
        return 'Morto-vivo que se alimenta de sangue e tem poderes sobrenaturais.';
      case UndeadType.lich:
        return 'Mago morto-vivo que mantém seus poderes mágicos.';
    }
  }

  /// Obtém o tipo de outro guardião baseado na rolagem
  OtherGuardianType _getOtherGuardianType(int roll) {
    switch (roll) {
      case 1:
        return OtherGuardianType.cerberus;
      case 2:
        return OtherGuardianType.sphinx;
      case 3:
        return OtherGuardianType.efreeti;
      case 4:
        return OtherGuardianType.ironGolem;
      case 5:
        return OtherGuardianType.blackPudding;
      case 6:
        return OtherGuardianType.shoggoth;
      default:
        return OtherGuardianType.cerberus;
    }
  }

  /// Obtém os detalhes do outro guardião
  String _getOtherGuardianDetails(OtherGuardianType other) {
    switch (other) {
      case OtherGuardianType.cerberus:
        return 'Cão de três cabeças que guarda portais e entradas.';
      case OtherGuardianType.sphinx:
        return 'Criatura mística que propõe enigmas e desafios.';
      case OtherGuardianType.efreeti:
        return 'Gênio do fogo com poderes mágicos poderosos.';
      case OtherGuardianType.ironGolem:
        return 'Construto de ferro imune à magia e muito resistente.';
      case OtherGuardianType.blackPudding:
        return 'Massa viscosa que dissolve metal e carne.';
      case OtherGuardianType.shoggoth:
        return 'Criatura amorfa e alienígena de poder incomensurável.';
    }
  }

  /// Obtém o tipo de dragão baseado na rolagem
  DragonType _getDragonType(int roll) {
    switch (roll) {
      case 1:
        return DragonType.blueDragon;
      case 2:
        return DragonType.whiteDragon;
      case 3:
        return DragonType.goldDragon;
      case 4:
        return DragonType.blackDragon;
      case 5:
        return DragonType.greenDragon;
      case 6:
        return DragonType.redDragon;
      default:
        return DragonType.blueDragon;
    }
  }

  /// Obtém os detalhes do dragão
  String _getDragonDetails(DragonType dragon) {
    switch (dragon) {
      case DragonType.blueDragon:
        return 'Dragão azul que respira eletricidade e habita desertos.';
      case DragonType.whiteDragon:
        return 'Dragão branco que respira gelo e habita regiões frias.';
      case DragonType.goldDragon:
        return 'Dragão dourado, o mais sábio e poderoso dos dragões metálicos.';
      case DragonType.blackDragon:
        return 'Dragão negro que respira ácido e habita pântanos.';
      case DragonType.greenDragon:
        return 'Dragão verde que respira gás venenoso e habita florestas.';
      case DragonType.redDragon:
        return 'Dragão vermelho que respira fogo e é o mais agressivo.';
    }
  }

  /// Gera um guardião aleatório
  Guardian generateRandomGuardian() {
    final roll = _dados.rollDice(1, 6);
    final type = _getGuardianType(roll);
    return generateGuardian(type);
  }

  /// Obtém o tipo de guardião baseado na rolagem
  GuardianType _getGuardianType(int roll) {
    switch (roll) {
      case 1:
        return GuardianType.none;
      case 2:
        return GuardianType.traps;
      case 3:
        return GuardianType.giants;
      case 4:
        return GuardianType.undead;
      case 5:
        return GuardianType.others;
      case 6:
        return GuardianType.dragons;
      default:
        return GuardianType.none;
    }
  }

  String _getOssuarySizeByType(OssuaryType type, int roll) {
    switch (type) {
      case OssuaryType.small:
        return _getSmallOssuary(roll);
      case OssuaryType.humanoid:
        return _getHumanoidOssuary(roll);
      case OssuaryType.medium:
        return _getMediumOssuary(roll);
      case OssuaryType.large:
        return _getLargeOssuary(roll);
      case OssuaryType.colossal:
        return _getColossalOssuary(roll);
      case OssuaryType.special:
        return _getSpecialOssuary(roll);
    }
  }

  String _getSmallOssuary(int roll) {
    switch (roll) {
      case 1:
        return 'Halfling';
      case 2:
        return 'Anão';
      case 3:
        return 'Gnomo';
      case 4:
        return 'Drakold';
      case 5:
        return 'Goblin';
      case 6:
        return 'Kobold';
      default:
        return 'Halfling';
    }
  }

  String _getHumanoidOssuary(int roll) {
    switch (roll) {
      case 1:
        return 'Humano';
      case 2:
        return 'Humano';
      case 3:
        return 'Humano';
      case 4:
        return 'Humano';
      case 5:
        return 'Elfo';
      case 6:
        return 'Meio-elfo';
      default:
        return 'Humano';
    }
  }

  String _getMediumOssuary(int roll) {
    switch (roll) {
      case 1:
        return 'Elfo Drow';
      case 2:
        return 'Hobgoblin';
      case 3:
        return 'Homem Lagarto';
      case 4:
        return 'Orc';
      case 5:
        return 'Sibilante';
      case 6:
        return 'Troglodita';
      default:
        return 'Elfo Drow';
    }
  }

  String _getLargeOssuary(int roll) {
    switch (roll) {
      case 1:
        return 'Bugbear';
      case 2:
        return 'Centauro';
      case 3:
        return 'Ciclope';
      case 4:
        return 'Ettin';
      case 5:
        return 'Gnoll';
      case 6:
        return 'Ogro';
      default:
        return 'Bugbear';
    }
  }

  String _getColossalOssuary(int roll) {
    switch (roll) {
      case 1:
        return 'Gigante da Colina';
      case 2:
        return 'Gigante da Montanha';
      case 3:
        return 'Gigante da Tempestade';
      case 4:
        return 'Hidra';
      case 5:
        return 'Víbora Gigante';
      case 6:
        return 'Dragão';
      default:
        return 'Gigante da Colina';
    }
  }

  String _getSpecialOssuary(int roll) {
    switch (roll) {
      // Coluna Especial da 4.11 (Guia Ermos p. 54), concordando com
      // "ossadas".
      case 1:
        return 'Revestidas de metal';
      case 2:
        return 'Só os crânios';
      case 3:
        return 'De humanoides com asas';
      case 4:
        return 'Dentro de armaduras';
      case 5:
        return 'Incompletas';
      case 6:
        return 'Com tesouro do tipo B';
      default:
        return 'Revestidas de metal';
    }
  }

  // Tabela 4.10 - Detalhando Fontes
  String _getSourceType(int roll) {
    switch (roll) {
      case 1:
        return 'Chafariz';
      case 2:
        return 'Estátua de mulher';
      case 3:
        return 'Estátua monstruosa';
      case 4:
        return 'Nascente no chão';
      case 5:
        return 'Poço';
      case 6:
        return 'Gêiser';
      default:
        return 'Chafariz';
    }
  }

  String _getSourceWaterType(int roll) {
    switch (roll) {
      case 1:
      case 2:
      case 3:
      case 4:
        return 'Água potável';
      case 5:
        return 'Água contaminada com febre do esgoto';
      case 6:
        return 'Água envenenada';
      default:
        return 'Água potável';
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
    return '${_milhar(meters)} metros';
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
        detailSub = generateGuardian(
          GuardianType.values[detailSubRoll - 1],
        ).description;
      } else if (detailTypeRoll == 6 && detailSubRoll == 5) {
        final ruin = generateRuin();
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
