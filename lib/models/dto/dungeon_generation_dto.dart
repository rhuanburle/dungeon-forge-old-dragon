// models/dto/dungeon_generation_dto.dart

import '../../enums/table_enums.dart';

/// DTO para dados de geração de masmorra usando a Tabela 9.1
class DungeonGenerationDto {
  final DungeonType type;
  final DungeonBuilder builderOrInhabitant;
  final DungeonStatus status;
  final DungeonObjective objective;
  final DungeonTarget target;
  final DungeonTargetStatus targetStatus;
  final DungeonLocation location;
  final DungeonEntry entry;
  final String sizeFormula;
  final String occupantI;
  final String occupantII;
  final String leader;

  /// Quantidade de cada grupo quando ele vem das tabelas de encontro A13
  /// (ex.: "5", "solitário"). Vazio quando vem da Tabela 9.1.
  final String occupantIQuantity;
  final String occupantIIQuantity;
  final String leaderQuantity;
  final RumorSubject rumorSubject;
  final RumorAction rumorAction;
  final RumorLocation rumorLocation;

  const DungeonGenerationDto({
    required this.type,
    required this.builderOrInhabitant,
    required this.status,
    required this.objective,
    required this.target,
    required this.targetStatus,
    required this.location,
    required this.entry,
    required this.sizeFormula,
    required this.occupantI,
    required this.occupantII,
    required this.leader,
    this.occupantIQuantity = '',
    this.occupantIIQuantity = '',
    this.leaderQuantity = '',
    required this.rumorSubject,
    required this.rumorAction,
    required this.rumorLocation,
  });

  /// Porte da masmorra pela linha da Coluna 9 (LB1 p. 143): 1d6 Pequena,
  /// 2d6 Média, 3d6 Grande.
  String get sizeLabel {
    final dados = RegExp(r'^(\d+)d6').firstMatch(sizeFormula.trim());
    switch (dados?.group(1)) {
      case '1':
        return 'Pequena';
      case '2':
        return 'Média';
      case '3':
        return 'Grande';
    }
    return '';
  }

  /// Combina objetivo, alvo e status em uma descrição completa
  ///
  /// Colunas 4-6 da Tabela 9.1 (LB1 p. 142): "OBJETIVO DA CONSTRUÇÃO" +
  /// "UM/UMA" + "QUE ESTÁ", ex.: "Esconder um livro que está desaparecido".
  String get fullObjective =>
      '${objective.description} ${target.withArticle} '
      'que está ${targetStatus.forTarget(target)}';

  /// Monta o rumor das colunas 13 a 15 da Tabela 9.1 (LB1 p. 143).
  ///
  /// O livro dá o modelo ("Um/uma [coluna 11] decapitada/o", "na/no"); aqui
  /// a frase sai concordando com o ocupante e com o lugar sorteados.
  String get fullRumor {
    final (sujeito, feminino) = _sujeitoDoRumor();
    var acao = rumorAction.description;
    if (feminino) {
      acao = acao
          .replaceFirst('visto', 'vista')
          .replaceFirst('capturado', 'capturada')
          .replaceFirst('morto por', 'morta por');
    }
    return '$sujeito ${_acaoComLugar(acao)}';
  }

  (String, bool) _sujeitoDoRumor() {
    switch (rumorSubject) {
      case RumorSubject.primaryOccupant:
        return _alguem(occupantI);
      case RumorSubject.decapitatedOccupant:
        final (texto, feminino) = _alguem(occupantII);
        return ('$texto ${feminino ? 'decapitada' : 'decapitado'}', feminino);
      case RumorSubject.leader:
        final (texto, feminino) = _alguem(leader);
        final artigo = feminino ? 'A' : 'O';
        return ('$artigo líder da masmorra, ${_minuscula(texto)},', feminino);
      default:
        return (rumorSubject.description, false);
    }
  }

  /// Sujeito do rumor para [nome] e se ele é feminino; ver [_alguem].
  static (String, bool) alguem(String nome) => _alguem(nome);

