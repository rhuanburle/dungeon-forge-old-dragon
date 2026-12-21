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
}
