import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';
import 'guardioes.dart';

/// Coisas ancestrais (Tabelas 4.4 a 4.12, Guia Ermos p. 50-54).
class GeradorDeAncestrais {
  GeradorDeAncestrais(this._dados, this._guardioes);

  final DiceRoller _dados;
  final GeradorDeGuardioes _guardioes;

  /// Coisa ancestral (Tabela 4.4, Guia Ermos p. 50): cinco jogadas de 1d6
  /// (tipo, condição, material, estado e guardião) e o detalhe do tipo, que
  /// sai da tabela própria (4.5 a 4.12).
  AncestralDiscovery generateAncestralDiscovery() {
    final type = _getAncestralThingType(_dados.rollDice(1, 6));
    final condition = _getAncestralCondition(_dados.rollDice(1, 6));
    final material = _getAncestralMaterial(_dados.rollDice(1, 6));
    final state = _getAncestralState(_dados.rollDice(1, 6));
    final guardian = _getAncestralGuardian(_dados.rollDice(1, 6));
    final guardianText = _resolveAncestralGuardian(guardian);
    final specific = _generateAncestralSpecificDetails(type);

    return AncestralDiscovery(
      type: type,
      condition: condition,
      material: material,
      state: state,
      guardian: guardian,
      description: _getAncestralDescription(
        type,
        condition,
        material,
        state,
        guardianText,
      ),
      details: _getAncestralDetails(
        type,
        condition,
        material,
        state,
        guardianText,
      ),
      specificType: specific['type'],
      specificSize: specific['size'],
      specificCondition: specific['condition'],
      specificPower: specific['power'],
      specificSubtype: specific['subtype'],
    );
  }

  /// Gera ruínas (Tabela 4.5, Guia Ermos p. 51): 1d6 para o tipo e 1d6 na
  /// coluna do tipo.
  Ruin generateRuin() =>
      generateRuinWithRolls(_dados.rollDice(1, 6), _dados.rollDice(1, 6));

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
  Vestige generateVestige() =>
      generateVestigeWithRolls(_dados.rollDice(1, 6), _dados.rollDice(1, 6));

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

  AncestralThingType _getAncestralThingType(int roll) =>
      linhaDaTabela(_ancestralThingTypeTable, roll);

  static const _ancestralThingTypeTable = <AncestralThingType>[
    AncestralThingType.ruins,
    AncestralThingType.relics,
    AncestralThingType.objects,
    AncestralThingType.vestiges,
    AncestralThingType.ossuaries,
    AncestralThingType.magicalItems,
  ];

  AncestralCondition _getAncestralCondition(int roll) =>
      linhaDaTabela(_ancestralConditionTable, roll);

  static const _ancestralConditionTable = <AncestralCondition>[
    AncestralCondition.partiallyCovered,
    AncestralCondition.totallyCovered,
    AncestralCondition.overgrown,
    AncestralCondition.inCrevice,
    AncestralCondition.inCrater,
    AncestralCondition.inCave,
  ];

  AncestralMaterial _getAncestralMaterial(int roll) =>
      linhaDaTabela(_ancestralMaterialTable, roll);

  static const _ancestralMaterialTable = <AncestralMaterial>[
    AncestralMaterial.ashes,
    AncestralMaterial.sandOrEarth,
    AncestralMaterial.vegetation,
    AncestralMaterial.stone,
    AncestralMaterial.vines,
    AncestralMaterial.webs,
  ];

  AncestralState _getAncestralState(int roll) =>
      linhaDaTabela(_ancestralStateTable, roll);

  static const _ancestralStateTable = <AncestralState>[
    AncestralState.veryDeteriorated,
    AncestralState.partiallyDeteriorated,
    AncestralState.ruinedAndFallen,
    AncestralState.partiallyOperational,
    AncestralState.fullyOperational,
    AncestralState.almostUntouched,
  ];

  AncestralGuardian _getAncestralGuardian(int roll) =>
      linhaDaTabela(_ancestralGuardianTable, roll);