  /// "Orcs" vira "Um dos Orcs", "Patrulhas" vira "Uma das Patrulhas",
  /// "Sombra" vira "Uma Sombra" e "Fantasma" vira "Um Fantasma".
  static (String, bool) _alguem(String nome) {
    final n = nomeNaFrase(nome);
    if (n.isEmpty) return ('Alguém', false);
    final feminino = ehFeminino(n);
    if (_plural(n)) {
      return (feminino ? 'Uma das $n' : 'Um dos $n', feminino);
    }
    return ('${feminino ? 'Uma' : 'Um'} $n', feminino);
  }

  /// Nome de monstro pronto para entrar numa frase: "Hidra (5 cabeças)"
  /// vira "Hidra de 5 cabeças" e "Licantropo, Homem-Lobo" vira
  /// "Homem-Lobo".
  static String nomeNaFrase(String nome) {
    var n = nome.trim().replaceAllMapped(
      RegExp(r'\s*\((\d+) cabeças\)'),
      (m) => ' de ${m[1]} cabeças',
    );
    final virgula = n.indexOf(', ');
    if (virgula >= 0) n = n.substring(virgula + 2);
    return n;
  }

  static bool _plural(String nome) {
    final primeira = nomeNaFrase(nome).split(' ').first;
    return primeira.length > 2 &&
        primeira.endsWith('s') &&
        !primeira.endsWith('ss');
  }

  /// Gênero pela primeira palavra do nome. Os nomes vêm das tabelas 9.1 e
  /// A13; os femininos estão listados e o resto é masculino (inclusive
  /// Fantasma, Cultista, Troglodita e Puma).
  static bool ehFeminino(String nome) {
    final primeira = nomeNaFrase(nome).split(' ').first.toLowerCase();
    if (_femininos.contains(primeira)) return true;
    // Plural das tabelas A13: "Harpias", "Aranhas Gigantes".
    return primeira.endsWith('s') &&
        _femininos.contains(primeira.substring(0, primeira.length - 1));
  }

  static const Set<String> _femininos = {
    'águia',
    'aparição',
    'aranha',
    'árvore',
    'banshee',
    'bruxa',
    'centopeia',
    'cobra',
    'cocatriz',
    'esfera',
    'esfinge',
    'fera',
    'formiga',
    'gárgula',
    'gosma',
    'harpia',
    'hidra',
    'hiena',
    'lesma',
    'mantícora',
    'medusa',
    'mosca',
    'múmia',
    'naga',
    'patrulhas',
    'quimera',
    'raposa',
    'sombra',
    'vinha',
    'víbora',
  };

