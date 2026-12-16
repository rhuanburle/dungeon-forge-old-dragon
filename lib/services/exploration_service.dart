import '../enums/exploration_enums.dart';
import '../models/exploration.dart';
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
String _calculateDiceFormulas(String text) {
  // Regex para encontrar padrões como "1d4+1", "2d6", "1d10+5", etc.
  final dicePattern = RegExp(r'(\d+)d(\d+)([+-]\d+)?');

  return text.replaceAllMapped(dicePattern, (match) {
    final quantity = int.parse(match.group(1)!);
    final sides = int.parse(match.group(2)!);
    final modifier = match.group(3) != null ? int.parse(match.group(3)!) : 0;

    // Calcular o resultado
    int result = 0;
    for (int i = 0; i < quantity; i++) {
      result += DiceRoller.rollStatic(1, sides);
    }
    result += modifier;

    return result.toString();
  });
}

/// Serviço responsável pela geração de descobertas de exploração dos Ermos
class ExplorationService {
  ExplorationService();

  /// Teste de Explorar (Guia Ermos p. 46 e 49): sempre 1 chance em 1d6 de
  /// descobrir algo no Hex. O tipo da descoberta sai da tabela 4.3, com 1d6
  /// em áreas totalmente selvagens ou 1d8 onde há presença de civilização.
  ExplorationResult exploreHex({required bool isWilderness}) {
    final roll = DiceRoller.rollStatic(1, 6);
    return exploreHexWithRolls(
      isWilderness: isWilderness,
      explorationRoll: roll,
      discoveryRoll: DiceRoller.rollStatic(1, isWilderness ? 6 : 8),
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
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
  );

  /// Versão determinística de [generateRuin].
  Ruin generateRuinWithRolls(int typeRoll, int columnRoll) {
    final type = _getRuinType(typeRoll);
    final size = _getRuinSizeWithRolls(columnRoll, type);
    return Ruin(
      type: type,
      description: '${type.description} encontrada',
      details: _getRuinDetailsWithRolls(type, size),
      size: size,
      defenses: _ruinDefensesFromCell(size),
    );
  }

  /// Gera relíquias (Tabelas 4.6 e 4.7, Guia Ermos p. 51-52).
  Relic generateRelic() => generateRelicWithRolls(
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
  );

  /// Versão determinística de [generateRelic]: tipo, item na coluna do tipo
  /// e complemento da 4.7 (usado só por armas, armaduras e recipientes).
  Relic generateRelicWithRolls(int typeRoll, int itemRoll, int complementRoll) {
    final type = _getRelicType(typeRoll);
    final item = _getRelicDetails(type, itemRoll);
    final condition = _relicComplement(type, complementRoll);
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
    final type = _getObjectType(DiceRoller.rollStatic(1, 6));
    final subtype = _getObjectSubtype(type, DiceRoller.rollStatic(1, 6));
    return Object(
      type: type,
      description: '${type.description} encontrado: $subtype',
      details: _formatAncestralItem('Objeto', type.description, subtype, [
        'Tabela 4.8: Objetos',
      ]),
      subtype: subtype,
    );
  }

  /// Gera vestígios (Tabelas 4.9 e 4.10, Guia Ermos p. 53).
  Vestige generateVestige() => generateVestigeWithRolls(
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
  );

  /// Versão determinística de [generateVestige].
  Vestige generateVestigeWithRolls(int typeRoll, int detailRoll) {
    final type = _getVestigeType(typeRoll);
    final detail = _getVestigeDetail(type, detailRoll);
    return Vestige(
      type: type,
      description: '${type.description} encontrado: $detail',
      details: _formatAncestralItem('Vestígio', type.description, detail, [
        'Tabela 4.9: Vestígios',
        if (type == VestigeType.source) 'Tabela 4.10: Detalhando Fontes',
      ]),
      detail: detail,
    );
  }

  /// Gera ossadas (Tabela 4.11, Guia Ermos p. 54).
  Ossuary generateOssuary() {
    final type = _getOssuaryType(DiceRoller.rollStatic(1, 6));
    final size = _getOssuarySizeByType(type, DiceRoller.rollStatic(1, 6));
    return Ossuary(
      type: type,
      description: '${type.description} encontradas: $size',
      details: _formatAncestralItem('Ossada', type.description, size, [
        'Tabela 4.11: Ossadas',
      ]),
      size: size,
    );
  }

  /// Gera itens mágicos (Tabela 4.12, Guia Ermos p. 54).
  MagicalItem generateMagicalItem() => generateMagicalItemWithRolls(
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
  );

  /// Versão determinística de [generateMagicalItem]: tipo e item na coluna
  /// do tipo.
  MagicalItem generateMagicalItemWithRolls(int typeRoll, int itemRoll) {
    final type = _getMagicalItemType(typeRoll);
    final power = _getMagicalItemPowerWithRolls(itemRoll, type);
    return MagicalItem(
      type: type,
      description: '${type.description} encontrado: $power',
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
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    terrain: terrain,
  );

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
    final entry = _getDungeonEntry(DiceRoller.rollStatic(1, 6));
    final floorsRoll = DiceRoller.rollStatic(1, 6);
    final levels = _getDungeonFloors(floorsRoll);
    final floorsText = _getDungeonFloorsDescription(floorsRoll, levels);
    final roomsRoll = DiceRoller.rollStatic(1, 6);
    final guardian = _getDungeonGuardian(DiceRoller.rollStatic(1, 6));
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
          'Masmorra com $levels ${levels == 1 ? 'andar' : 'andares'} e '
          '$totalRooms salas ($floorsText; ${roomsPerFloor.join(' + ')} '
          'salas por nível)',
      roomDetails: _generateRoomDetails(roomsPerFloor),
      floorsDescription: floorsText,
      roomsPerFloor: roomsPerFloor,
    );
  }

  /// Gera caverna (Tabelas 4.16 e 4.17, Guia Ermos p. 57-58). Entrada e
  /// morador usam um 1d6 cada (uma rolagem por coluna; o livro não diz
  /// que as colunas são ligadas). As câmaras são abertas até todas as
  /// direções terminarem em "Sem saída" (p. 56).
  Cave generateCave() => _buildCave(
    _getCaveEntry(DiceRoller.rollStatic(1, 6)),
    _getCaveInhabitant(DiceRoller.rollStatic(1, 6)),
    _openCaveChambers(),
  );

  /// Caverna com linha fixa para entrada e morador (para testes). Se
  /// [inhabitantRoll] for omitido, usa a mesma linha.
  Cave generateCaveWithRoll(int entryRoll, [int? inhabitantRoll]) => _buildCave(
    _getCaveEntry(entryRoll),
    _getCaveInhabitant(inhabitantRoll ?? entryRoll),
    _openCaveChambers(),
  );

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