  static const _ancestralGuardianTable = <AncestralGuardian>[
    AncestralGuardian.none,
    AncestralGuardian.traps,
    AncestralGuardian.giants,
    AncestralGuardian.undead,
    AncestralGuardian.others,
    AncestralGuardian.dragons,
  ];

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
    final resolved = _guardioes.generateGuardian(
      GuardianType.values[guardian.index],
    );
    return resolved.description;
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
    return table[type]![linhaDoD6(roll)];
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
      ][linhaDoD6(roll)];
    }
    return [
      '${flex('danificado', 'danificada')} e '
          '${flex('inutilizado', 'inutilizada')}',
      '${flex('danificado', 'danificada')}, mas reparável',
      'perfeitamente funcional',
      'de prata',
      'de mitral',
      flex('mágico', 'mágica'),
    ][linhaDoD6(roll)];
  }

  String _relicItemText(String item, String complement) =>
      complement == 'Sem complemento' ? item : '$item $complement';

  /// Texto da relíquia com inicial minúscula, para usar no meio da frase.
  String relicText(Relic relic) {
    final t = relic.description.substring(relic.type.description.length + 2);
    return '${t[0].toLowerCase()}${t.substring(1)}';
  }

  /// "ossadas de halfling", "ossadas com tesouro do tipo B".
  String ossuaryText(Ossuary o) {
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

  /// Uma linha por campo da 4.4 ("Tipo: …", "Condição: …"); a tela lê
  /// linha a linha.
  String _getAncestralDescription(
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
  RuinType _getRuinType(int roll) => linhaDaTabela(_ruinTypeTable, roll);

  static const _ruinTypeTable = <RuinType>[
    RuinType.house,
    RuinType.village,
    RuinType.city,
    RuinType.fort,
    RuinType.castle,
    RuinType.temple,
  ];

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
        throw foraDaTabela(roll, 6);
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
        throw foraDaTabela(roll, 6);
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
        throw foraDaTabela(roll, 6);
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
        throw foraDaTabela(roll, 6);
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
        throw foraDaTabela(roll, 6);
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
        throw foraDaTabela(roll, 6);
    }
  }

  RelicType _getRelicType(int roll) => linhaDaTabela(_relicTypeTable, roll);

  static const _relicTypeTable = <RelicType>[
    RelicType.tools,
    RelicType.mechanisms,
    RelicType.tombs,
    RelicType.armors,
    RelicType.weapons,
    RelicType.containers,
  ];

  ObjectType _getObjectType(int roll) => linhaDaTabela(_objectTypeTable, roll);

  static const _objectTypeTable = <ObjectType>[
    ObjectType.utensils,
    ObjectType.clothes,
    ObjectType.furniture,
    ObjectType.toys,
    ObjectType.vehicles,
    ObjectType.books,
  ];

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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
        }
    }
  }

  VestigeType _getVestigeType(int roll) =>
      linhaDaTabela(_vestigeTypeTable, roll);

  static const _vestigeTypeTable = <VestigeType>[
    VestigeType.religious,
    VestigeType.signs,
    VestigeType.ancient,
    VestigeType.source,
    VestigeType.structure,
    VestigeType.paths,
  ];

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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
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
            throw foraDaTabela(roll, 6);
        }
    }
  }

  OssuaryType _getOssuaryType(int roll) =>
      linhaDaTabela(_ossuaryTypeTable, roll);

  static const _ossuaryTypeTable = <OssuaryType>[
    OssuaryType.small,
    OssuaryType.humanoid,
    OssuaryType.medium,
    OssuaryType.large,
    OssuaryType.colossal,
    OssuaryType.special,
  ];

  // Método removido - implementação incorreta da tabela 4.11
  // A tabela 4.11 usa tipo (coluna 1) e depois tamanho específico (colunas 2-7)

  MagicalItemType _getMagicalItemType(int roll) =>
      linhaDaTabela(_magicalItemTypeTable, roll);

  static const _magicalItemTypeTable = <MagicalItemType>[
    MagicalItemType.weapons,
    MagicalItemType.armors,
    MagicalItemType.potions,
    MagicalItemType.rings,
    MagicalItemType.staves,
    MagicalItemType.others,
  ];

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

  String _getMagicalWeaponPower(int roll) =>
      linhaDaTabela(_magicalWeaponPowerTable, roll);

  static const _magicalWeaponPowerTable = <String>[
    'Espada Longa -1 Amaldiçoada (Caótica)',
    'Espada Longa +1',
    'Espada Longa +2',
    'Adaga +1',
    'Machado de Batalha +1',
    'Flechas +1 (10 unidades)',
  ];

  String _getMagicalArmorPower(int roll) =>
      linhaDaTabela(_magicalArmorPowerTable, roll);

  static const _magicalArmorPowerTable = <String>[
    'Armadura -1 Amaldiçoada (Caótica)',
    'Armadura Acolchoada +1',
    'Armadura de Couro +1',
    'Armadura de Couro Batido +1',
    'Cota de Malha +1',
    'Escudo +1',
  ];

  String _getMagicalPotionPower(int roll) =>
      linhaDaTabela(_magicalPotionPowerTable, roll);

  static const _magicalPotionPowerTable = <String>[
    'Poção Amaldiçoada (Caótica)',
    'Poção de Cura',
    'Poção da Diminuição',
    'Poção da Forma Gasosa',
    'Poção da Força Gigante',
    'Venenos',
  ];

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
        throw foraDaTabela(roll, 6);
    }
  }

  String _getMagicalStaffPower(int roll) =>
      linhaDaTabela(_magicalStaffPowerTable, roll);

  static const _magicalStaffPowerTable = <String>[
    'Varinha de Detecção de Magia',
    'Varinha de Paralisação',
    'Varinha de Bolas de Fogo',
    'Cajado da Cura',
    'Cajado de Ataque',
    'Bastão do Cancelamento',
  ];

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
        throw foraDaTabela(roll, 6);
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

  String _getSmallOssuary(int roll) => linhaDaTabela(_smallOssuaryTable, roll);

  static const _smallOssuaryTable = <String>[
    'Halfling',
    'Anão',
    'Gnomo',
    'Drakold',
    'Goblin',
    'Kobold',
  ];

  String _getHumanoidOssuary(int roll) =>
      linhaDaTabela(_humanoidOssuaryTable, roll);

  static const _humanoidOssuaryTable = <String>[
    'Humano',
    'Humano',
    'Humano',
    'Humano',
    'Elfo',
    'Meio-elfo',
  ];

  String _getMediumOssuary(int roll) =>
      linhaDaTabela(_mediumOssuaryTable, roll);

  static const _mediumOssuaryTable = <String>[
    'Elfo Drow',
    'Hobgoblin',
    'Homem Lagarto',
    'Orc',
    'Sibilante',
    'Troglodita',
  ];

  String _getLargeOssuary(int roll) => linhaDaTabela(_largeOssuaryTable, roll);

  static const _largeOssuaryTable = <String>[
    'Bugbear',
    'Centauro',
    'Ciclope',
    'Ettin',
    'Gnoll',
    'Ogro',
  ];

  String _getColossalOssuary(int roll) =>
      linhaDaTabela(_colossalOssuaryTable, roll);

  static const _colossalOssuaryTable = <String>[
    'Gigante da Colina',
    'Gigante da Montanha',
    'Gigante da Tempestade',
    'Hidra',
    'Víbora Gigante',
    'Dragão',
  ];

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
        throw foraDaTabela(roll, 6);
    }
  }

  // Tabela 4.10 - Detalhando Fontes
  String _getSourceType(int roll) => linhaDaTabela(_sourceTypeTable, roll);

  static const _sourceTypeTable = <String>[
    'Chafariz',
    'Estátua de mulher',
    'Estátua monstruosa',
    'Nascente no chão',
    'Poço',
    'Gêiser',
  ];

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
        throw foraDaTabela(roll, 6);
    }
  }
}