  static String _minuscula(String s) =>
      s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);

  String _acaoComLugar(String acao) {
    final lugar = rumorLocation.description;
    final masculino = lugar.startsWith('festival');
    if (acao.endsWith(' na/no')) {
      return '${acao.substring(0, acao.length - 6)} ${masculino ? 'no' : 'na'} $lugar';
    }
    if (acao.endsWith(' a/o')) {
      return '${acao.substring(0, acao.length - 4)} ${masculino ? 'o' : 'a'} $lugar';
    }
    if (acao.endsWith(' próximo a')) {
      return '$acao${masculino ? 'o' : ''} $lugar'.replaceFirst(
        'próximo a ',
        'próximo à ',
      );
    }
    return '$acao $lugar';
  }

  /// Cria uma cópia com novos valores
  DungeonGenerationDto copyWith({
    DungeonType? type,
    DungeonBuilder? builderOrInhabitant,
    DungeonStatus? status,
    DungeonObjective? objective,
    DungeonTarget? target,
    DungeonTargetStatus? targetStatus,
    DungeonLocation? location,
    DungeonEntry? entry,
    String? sizeFormula,
    String? occupantI,
    String? occupantII,
    String? leader,
    String? occupantIQuantity,
    String? occupantIIQuantity,
    String? leaderQuantity,
    RumorSubject? rumorSubject,
    RumorAction? rumorAction,
    RumorLocation? rumorLocation,
  }) {
    return DungeonGenerationDto(
      type: type ?? this.type,
      builderOrInhabitant: builderOrInhabitant ?? this.builderOrInhabitant,
      status: status ?? this.status,
      objective: objective ?? this.objective,
      target: target ?? this.target,
      targetStatus: targetStatus ?? this.targetStatus,
      location: location ?? this.location,
      entry: entry ?? this.entry,
      sizeFormula: sizeFormula ?? this.sizeFormula,
      occupantI: occupantI ?? this.occupantI,
      occupantII: occupantII ?? this.occupantII,
      leader: leader ?? this.leader,
      occupantIQuantity: occupantIQuantity ?? this.occupantIQuantity,
      occupantIIQuantity: occupantIIQuantity ?? this.occupantIIQuantity,
      leaderQuantity: leaderQuantity ?? this.leaderQuantity,
      rumorSubject: rumorSubject ?? this.rumorSubject,
      rumorAction: rumorAction ?? this.rumorAction,
      rumorLocation: rumorLocation ?? this.rumorLocation,
    );
  }

  @override
  String toString() {
    return 'DungeonGenerationDto(type: $type, builderOrInhabitant: $builderOrInhabitant, status: $status, objective: $objective, target: $target, targetStatus: $targetStatus, location: $location, entry: $entry, sizeFormula: $sizeFormula, occupantI: $occupantI, occupantII: $occupantII, leader: $leader, rumorSubject: $rumorSubject, rumorAction: $rumorAction, rumorLocation: $rumorLocation)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DungeonGenerationDto &&
        other.type == type &&
        other.builderOrInhabitant == builderOrInhabitant &&
        other.status == status &&
        other.objective == objective &&
        other.target == target &&
        other.targetStatus == targetStatus &&
        other.location == location &&
        other.entry == entry &&
        other.sizeFormula == sizeFormula &&
        other.occupantI == occupantI &&
        other.occupantII == occupantII &&
        other.leader == leader &&
        other.occupantIQuantity == occupantIQuantity &&
        other.occupantIIQuantity == occupantIIQuantity &&
        other.leaderQuantity == leaderQuantity &&
        other.rumorSubject == rumorSubject &&
        other.rumorAction == rumorAction &&
        other.rumorLocation == rumorLocation;
  }

  @override
  int get hashCode {
    return Object.hash(
      type,
      builderOrInhabitant,
      status,
      objective,
      target,
      targetStatus,
      location,
      entry,
      sizeFormula,
      occupantI,
      occupantII,
      leader,
      occupantIQuantity,
      occupantIIQuantity,
      leaderQuantity,
      rumorSubject,
      rumorAction,
      rumorLocation,
    );
  }
}

/// DTO para dados de geração de sala usando a Tabela 9.2
class RoomGenerationDto {
  final RoomType type;
  final AirCurrent airCurrent;
  final Smell smell;
  final Sound sound;
  final FoundItem foundItem;
  final SpecialItem? specialItem;
  final CommonRoom? commonRoom;
  final SpecialRoom? specialRoom;
  final SpecialRoom2? specialRoom2;
  final Monster? monster;
  final Trap? trap;
  final SpecialTrap? specialTrap;
  final Treasure treasure;

  /// Resultados da Coluna 14, na ordem jogada (inclui os "Jogue Novamente").
  /// Vazio quando a Coluna 13 não deu "Tesouro Especial".
  final List<SpecialTreasure> specialTreasures;

  /// Resultados da Coluna 15, um por "Item Mágico" obtido nas colunas 13/14.
  final List<MagicItem> magicItems;

  const RoomGenerationDto({
    required this.type,
    required this.airCurrent,
    required this.smell,
    required this.sound,
    required this.foundItem,
    this.specialItem,
    this.commonRoom,
    this.specialRoom,
    this.specialRoom2,
    this.monster,
    this.trap,
    this.specialTrap,
    required this.treasure,
    this.specialTreasures = const [],
    this.magicItems = const [],
  });

  /// Verifica se a sala tem itens especiais
  bool get hasSpecialItems => specialItem != null;

  /// Verifica se a sala tem monstros
  bool get hasMonsters => monster != null;