  Cave _buildCave(String entry, String inhabitant, List<String> chambers) {
    return Cave(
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

  ({String text, bool deadEnd, int newDirections}) _cavechamber(
    int typeRoll,
    int contentRoll,
    int specialRoll,
  ) {
    final type = _getCaveChamberType(typeRoll);
    var newDirections = 0;
    String content;
    if (contentRoll == 1) {
      content = _getCaveChamberSpecial(specialRoll);
      if (specialRoll == 6) {
        final match = RegExp(r'(\d+) novas').firstMatch(content);
        newDirections = int.parse(match!.group(1)!);
      }
    } else {
      content = _getCaveChamberContent(contentRoll);
    }
    return (
      text: '• Tipo de Câmara: $type | Conteúdo: $content',
      deadEnd: contentRoll >= 5,
      newDirections: newDirections,
    );
  }

  List<String> _openCaveChambers({int maxChambers = 20}) {
    final chambers = <String>[];
    var openDirections = 1;
    while (openDirections > 0 && chambers.length < maxChambers) {
      final chamber = _cavechamber(
        DiceRoller.rollStatic(1, 6),
        DiceRoller.rollStatic(1, 6),
        DiceRoller.rollStatic(1, 6),
      );
      chambers.add(chamber.text);
      if (chamber.deadEnd) openDirections--;
      openDirections += chamber.newDirections;
    }
    if (openDirections > 0) {
      chambers.add(
        '• Ainda há $openDirections direção(ões) aberta(s): continue na 4.17.',
      );
    }
    return chambers;
  }

  /// Gera toca (Tabelas 4.18, 4.19 e 4.20, Guia Ermos p. 58-59).
  Burrow generateBurrow() => generateBurrowWithRoll(
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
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
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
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
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
    DiceRoller.rollStatic(1, 6),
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
        : 'Não se aplica (só para o tipo Especial)';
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
      generateTribeWithRoll(terrain, DiceRoller.rollStatic(1, 6));

  /// Versão determinística de [generateTribe].
  Tribe generateTribeWithRoll(HexTerrain terrain, int roll) {
    final type = _getTribeType(terrain, roll);
    final members = _getTribeMembers(type);
    final soldiers = _getTribeSoldiers(type, members);
    final leaders = _getTribeLeaders(type);
    final religious = _getTribeReligious(type, members);
    final specials = _getTribeSpecials(type, members);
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
    typeRoll: DiceRoller.rollStatic(1, 6),
    directionRoll: DiceRoller.rollStatic(1, 6),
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

  /// Próximo trecho de um rio ou estrada já encontrado (coluna Continuação
  /// das tabelas 4.26/4.27; "Especial…" consulta a coluna Especial).
  String continueRiverOrRoad(RiversRoadsIslandsType type) {
    final roll = DiceRoller.rollStatic(1, 6);
    final continuation = type == RiversRoadsIslandsType.road
        ? _getRoadContinuation(roll)
        : _getRiverContinuation(roll);
    if (roll != 6) return continuation;
    final special = type == RiversRoadsIslandsType.road
        ? _getRoadSpecial(DiceRoller.rollStatic(1, 6))
        : _getRiverSpecial(DiceRoller.rollStatic(1, 6));
    return 'Especial: $special';
  }

  /// Gera castelo ou forte (Tabelas 4.30, 4.31 e 4.32, Guia Ermos p. 67-68).
  /// O terreno do Hex escolhe a coluna da 4.32 ("Outros ocupantes").
  CastleFort generateCastleFort({required HexTerrain terrain}) =>
      generateCastleFortWithRolls(
        terrain: terrain,
        typeRoll: DiceRoller.rollStatic(1, 6),
        columnRoll: DiceRoller.rollStatic(1, 6),
        ageRoll: DiceRoller.rollStatic(1, 6),
        conditionRoll: DiceRoller.rollStatic(1, 6),
        occupantsRoll: DiceRoller.rollStatic(1, 6),
        lordRoll: DiceRoller.rollStatic(1, 6),
        garrisonRoll: DiceRoller.rollStatic(1, 6),
        specialRoll: DiceRoller.rollStatic(1, 6),
        otherOccupantsRoll: DiceRoller.rollStatic(1, 6),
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
    final size = _calculateDiceFormulas(cell.$1);
    final defenses = _calculateDiceFormulas(cell.$2);

    final abandoned = occupantsRoll == 1;
    final occupants = occupantsRoll == 6
        ? _getOtherOccupantsByTerrain(terrain, otherOccupantsRoll)
        : (abandoned ? 'Abandonado' : 'Humanos');
    // "Castelos Abandonados não possuem Lordes nem Guarnição" (p. 68).
    final lord = abandoned
        ? 'Nenhum (castelo abandonado)'
        : _getCastleFortLord(lordRoll);
    final garrison = abandoned
        ? 'Nenhuma (castelo abandonado)'
        : _getCastleFortGarrison(garrisonRoll);
    final age = _getCastleFortAge(ageRoll);
    final condition = _getCastleFortCondition(conditionRoll);
    final special = _getCastleFortSpecial(specialRoll);
    final rumors = _getCastleFortRumors(typeRoll);

    return CastleFort(
      type: type,
      description:
          'Tipo: ${type.description}\nTamanho: $size\nDefesas: $defenses',
      details:
          '''
Detalhes do Castelo/Forte:
• Tipo: ${type.description}
• Tamanho: $size
• Defesas: $defenses
• Ocupantes: $occupants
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
  /// (tamanho, defesas). Guia Ermos p. 67.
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
      ('2 andares', 'A própria torre'),
      ('3 andares', 'A própria torre'),
      ('4 andares', 'A própria torre'),
      ('5 andares', 'A própria torre'),
      ('1d6+3 andares', 'A própria torre'),
      ('1d10+3 andares', 'A própria torre'),
    ],
    CastleFortType.fort: [
      ('Forte', '1 torre'),
      ('Forte', '2 torres'),
      ('Forte', '2 torres, 1 balestra'),
      ('Forte', '3 torres, 1 balestra, 1 fosso'),
      ('Forte', '4 torres, 1d3+1 balestra, 1 fosso, 1 muralha'),
      ('Forte', '4 torres, 1d3+1 balestra, 1 fosso, 1 muralha, 1 cidadela'),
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
    typeRoll: DiceRoller.rollStatic(1, 6),
    sizeRoll: DiceRoller.rollStatic(1, 6),
    ageRoll: DiceRoller.rollStatic(1, 6),
    conditionRoll: DiceRoller.rollStatic(1, 6),
    materialRoll: DiceRoller.rollStatic(1, 6),
    deityRoll: DiceRoller.rollStatic(1, 6),
    objectRoll: DiceRoller.rollStatic(1, 6),
    occupantsRoll: DiceRoller.rollStatic(1, 6),
    followersRoll: DiceRoller.rollStatic(1, 6),
    leadershipRoll: DiceRoller.rollStatic(1, 6),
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
    final size = _calculateDiceFormulas(_templeSizes[_row(sizeRoll)]);
    final age = _getCastleFortAge(ageRoll);
    final condition = _getCastleFortCondition(conditionRoll);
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
          '${type.description} ($size), dedicado a ${deity.split('\n').first}',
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

  /// 4.33, coluna Tamanho (Guia Ermos p. 70).
  static const _templeSizes = [
    '1 andar',
    '2 andares',
    '1d4 andares',
    '1 andar + 1 subterrâneo',
    '2 andares + 2 subterrâneos',
    '1d4 andares + 1d4 subterrâneos',
  ];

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
        return 'Caos: ${chaos[_row(DiceRoller.rollStatic(1, 6))]}';
      default:
        return 'Deus antigo\n${_generateAncientDeity()}';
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
        return 'Itens sagrados: ${items[_row(DiceRoller.rollStatic(1, 6))]}';
      case 3:
        return 'Mártir ou santos sepultados';
      case 4:
        return 'Criatura mística aprisionada';
      case 5:
        return 'Local sagrado: ${places[_row(DiceRoller.rollStatic(1, 6))]}';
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
      return '• Ocupantes: ${withGuardian ? 'Abandonado com Guardião' : 'Abandonado'}\n'
          '• Seguidores: Nenhum (abandonado)\n'
          '• Liderança: Nenhuma (abandonado)$guardian';
    }
    const followersDice = [1, 2, 3, 5, 7, 10];
    final followers =
        DiceRoller.rollStatic(followersDice[_row(followersRoll)], 6) * 10;
    final leadership = switch (leadershipRoll) {
      1 => 'Não há',
      2 => 'Clérigo de nível ${2 + DiceRoller.rollStatic(1, 4)}',
      3 => 'Clérigo de nível ${4 + DiceRoller.rollStatic(1, 6)}',
      4 => 'Clérigo de nível ${5 + DiceRoller.rollStatic(1, 6)}',
      5 => 'Clérigo de nível ${10 + DiceRoller.rollStatic(2, 6)}',
      _ => 'Guardião: ${_generateGuardian()}',
    };
    return '• Ocupantes: Religiosos\n'
        '• Seguidores: $followers\n'
        '• Liderança: $leadership';
  }

  /// Gera perigo natural (Tabela 4.38, Guia Ermos p. 73) no terreno do Hex,
  /// com as regras, desdobramentos e variações do Apêndice B.
  NaturalDanger generateNaturalDanger(HexTerrain terrain) =>
      generateNaturalDangerWithRoll(terrain, DiceRoller.rollStatic(1, 6));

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
    final roll = optionRoll ?? () => DiceRoller.rollStatic(1, 6);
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
    typeRoll: DiceRoller.rollStatic(1, 6),
    columnRoll: DiceRoller.rollStatic(1, 6),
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
        DiceRoller.rollStatic(1, 6),
      );
      isPovoado = settlementType == SettlementType.settlement;
      population = isPovoado
          ? '${DiceRoller.rollStatic(1, 10) * 10} habitantes'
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

    final tech = _getTechLevel(DiceRoller.rollStatic(1, 6));
    final appearance = _getAppearance(DiceRoller.rollStatic(1, 6));
    final alignment = _getAlignment(DiceRoller.rollStatic(1, 6));
    final ruler = _getRulerWithLevel(DiceRoller.rollStatic(1, 6));
    final race = _getDominantRace(DiceRoller.rollStatic(1, 6));
    final government = '$alignment - $ruler';
    final attitude = _getAttitude(DiceRoller.rollStatic(1, 6));
    final bigPlace =
        type == CivilizationType.city || type == CivilizationType.metropolis;
    final theme = bigPlace
        ? _getTemaCidade(DiceRoller.rollStatic(1, 6))
        : _getTemaPovoado(DiceRoller.rollStatic(1, 6));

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
    final type = _getSettlementType(DiceRoller.rollStatic(1, 6));
    return Settlement(
      type: type,
      description: type.description,
      details: _getSettlementDetailWithRoll(type, DiceRoller.rollStatic(1, 6)),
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

  /// Tabela 4.4: o "…Detalhe" só complementa as condições terminadas em
  /// "…" (linhas 1-3). Guia Ermos p. 50.
  bool _conditionNeedsMaterial(AncestralCondition condition) =>
      condition == AncestralCondition.partiallyCovered ||
      condition == AncestralCondition.totallyCovered ||
      condition == AncestralCondition.overgrown;

  String _ancestralConditionText(
    AncestralCondition condition,
    AncestralMaterial material,
  ) => _conditionNeedsMaterial(condition)
      ? '${condition.description} ${material.description.toLowerCase()}'
      : condition.description;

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
    return '${type.description}: ${_ancestralConditionText(condition, material)}, '
        '${state.description.toLowerCase()}. Guardião: $guardianText.';
  }

  String _getAncestralDetails(
    AncestralThingType type,
    AncestralCondition condition,
    AncestralMaterial material,
    AncestralState state,
    String guardianText,
  ) {
    final materialText = _conditionNeedsMaterial(condition)
        ? material.description
        : '— (a condição não pede complemento)';
    return '''
Detalhes da Descoberta Ancestral:
• Tipo Ancestral: ${type.description} (Tabela 4.4)
• Condição: ${_ancestralConditionText(condition, material)}
• Material: $materialText
• Estado Geral: ${state.description}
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

  String _relicComplement(RelicType type, int roll) {
    if (!_relicHasComplement(type)) {
      return 'Sem complemento (tabela 4.7 não se aplica)';
    }
    if (type == RelicType.containers) {
      return const [
        'totalmente vazio',
        'com comida estragada',
        'com comida conservada',
        'com bebida alcóolica',
        'com tesouro do tipo B',
        'com item mágico (LB2 para desdobramentos)',
      ][_row(roll)];
    }
    return const [
      'danificada e inutilizada',
      'danificada, mas reparável',
      'perfeitamente funcional',
      'de prata',
      'de mitral',
      'mágica (LB2 para desdobramentos)',
    ][_row(roll)];
  }

  String _relicItemText(String item, String complement) =>
      complement.startsWith('Sem complemento') ? item : '$item $complement';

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
${_relicHasComplement(type) ? '• Tabela 4.7: Detalhando Armas, Armaduras e Recipientes\n' : ''}""";
  }

  /// Converte uma rolagem de 1d6 no índice da linha (0-5).
  int _row(int roll) => (roll.clamp(1, 6)) - 1;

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
        return LairOccupation.halfOccupiedNests; // Ninhos têm chance diferente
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
        return DiceRoller.rollStatic(1, 4) + 1; // 1d4+1 andares
      case 6:
        return DiceRoller.rollStatic(1, 6) + 1; // 1d6+1 andares
      default:
        return 1;
    }
  }

  int _getDungeonRooms(int roll) {
    switch (roll) {
      case 1:
        return DiceRoller.rollStatic(1, 4);
      case 2:
        return DiceRoller.rollStatic(1, 4) + 1;
      case 3:
        return DiceRoller.rollStatic(1, 6) + 1;
      case 4:
        return DiceRoller.rollStatic(2, 6) + 2;
      case 5:
        return DiceRoller.rollStatic(3, 6) + 3;
      case 6:
        return DiceRoller.rollStatic(5, 6) + 5;
      default:
        return DiceRoller.rollStatic(1, 4);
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
        final type = _getRoomType(DiceRoller.rollStatic(1, 6));
        final content = _getRoomContent(DiceRoller.rollStatic(1, 6));
        final occurrence = _getRoomOccurrence(DiceRoller.rollStatic(1, 6));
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
        final specialRoll = DiceRoller.rollStatic(1, 6);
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
        return 'Armadilha (${trap.replaceFirst('Armadilhas: ', '')})';
      case 6:
        // Jogue na coluna Ocorrência - resolver automaticamente
        final occurrenceRoll = DiceRoller.rollStatic(1, 6);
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

  String _getCaveInhabitant(int roll) {
    switch (roll) {
      case 1:
        return '${DiceRoller.rollStatic(1, 10)} Fungo Pigmeu';
      case 2:
        return '${DiceRoller.rollStatic(1, 6)} Aranha Negra Gigante';
      case 3:
        return '${DiceRoller.rollStatic(1, 2)} Urso Pardo';
      case 4:
        return '${DiceRoller.rollStatic(1, 6)} Urso-Coruja';
      case 5:
        return '${DiceRoller.rollStatic(1, 4)} Ettin';
      case 6:
        return '1 Dragão';
      default:
        return '${DiceRoller.rollStatic(1, 10)} Fungo Pigmeu';
    }
  }

  String _getCaveChamberType(int roll) {
    switch (roll) {
      case 1:
        final width = DiceRoller.rollStatic(1, 10) + 10;
        final length = DiceRoller.rollStatic(1, 10) + 10;
        return 'Câmara larga ($width x $length metros)';
      case 2:
        // 1d6+1 x 1d6+1 metros: duas rolagens (Guia Ermos p. 58).
        final width = DiceRoller.rollStatic(1, 6) + 1;
        final length = DiceRoller.rollStatic(1, 6) + 1;
        return 'Câmara pequena ($width x $length metros)';
      case 3:
        return 'Corredor em curva para a esquerda (1 metro de diâmetro)';
      case 4:
        return 'Corredor em curva para a direita (1 metro de diâmetro)';
      case 5:
        final width = DiceRoller.rollStatic(1, 6) + 2;
        return 'Túnel estreito (${width * 10} cm de largura)';
      case 6:
        final height = DiceRoller.rollStatic(1, 6) + 2;
        return 'Túnel baixo (${height * 10} cm de altura)';
      default:
        final size = DiceRoller.rollStatic(1, 6) + 1;
        return 'Câmara pequena ($size x $size metros)';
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
        final depth = DiceRoller.rollStatic(3, 6) + 10;
        final width = DiceRoller.rollStatic(1, 4) + 2;
        return 'Fosso para baixo ($depth metros e $width metros de largura)';
      case 2:
        final height = DiceRoller.rollStatic(3, 6) + 10;
        final diameter = DiceRoller.rollStatic(1, 3);
        return 'Túnel para cima ($height metros e $diameter metros de diâmetro)';
      case 3:
        return 'Relíquias (tabela 4.6)';
      case 4:
        final width = DiceRoller.rollStatic(2, 6) + 1;
        return 'Riacho subterrâneo ($width metros de largura)';
      case 5:
        final depth = DiceRoller.rollStatic(1, 6) + 1;
        return 'Lago subterrâneo ($depth metros de profundidade)';
      case 6:
        final directions = DiceRoller.rollStatic(1, 3);
        return 'Encruzilhada para $directions novas direções';
      default:
        final depth = DiceRoller.rollStatic(3, 6) + 10;
        final width = DiceRoller.rollStatic(1, 4) + 2;
        return 'Fosso para baixo ($depth metros e $width metros de largura)';
    }
  }

  String _getBurrowEntry(int roll) {
    switch (roll) {
      case 1:
        final diameter = DiceRoller.rollStatic(2, 4) + 2;
        final depth = DiceRoller.rollStatic(3, 6) + 10;
        return 'Fenda Profunda no solo com $diameter metros de diâmetro e $depth metros de profundidade';
      case 2:
        final diameter = DiceRoller.rollStatic(1, 4) + 1;
        final depth = DiceRoller.rollStatic(1, 6) + 3;
        return 'Fenda Rasa no solo com $diameter metros de diâmetro e $depth metros de profundidade';
      case 3:
        final cells = DiceRoller.rollStatic(1, 10) * 3;
        return 'Colmeia Gigante em fenda na rocha com $cells células hexagonais';
      case 4:
        final cells = DiceRoller.rollStatic(1, 10) * 3;
        return 'Colmeia Gigante em túnel escavado com $cells células hexagonais';
      case 5:
        final diameter = DiceRoller.rollStatic(2, 4);
        final depth = DiceRoller.rollStatic(2, 6) + 2;
        return 'Toca Escavada na terra com $diameter metros de diâmetro e $depth metros de profundidade';
      case 6:
        final height = DiceRoller.rollStatic(1, 4) + 1;
        return 'Formigueiro Gigante com $height metros de altura';
      default:
        final diameter = DiceRoller.rollStatic(2, 4) + 2;
        final depth = DiceRoller.rollStatic(3, 6) + 10;
        return 'Fenda Profunda no solo com $diameter metros de diâmetro e $depth metros de profundidade';
    }
  }

  String _getBurrowOccupant(int entryRoll, int occupantRoll) {
    // Tabela 4.19 - Ocupantes das Tocas
    switch (entryRoll) {
      case 1: // Fenda Profunda
        switch (occupantRoll) {
          case 1:
            return 'Aranha Caçadora Gigante (${DiceRoller.rollStatic(1, 2)})';
          case 2:
            return 'Centopeia Gigante (${DiceRoller.rollStatic(2, 4)})';
          case 3:
            return 'Escorpião Gigante (${DiceRoller.rollStatic(1, 6)})';
          case 4:
            return 'Víbora Gigante (${DiceRoller.rollStatic(1, 4)})';
          case 5:
            return 'Aranha Negra Gigante (${DiceRoller.rollStatic(1, 3)})';
          case 6:
            return 'Lagarto Gigante (${DiceRoller.rollStatic(1, 3)})';
          default:
            return 'Aranha Caçadora Gigante (${DiceRoller.rollStatic(1, 2)})';
        }
      case 2: // Fenda Rasa
        switch (occupantRoll) {
          case 1:
            return 'Aranha Camufladora Gigante (${DiceRoller.rollStatic(1, 4)})';
          case 2:
            return 'Besouro de Fogo Gigante (${DiceRoller.rollStatic(1, 4)})';
          case 3:
            return 'Besouro Bombardeiro Gigante (${DiceRoller.rollStatic(1, 3)})';
          case 4:
            return 'Centopeia Gigante (${DiceRoller.rollStatic(2, 4)})';
          case 5:
            return 'Sapo Gigante (${DiceRoller.rollStatic(2, 6)})';
          case 6:
            return 'Rato Gigante (${DiceRoller.rollStatic(2, 8)})';
          default:
            return 'Aranha Camufladora Gigante (${DiceRoller.rollStatic(1, 4)})';
        }
      case 3: // Colmeia Gigante em fenda na rocha
      case 4: // Colmeia Gigante em túnel escavado
        switch (occupantRoll) {
          case 1:
            return 'Formiga Gigante (${DiceRoller.rollStatic(1, 6)})';
          case 2:
            return 'Mosca Gigante (${DiceRoller.rollStatic(2, 4)})';
          case 3:
            return 'Vespa Gigante (${DiceRoller.rollStatic(2, 4)})';
          case 4:
            return 'Stirge (${DiceRoller.rollStatic(1, 4)})';
          case 5:
            return 'Abelhas Assassinas (${DiceRoller.rollStatic(2, 4)})';
          case 6:
            return 'Aranha Negra Gigante (${DiceRoller.rollStatic(1, 3)})';
          default:
            return 'Formiga Gigante (${DiceRoller.rollStatic(1, 6)})';
        }
      case 5: // Toca Escavada na terra
        switch (occupantRoll) {
          case 1:
            return 'Aranha Peluda Gigante (${DiceRoller.rollStatic(1, 2)})';
          case 2:
            return 'Aranha Camufladora Gigante (${DiceRoller.rollStatic(1, 4)})';
          case 3:
            return 'Centopeia Gigante (${DiceRoller.rollStatic(2, 4)})';
          case 4:
            return 'Besouro Bombardeiro Gigante (${DiceRoller.rollStatic(1, 3)})';
          case 5:
            return 'Lagarto Gigante (${DiceRoller.rollStatic(1, 3)})';
          case 6:
            return 'Rato Gigante (${DiceRoller.rollStatic(2, 8)})';
          default:
            return 'Aranha Peluda Gigante (${DiceRoller.rollStatic(1, 2)})';
        }
      case 6: // Formigueiro Gigante
        switch (occupantRoll) {
          case 1:
            return 'Besouro de Fogo Gigante (${DiceRoller.rollStatic(1, 4)})';
          case 2:
            return 'Formiga Gigante (${DiceRoller.rollStatic(1, 6)})';
          case 3:
            return 'Escorpião Gigante (${DiceRoller.rollStatic(1, 6)})';
          case 4:
            return 'Aranha Negra Gigante (${DiceRoller.rollStatic(1, 3)})';
          case 5:
            return 'Aranha Peluda Gigante (${DiceRoller.rollStatic(1, 2)})';
          case 6:
            return 'Centopeia Gigante (${DiceRoller.rollStatic(2, 4)})';
          default:
            return 'Besouro de Fogo Gigante (${DiceRoller.rollStatic(1, 4)})';
        }
      default:
        return 'Ocupante da toca';
    }
  }

  String _getBurrowTreasure(int roll) {
    switch (roll) {
      case 1:
        return 'Nada Encontrado';
      case 2:
        return '${DiceRoller.rollStatic(1, 2)} Relíquias (tabela 4.6)';
      case 3:
        return '${DiceRoller.rollStatic(1, 3)} Relíquias (tabela 4.6)';
      case 4:
        return '${DiceRoller.rollStatic(1, 2)} Relíquias (tabela 4.6) + ${DiceRoller.rollStatic(1, 2)} Objetos (tabela 4.8)';
      case 5:
        return '${DiceRoller.rollStatic(1, 2)} Relíquias (tabela 4.6) + ${DiceRoller.rollStatic(1, 2)} Objetos (tabela 4.8) + ${DiceRoller.rollStatic(1, 2)} Ossadas (tabela 4.11)';
      case 6:
        return '${DiceRoller.rollStatic(1, 2)} Relíquias (tabela 4.6) + 1 Item Mágico (tabela 4.12)';
      default:
        return 'Nada Encontrado';
    }
  }

  String _getNestOwner(int roll) {
    switch (roll) {
      case 1:
        return '${DiceRoller.rollStatic(1, 6)} Águia Gigante';
      case 2:
        return '${DiceRoller.rollStatic(1, 6)} Pégaso';
      case 3:
        return '${DiceRoller.rollStatic(1, 4)} Wyvern';
      case 4:
        return '${DiceRoller.rollStatic(1, 4)} Grifo';
      case 5:
        return '${DiceRoller.rollStatic(1, 4)} Harpia';
      case 6:
        return '${DiceRoller.rollStatic(1, 4)} Mantícora';
      default:
        return '${DiceRoller.rollStatic(1, 6)} Águia Gigante';
    }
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
        return 'Contém ${DiceRoller.rollStatic(1, 3)} ovos';
      case 6:
        return 'Contém ${DiceRoller.rollStatic(1, 2)} filhotes';
      default:
        return 'Plataforma rochosa';
    }
  }

  String _getCampType(int roll) {
    switch (roll) {
      case 1:
        return '${DiceRoller.rollStatic(2, 4) * 10} Bandidos';
      case 2:
        return '${DiceRoller.rollStatic(3, 10) * 10} Bárbaros';
      case 3:
        return '${DiceRoller.rollStatic(2, 4)} Cultistas';
      case 4:
        return '${DiceRoller.rollStatic(7, 6)} Mercenários';
      case 5:
        return '${DiceRoller.rollStatic(2, 6)} Patrulha';
      case 6:
        return 'Especial';
      default:
        return '${DiceRoller.rollStatic(2, 4) * 10} Bandidos';
    }
  }

  /// Coluna Especial da 4.22. "…Jogue na tabela 4.23" vira uma tribo do
  /// terreno do Hex, quando conhecido.
  String _getCampSpecial(int roll, HexTerrain? terrain) {
    switch (roll) {
      case 1:
        return '${DiceRoller.rollStatic(2, 10) * 10} Elfos';
      case 2:
        return '${DiceRoller.rollStatic(4, 10) * 10} Anões';
      default:
        if (terrain == null) return 'Jogue na tabela 4.23';
        final type = _getTribeType(terrain, DiceRoller.rollStatic(1, 6));
        return '${_getTribeMembers(type)} $type (tabela 4.23, ${terrain.description})';
    }
  }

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
        return DiceRoller.rollStatic(6, 6);
      case 'Drakold':
      case 'Goblin':
      case 'Kobold':
        return DiceRoller.rollStatic(4, 10) * 10;
      case 'Gnoll':
      case 'Hobgoblin':
        return DiceRoller.rollStatic(2, 10) * 10;
      case 'Homem das Cavernas':
      case 'Orc':
        return DiceRoller.rollStatic(3, 10) * 10;
      case 'Homem Lagarto':
      case 'Trogloditas':
        return DiceRoller.rollStatic(1, 4) * 10;
      case 'Ogro':
        return DiceRoller.rollStatic(2, 10);
      case 'Sahuagin':
        return DiceRoller.rollStatic(4, 6);
      case 'Sibilantes':
        return DiceRoller.rollStatic(1, 6) * 10;
      default:
        return DiceRoller.rollStatic(2, 10) * 10;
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
    final roadType = _getRoadKind(DiceRoller.rollStatic(1, 6));
    return """
Detalhes da Estrada:
• Tipo: $roadType
• Direção (lados do Hex): $direction
• Ao seguir a estrada, use a coluna Continuação da 4.27 a cada novo Hex.

Tabelas Utilizadas:
• Tabela 4.25: Rios, Estradas ou Ilhas
• Tabela 4.27: Estradas
""";
  }

  String _getDetailedRiverInfo(String direction) {
    return """
Detalhes do Rio:
• Direção (lados do Hex): $direction
• Ao seguir o rio, use a coluna Continuação da 4.26 a cada novo Hex.

Tabelas Utilizadas:
• Tabela 4.25: Rios, Estradas ou Ilhas
• Tabela 4.26: Determinando Rios
""";
  }

  String _getDetailedIslandInfo() {
    final typeRoll = DiceRoller.rollStatic(1, 6);
    final type = _getIslandType(typeRoll);
    final size = _getIslandSize(typeRoll, 0);
    final details = _getIslandDetails(typeRoll, 0);
    return """
Detalhes da Ilha:
• Tipo: $type
• Tamanho: $size
• Detalhes: $details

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
        return '${400 + 100 * r} habitantes';
      case CivilizationType.city:
        final thousands = r == 6 ? 6 + DiceRoller.rollStatic(1, 4) : r + 1;
        return '${thousands * 1000} habitantes';
      case CivilizationType.metropolis:
        final tenThousands = r == 6 ? 6 + DiceRoller.rollStatic(1, 4) : r;
        return '${tenThousands * 10000} habitantes';
      case CivilizationType.settlement:
        return '${DiceRoller.rollStatic(1, 10) * 10} habitantes';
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
        return 'Ladrão de nível ${DiceRoller.rollStatic(1, 4) + 10}';
      case 4:
        return 'Guerreiro de nível ${DiceRoller.rollStatic(1, 6) + 10}';
      case 5:
        return 'Clérigo de nível ${DiceRoller.rollStatic(1, 4) + 10}';
      default:
        return 'Mago de nível ${DiceRoller.rollStatic(1, 4) + 10}';
    }
  }

  /// Colunas Raça Dominante e Especial da 4.41: 1-5 Humano, 6 Especial….
  String _getDominantRace(int roll) {
    if (roll <= 5) return 'Humano';
    return _getSpecialRace(DiceRoller.rollStatic(1, 6));
  }

  static const _specialRaces = ['Anões', 'Elfos', 'Halflings', 'Gnomos'];

  /// Coluna Especial. "Ignore os resultados 5 ou 6 quando jogar para
  /// determinar as raças especiais de um resultado Multirracial" (p. 74).
  String _getSpecialRace(int roll) {
    String pureRace() => _specialRaces[DiceRoller.rollStatic(1, 4) - 1];
    switch (roll) {
      case 5:
        return 'Multirracial (Humanos e ${pureRace()})';
      case 6:
        return 'Multirracial (${pureRace()} e ${pureRace()})';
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
        return 'Amaldiçoada ou chantageada por inimigos poderosos';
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
    final materialText = _conditionNeedsMaterial(condition)
        ? material.description
        : '—';
    return '''
Tipo: ${type.description}
Condição: ${_ancestralConditionText(condition, material)}
Material: $materialText
Estado: ${state.description}
Guardião: $guardianText
Rolagens: 1d6 em cada coluna (Tabela 4.4)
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
        final houses = DiceRoller.rollStatic(2, 4);
        return '$houses casas';
      case 2:
        final houses = DiceRoller.rollStatic(2, 6);
        return '$houses casas';
      case 3:
        final houses = DiceRoller.rollStatic(4, 4);
        return '$houses casas';
      case 4:
        final houses = DiceRoller.rollStatic(4, 6);
        return '$houses casas';
      case 5:
        final houses = DiceRoller.rollStatic(4, 8);
        return '$houses casas';
      case 6:
        final houses = DiceRoller.rollStatic(8, 6);
        return '$houses casas';
      default:
        final houses = DiceRoller.rollStatic(2, 4);
        return '$houses casas';
    }
  }

  String _getCitySize(int roll) {
    // Tabela 4.5 - Coluna "Cidade"
    switch (roll) {
      case 1:
        final houses = DiceRoller.rollStatic(10, 6);
        return '$houses casas';
      case 2:
        final houses = DiceRoller.rollStatic(20, 6);
        return '$houses casas';
      case 3:
        final houses = DiceRoller.rollStatic(10, 6);
        return '$houses casas + paliçada';
      case 4:
        final houses = DiceRoller.rollStatic(20, 6);
        return '$houses casas + muralha';
      case 5:
        final houses = DiceRoller.rollStatic(30, 6);
        return '$houses casas + muralha';
      case 6:
        final houses = DiceRoller.rollStatic(30, 6);
        return '$houses casas + muralha + forte';
      default:
        final houses = DiceRoller.rollStatic(10, 6);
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
          case 2:
            return 'Para costura';
          case 3:
            return 'Para escrever';
          case 4:
            return 'Instrumento musical';
          case 5:
            return 'Para navegação';
          case 6:
            return 'Para primeiros socorros';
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
          case 5:
            return 'Vários gigantes';
          case 6:
            return 'Vários em miniatura';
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
            return 'Dicionário 2 idiomas';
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
        final waterType = _getSourceWaterType(DiceRoller.rollStatic(1, 6));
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
        final roll1 = DiceRoller.rollStatic(1, 6);
        final roll2 = DiceRoller.rollStatic(1, 6);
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
        final roll1 = DiceRoller.rollStatic(1, 6);
        final roll2 = DiceRoller.rollStatic(1, 6);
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

  String _getCastleFortAge(int roll) {
    switch (roll) {
      case 1:
        return _calculateDiceFormulas('Obra terminará em 1d6 anos');
      case 2:
        return _calculateDiceFormulas('Construído há 1d10+5 anos');
      case 3:
        return _calculateDiceFormulas('Construído há 1d4+1 décadas');
      case 4:
        return _calculateDiceFormulas('Construído há 1d4 séculos');
      case 5:
        return _calculateDiceFormulas('Construído há 1d6+4 séculos');
      case 6:
        return 'Construído em eras ancestrais';
      default:
        return _calculateDiceFormulas('Construído há 1d4+1 décadas');
    }
  }

  String _getCastleFortCondition(int roll) {
    switch (roll) {
      case 1:
        return 'Perfeito estado de conservação';
      case 2:
        return 'Perfeito estado de conservação';
      case 3:
        return 'Bem conservado';
      case 4:
        return 'Decadente, mas ainda de pé';
      case 5:
        return 'Pode ruir a qualquer momento';
      case 6:
        return 'Em ruínas';
      default:
        return 'Bem conservado';
    }
  }

  String _getCastleFortLord(int roll) {
    switch (roll) {
      case 1:
        return 'Humano nobre';
      case 2:
        return _calculateDiceFormulas('Ladrão 1d4+10 níveis');
      case 3:
        return _calculateDiceFormulas('Guerreiro 1d6+10 níveis');
      case 4:
        return _calculateDiceFormulas('Guerreiro 1d10+10 níveis');
      case 5:
        return _calculateDiceFormulas('Clérigo 1d4+10 níveis');
      case 6:
        return _calculateDiceFormulas('Mago 1d4+10 níveis');
      default:
        return _calculateDiceFormulas('Guerreiro 1d6+10 níveis');
    }
  }

  String _getCastleFortGarrison(int roll) {
    switch (roll) {
      case 1:
        final count = DiceRoller.rollStatic(1, 6) * 10;
        return '$count soldados';
      case 2:
        final count = DiceRoller.rollStatic(2, 6) * 10;
        return '$count soldados';
      case 3:
        final count = DiceRoller.rollStatic(3, 6) * 10;
        return '$count soldados';
      case 4:
        final count = DiceRoller.rollStatic(5, 6) * 10;
        return '$count soldados';
      case 5:
        final count = DiceRoller.rollStatic(7, 6) * 10;
        return '$count soldados';
      case 6:
        final count = DiceRoller.rollStatic(10, 6) * 10;
        return '$count soldados';
      default:
        final count = DiceRoller.rollStatic(2, 6) * 10;
        return '$count soldados';
    }
  }

  String _getCastleFortSpecial(int roll) {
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
        // "masmorra de 1d4-1 andares" (Tabela 4.30, Guia Ermos p. 67): 0 é possível.
        final andares = DiceRoller.rollStatic(1, 4) - 1;
        return switch (andares) {
          0 => 'Construído sobre uma masmorra já soterrada, 1d4-1: 0 andares',
          1 => 'Construído sobre masmorra de 1 andar',
          _ => 'Construído sobre masmorra de $andares andares',
        };
      default:
        return 'Nenhum';
    }
  }

  /// Rumores da coluna Tipo da 4.30. "Rumores Falsos: transforme metade dos
  /// rumores obtidos em rumores falsos" (p. 67).
  String _getCastleFortRumors(int roll) {
    switch (roll) {
      case 3:
        return _calculateDiceFormulas('Tem 1d3 rumores');
      case 4:
      case 5:
        return _calculateDiceFormulas('Tem 1d3+1 rumores');
      case 6:
        return _calculateDiceFormulas('Tem 1d4+1 rumores');
      default:
        return 'Nenhum rumor';
    }
  }

  // Tabela A1.1 - Guardiões
  String _generateGuardian() {
    final guardianRoll = DiceRoller.rollStatic(1, 6);
    final guardianType = _getGuardianType(guardianRoll);
    final guardian = generateGuardian(guardianType);
    return '${guardian.description}\n${guardian.details}';
  }

  /// Tabela 4.36 (Guia Ermos p. 71): alinhamento com 1 ou 2 aspectos,
  /// aparência ("Animal…" detalhado na coluna seguinte) e descrição.
  String _generateAncientDeity() {
    final alignmentRoll = DiceRoller.rollStatic(1, 6);
    final appearance = _getAncientDeityAppearance(
      DiceRoller.rollStatic(1, 6),
      DiceRoller.rollStatic(1, 6),
    );
    final description = _getAncientDeityDescription(
      DiceRoller.rollStatic(1, 6),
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
      r = DiceRoller.rollStatic(1, 6);
    }
    if (r == 6) r = DiceRoller.rollStatic(1, 5);
    return _deityAspectColumns[current]![r - 1];
  }

  List<String> _getAncientDeityAspectsForAlignment(int alignmentRoll) {
    final column = alignmentRoll <= 2
        ? 'Ordem'
        : (alignmentRoll <= 4 ? 'Neutro' : 'Caos');
    final count = alignmentRoll.isEven ? 2 : 1;
    final aspects = <String>[];
    for (var i = 0; i < 20 && aspects.length < count; i++) {
      final aspect = getAncientDeityAspect(column, DiceRoller.rollStatic(1, 6));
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
    final formatRoll = DiceRoller.rollStatic(1, 6);
    final aRoll = DiceRoller.rollStatic(1, 6);
    final bRoll = DiceRoller.rollStatic(1, 6);
    final cRoll = DiceRoller.rollStatic(1, 6);

    final a = _getAncientDeityNamePart(aRoll);
    final b = _getAncientDeityNamePartB(bRoll);
    final c = _getAncientDeityNamePartC(cRoll);

    switch (formatRoll) {
      case 1:
        return a + b;
      case 2:
        return b + c;
      case 3:
        return c + a;
      case 4:
        return a + b + c;
      case 5:
        return b + c + a;
      case 6:
        return c + a + b;
      default:
        return a + b;
    }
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
        return 'Vários monstros (tabela 4.14)';
      case LairType.caves:
        return 'Monstros subterrâneos (tabela 4.16)';
      case LairType.burrows:
        return 'Animais gigantes (tabela 4.18)';
      case LairType.nests:
        return 'Criaturas aladas (tabela 4.21)';
      case LairType.camps:
        return 'Humanos ou monstros (tabela 4.22)';
      case LairType.tribes:
        return 'Tribos organizadas (tabela 4.23)';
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

  /// Gera um guardião de armadilhas
  Guardian _generateTrapGuardian() {
    final trapRoll = DiceRoller.rollStatic(1, 6);
    final trap = _getTrapType(trapRoll);
    final damage = _getTrapDamage(trap);
    final details = _getTrapDetails(trap);

    return Guardian(
      type: GuardianType.traps,
      description: 'Armadilhas: ${trap.description}',
      details: 'Dano: $damage\n$details',
    );
  }

  /// Gera um guardião gigante
  Guardian _generateGiantGuardian() {
    final giantRoll = DiceRoller.rollStatic(1, 6);
    final giant = _getGiantType(giantRoll);
    final details = _getGiantDetails(giant);

    return Guardian(
      type: GuardianType.giants,
      description: 'Gigante: ${giant.description}',
      details: details,
    );
  }

  /// Gera um guardião morto-vivo
  Guardian _generateUndeadGuardian() {
    final undeadRoll = DiceRoller.rollStatic(1, 6);
    final undead = _getUndeadType(undeadRoll);
    final details = _getUndeadDetails(undead);

    return Guardian(
      type: GuardianType.undead,
      description: 'Morto-Vivo: ${undead.description}',
      details: details,
    );
  }

  /// Gera um guardião outro
  Guardian _generateOtherGuardian() {
    final otherRoll = DiceRoller.rollStatic(1, 6);
    final other = _getOtherGuardianType(otherRoll);
    final details = _getOtherGuardianDetails(other);

    return Guardian(
      type: GuardianType.others,
      description: 'Outro: ${other.description}',
      details: details,
    );
  }

  /// Gera um guardião dragão
  Guardian _generateDragonGuardian() {
    final dragonRoll = DiceRoller.rollStatic(1, 6);
    final dragon = _getDragonType(dragonRoll);
    final details = _getDragonDetails(dragon);

    return Guardian(
      type: GuardianType.dragons,
      description: 'Dragão: ${dragon.description}',
      details: details,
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

  /// Obtém o dano da armadilha
  String _getTrapDamage(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return _calculateDiceFormulas('1d6 dardos / 1d4 de dano cada');
      case TrapType.pitWithStakes:
        return _calculateDiceFormulas('2d6 de dano');
      case TrapType.fallingBlock:
        return _calculateDiceFormulas('1d10 de dano');
      case TrapType.hiddenGuillotine:
        return _calculateDiceFormulas('1d8 de dano');
      case TrapType.acidSpray:
        return _calculateDiceFormulas('1d4 de dano ácido');
      case TrapType.retractableCeiling:
        return 'Morte'; // A1.1: "Teto retrátil (morte)", Guia Ermos p. 76
    }
  }

  /// Obtém os detalhes da armadilha
  String _getTrapDetails(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return 'Dardos são expelidos por buracos nas paredes. Você determina o efeito do veneno.';
      case TrapType.pitWithStakes:
        return 'Buraco no chão com estacas afiadas. Há 1-2 chances em 1d6 de não haver estacas.';
      case TrapType.fallingBlock:
        return 'Bloco que cai do teto da masmorra.';
      case TrapType.hiddenGuillotine:
        return 'Lâmina escondida que corta rapidamente.';
      case TrapType.acidSpray:
        return 'Atinge todos até 6 metros da armadilha.';
      case TrapType.retractableCeiling:
        return 'Teto desce até esmagar todos. Desarmar Armadilhas necessário.';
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
    final roll = DiceRoller.rollStatic(1, 6);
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
      case 1:
        return 'Revestido de metal';
      case 2:
        return 'Apenas os crânios';
      case 3:
        return 'Humanoides com asas';
      case 4:
        return 'Dentro de armaduras';
      case 5:
        return 'Ossadas incompletas';
      case 6:
        return 'Com tesouro do tipo B';
      default:
        return 'Revestido de metal';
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

  // Tabela 4.27 - Estradas
  String _getRoadContinuation(int roll) {
    switch (roll) {
      case 1:
      case 2:
      case 3:
        return 'Mesma Direção';
      case 4:
        return 'Curva Esquerda';
      case 5:
        return 'Curva Direita';
      case 6:
        return 'Especial...';
      default:
        return 'Mesma Direção';
    }
  }

  String _getRoadSpecial(int roll) {
    switch (roll) {
      case 1:
        return 'Bifurcação para 1 nova direção';
      case 2:
        return 'Encruzilhada para 2 novas direções';
      case 3:
        final bridgeRoll = DiceRoller.rollStatic(1, 6);
        return bridgeRoll <= 4
            ? 'Cruza um rio sem ponte'
            : 'Cruza um rio com ponte';
      case 4:
        return 'Estrada termina no ermo';
      case 5:
        return 'Estrada termina em ruína';
      case 6:
        return 'Estrada termina em aldeia';
      default:
        return 'Bifurcação para 1 nova direção';
    }
  }

  String _getRiverContinuation(int roll) {
    switch (roll) {
      case 1:
      case 2:
      case 3:
        return 'Mesma Direção';
      case 4:
        return 'Curva Esquerda';
      case 5:
        return 'Curva Direita';
      case 6:
        return 'Especial...';
      default:
        return 'Mesma Direção';
    }
  }

  String _getRiverSpecial(int roll) {
    switch (roll) {
      case 1:
        return 'Corredeiras';
      case 2:
        return 'Cachoeira';
      case 3:
        return 'Deságua em rio maior';
      case 4:
        return 'Recebe um afluente';
      case 5:
        return 'Deságua em lago';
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

  String _getIslandSize(int typeRoll, int sizeRoll) {
    switch (typeRoll) {
      case 1:
        return '${DiceRoller.rollStatic(1, 6) + 2} metros';
      case 2:
        final width = DiceRoller.rollStatic(2, 10);
        return '$width x 20 metros';
      case 3:
        final width = DiceRoller.rollStatic(1, 10);
        return '$width x 10 metros';
      case 4:
        final width = DiceRoller.rollStatic(5, 10);
        return '$width x 10 metros';
      case 5:
        final width = DiceRoller.rollStatic(5, 10);
        return '$width x 100 metros';
      case 6:
        final width = DiceRoller.rollStatic(2, 6) + 5;
        return '$width km';
      default:
        return '${DiceRoller.rollStatic(1, 6) + 2} metros';
    }
  }

  String _getIslandDetails(int typeRoll, int detailsRoll) {
    // Tabela 4.29 - Detalhando Ilhas
    // Gerar múltiplos detalhamentos baseado no tipo de ilha
    final numberOfDetails = _getIslandNumberOfDetails(typeRoll);
    final details = <String>[];

    for (int i = 0; i < numberOfDetails; i++) {
      final detailTypeRoll = DiceRoller.rollStatic(1, 6);
      final detailSubRoll = DiceRoller.rollStatic(1, 6);

      final detailType = _getIslandDetailType(detailTypeRoll);
      var detailSub = _getIslandDetailSub(detailTypeRoll, detailSubRoll);
      // 4.29: "Para Guardiões, ver tabela A1.1" e "Para Ruínas, ver tabela
      // 4.5" (Guia Ermos p. 66).
      if (detailTypeRoll == 5 && detailSubRoll > 1) {
        detailSub = generateGuardian(
          GuardianType.values[detailSubRoll - 1],
        ).description;
      } else if (detailTypeRoll == 6 && detailSubRoll == 5) {
        final ruin = generateRuin();
        detailSub = 'Ruínas (${ruin.type.description}: ${ruin.size})';
      }

      details.add('$detailType: $detailSub');
    }

    return details.join('\n• ');
  }

  int _getIslandNumberOfDetails(int typeRoll) {
    switch (typeRoll) {
      case 1: // Pedras estéreis
        return 0;
      case 2: // Banco de areia
        return 1;
      case 3: // Ilhota
        return DiceRoller.rollStatic(1, 2);
      case 4: // Ilha Pequena
        return DiceRoller.rollStatic(1, 3);
      case 5: // Ilha Média
        return DiceRoller.rollStatic(1, 4);
      case 6: // Ilha Grande
        return DiceRoller.rollStatic(1, 4) + 2;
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