  /// Verifica se a sala tem armadilhas
  bool get hasTraps => trap != null || specialTrap != null;

  /// Verifica se a sala tem tesouro
  bool get hasTreasure => treasure != Treasure.noTreasure;

  /// Obtém o tipo de sala como string descritiva
  String get typeDescription {
    switch (type) {
      case RoomType.specialRoom:
        return 'Sala Especial';
      case RoomType.trap:
        return 'Armadilha';
      case RoomType.commonRoom:
        return 'Sala Comum';
      case RoomType.monster:
        return 'Monstro';
      case RoomType.specialTrap:
        return 'Sala Armadilha Especial';
    }
  }

  /// Cria uma cópia com novos valores
  RoomGenerationDto copyWith({
    RoomType? type,
    AirCurrent? airCurrent,
    Smell? smell,
    Sound? sound,
    FoundItem? foundItem,
    SpecialItem? specialItem,
    CommonRoom? commonRoom,
    SpecialRoom? specialRoom,
    SpecialRoom2? specialRoom2,
    Monster? monster,
    Trap? trap,
    SpecialTrap? specialTrap,
    Treasure? treasure,
    List<SpecialTreasure>? specialTreasures,
    List<MagicItem>? magicItems,
  }) {
    return RoomGenerationDto(
      type: type ?? this.type,
      airCurrent: airCurrent ?? this.airCurrent,
      smell: smell ?? this.smell,
      sound: sound ?? this.sound,
      foundItem: foundItem ?? this.foundItem,
      specialItem: specialItem ?? this.specialItem,
      commonRoom: commonRoom ?? this.commonRoom,
      specialRoom: specialRoom ?? this.specialRoom,
      specialRoom2: specialRoom2 ?? this.specialRoom2,
      monster: monster,
      trap: trap,
      specialTrap: specialTrap,
      treasure: treasure ?? this.treasure,
      specialTreasures: specialTreasures ?? this.specialTreasures,
      magicItems: magicItems ?? this.magicItems,
    );
  }

  @override
  String toString() {
    return 'RoomGenerationDto(type: $type, airCurrent: $airCurrent, smell: $smell, sound: $sound, foundItem: $foundItem, specialItem: $specialItem, commonRoom: $commonRoom, specialRoom: $specialRoom, specialRoom2: $specialRoom2, monster: $monster, trap: $trap, specialTrap: $specialTrap, treasure: $treasure, specialTreasures: $specialTreasures, magicItems: $magicItems)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RoomGenerationDto &&
        other.type == type &&
        other.airCurrent == airCurrent &&
        other.smell == smell &&
        other.sound == sound &&
        other.foundItem == foundItem &&
        other.specialItem == specialItem &&
        other.commonRoom == commonRoom &&
        other.specialRoom == specialRoom &&
        other.specialRoom2 == specialRoom2 &&
        other.monster == monster &&
        other.trap == trap &&
        other.specialTrap == specialTrap &&
        other.treasure == treasure &&
        _listEquals(other.specialTreasures, specialTreasures) &&
        _listEquals(other.magicItems, magicItems);
  }

  @override
  int get hashCode {
    return Object.hash(
      type,
      airCurrent,
      smell,
      sound,
      foundItem,
      specialItem,
      commonRoom,
      specialRoom,
      specialRoom2,
      monster,
      trap,
      specialTrap,
      treasure,
      Object.hashAll(specialTreasures),
      Object.hashAll(magicItems),
    );
  }

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// DTO para representar os dados de tesouro
class TreasureDto {
  final String description;
  final int? copperPieces;
  final int? silverPieces;
  final int? goldPieces;
  final int? gems;
  final int? valuableObjects;
  final String? magicItem;

  const TreasureDto({
    required this.description,
    this.copperPieces,
    this.silverPieces,
    this.goldPieces,
    this.gems,
    this.valuableObjects,
    this.magicItem,
  });

  /// Verifica se o tesouro tem algum valor
  bool get hasValue =>
      copperPieces != null ||
      silverPieces != null ||
      goldPieces != null ||
      gems != null ||
      valuableObjects != null ||
      magicItem != null;
}
