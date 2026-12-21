import '../enums/exploration_enums.dart';
import 'receita_mapa.dart';

/// Modelo para resultado de exploração de hex
class ExplorationResult {
  final bool hasDiscovery;
  final DiscoveryType? discoveryType;
  final String description;

  const ExplorationResult({
    required this.hasDiscovery,
    this.discoveryType,
    required this.description,
  });
}

/// Modelo para descoberta ancestral
class AncestralDiscovery {
  final AncestralThingType type;
  final AncestralCondition condition;
  final AncestralMaterial material;
  final AncestralState state;
  final AncestralGuardian guardian;
  final String description;
  final String details;

  // Detalhes específicos baseados no tipo
  final String? specificType;
  final String? specificSize;
  final String? specificCondition;
  final String? specificPower;
  final String? specificSubtype;

  const AncestralDiscovery({
    required this.type,
    required this.condition,
    required this.material,
    required this.state,
    required this.guardian,
    required this.description,
    required this.details,
    this.specificType,
    this.specificSize,
    this.specificCondition,
    this.specificPower,
    this.specificSubtype,
  });
}

/// Modelo para ruínas
class Ruin {
  final RuinType type;
  final String description;
  final String details;
  final String size;
  final String defenses;

  const Ruin({
    required this.type,
    required this.description,
    required this.details,
    required this.size,
    required this.defenses,
  });
}

/// Modelo para relíquias
class Relic {
  final RelicType type;
  final String description;
  final String details;
  final String condition;

  /// O item já com o complemento da 4.7, sem o tipo: "Barril totalmente
  /// vazio". A [description] é "Tipo: item".
  final String item;

  const Relic({
    required this.type,
    required this.description,
    required this.details,
    required this.condition,
    required this.item,
  });
}

/// Modelo para objetos
class Object {
  final ObjectType type;
  final String description;
  final String details;
  final String subtype;

  const Object({
    required this.type,
    required this.description,
    required this.details,
    required this.subtype,
  });
}

/// Modelo para vestígios
class Vestige {
  final VestigeType type;
  final String description;
  final String details;
  final String detail;

  const Vestige({
    required this.type,
    required this.description,
    required this.details,
    required this.detail,
  });
}

/// Modelo para ossadas
class Ossuary {
  final OssuaryType type;
  final String description;
  final String details;
  final String size;

  const Ossuary({
    required this.type,
    required this.description,
    required this.details,
    required this.size,
  });
}

/// Modelo para itens mágicos
class MagicalItem {
  final MagicalItemType type;
  final String description;
  final String details;
  final String power;

  const MagicalItem({
    required this.type,
    required this.description,
    required this.details,
    required this.power,
  });
}

/// Modelo para covis
class Lair {
  final LairType type;
  final String description;
  final String details;
  final LairOccupation occupation;
  final String occupant;

  const Lair({
    required this.type,
    required this.description,
    required this.details,
    required this.occupation,
    required this.occupant,
  });
}

/// Modelo para masmorras
class Dungeon {
  final String entry;

  /// Número total de níveis (andares + subníveis).
  final int floors;

  /// Total de salas somando todos os níveis.
  final int rooms;

  /// Tipo de guardião da 4.14 (Nenhum, Armadilhas, Gigantes...).
  final String guardian;

  /// Guardião detalhado pela tabela A1.1; vazio se não houver.
  final String guardianDetails;
  final String description;
  final String? roomDetails;

  /// Texto do livro para os andares (ex.: "1 andar e 1 subnível").
  final String floorsDescription;

  /// Salas sorteadas em cada nível, na ordem (a 4.14 dá salas por andar).
  final List<int> roomsPerFloor;

  const Dungeon({
    required this.entry,
    required this.floors,
    required this.rooms,
    required this.guardian,
    required this.description,
    this.roomDetails,
    this.guardianDetails = '',
    this.floorsDescription = '',
    this.roomsPerFloor = const [],
  });
}

/// Modelo para cavernas
class Cave {
  final String entry;
  final String inhabitant;
  final String description;
  final String? chamberDetails;

  /// Câmaras abertas até todas as direções terminarem em "Sem saída" (4.17).
  final List<String> chambers;

  /// Forma, medidas e ligação de cada câmara, para desenhar a planta.
  final List<CamaraPlanta> planta;

  const Cave({
    required this.entry,
    required this.inhabitant,
    required this.description,
    this.chamberDetails,
    this.chambers = const [],
    this.planta = const [],
  });
}

/// Modelo para tocas
class Burrow {
  final String entry;
  final String occupant;
  final String treasure;
  final String description;

  const Burrow({
    required this.entry,
    required this.occupant,
    required this.treasure,
    required this.description,
  });
}

/// Modelo para ninhos
class Nest {
  final String owner;
  final String characteristic;
  final String description;

  const Nest({
    required this.owner,
    required this.characteristic,
    required this.description,
  });
}

/// Modelo para acampamentos
class Camp {
  final String type;
  final String special;
  final String tents;
  final String watch;
  final String defenses;
  final String description;

  const Camp({
    required this.type,
    required this.special,
    required this.tents,
    required this.watch,
    required this.defenses,
    required this.description,
  });
}

/// Modelo para tribos
class Tribe {
  final String type;
  final int members;
  final int soldiers;
  final int leaders;
  final int religious;
  final int special;
  final String description;

  /// Nome do religioso da 4.24 (Xamã, Cultista) ou vazio.
  final String religiousTitle;

  /// Especiais da 4.24 por nome (ex.: "Batedor: 3, Montado: 2").
  final String specialDescription;

  const Tribe({
    required this.type,
    required this.members,
    required this.soldiers,
    required this.leaders,
    required this.religious,
    required this.special,
    required this.description,
    this.religiousTitle = '',
    this.specialDescription = '',
  });
}

/// Modelo para rios, estradas e ilhas
class RiversRoadsIslands {
  final RiversRoadsIslandsType type;
  final String description;
  final String details;
  final String direction;

  const RiversRoadsIslands({
    required this.type,
    required this.description,
    required this.details,
    required this.direction,
  });
}

/// Modelo para castelos e fortes
class CastleFort {
  final CastleFortType type;
  final String description;
  final String details;
  final String size;
  final String defenses;
  final String occupants;
  final String age;
  final String condition;
  final String lord;
  final String garrison;
  final String special;
  final String rumors;

  const CastleFort({
    required this.type,
    required this.description,
    required this.details,
    required this.size,
    required this.defenses,
    required this.occupants,
    required this.age,
    required this.condition,
    required this.lord,
    required this.garrison,
    required this.special,
    required this.rumors,
  });
}

/// Modelo para templos e santuários
class TempleSanctuary {
  final TempleSanctuaryType type;
  final String description;
  final String details;
  final String deity;
  final String occupants;

  const TempleSanctuary({
    required this.type,
    required this.description,
    required this.details,
    required this.deity,
    required this.occupants,
  });
}

/// Modelo para perigos naturais
class NaturalDanger {
  final NaturalDangerType type;
  final String description;
  final String details;
  final String effects;

  /// Pontos de jornada extras para transpor o perigo (Apêndice B: 1; Altitude: 2).
  final int journeyPoints;

  /// Desdobramentos e variações sorteados (Apêndice B), já resolvidos.
  final List<String> unfoldings;

  /// Contramedidas do Apêndice B, quando o livro as dá; senão vazio.
  final String countermeasures;

  /// Onde o perigo ocorre, segundo o Apêndice B.
  final String occurs;

  const NaturalDanger({
    required this.type,
    required this.description,
    required this.details,
    required this.effects,
    this.journeyPoints = 1,
    this.unfoldings = const [],
    this.countermeasures = '',
    this.occurs = '',
  });
}

/// Modelo para civilização
class Civilization {
  final CivilizationType type;
  final String description;
  final String details;
  final String population;
  final String government;
  final String characteristics;
  final String attitudeAndThemes;

  /// Para "Assentamento" (4.39): o tipo sorteado na coluna Assentamento.
  final SettlementType? settlementType;

  /// Para "Assentamento" (4.39): o detalhe sorteado na tabela 4.40.
  final String? settlementDetail;

  const Civilization({
    required this.type,
    required this.description,
    required this.details,
    required this.population,
    required this.government,
    required this.characteristics,
    required this.attitudeAndThemes,
    this.settlementType,
    this.settlementDetail,
  });
}

/// Modelo para assentamentos
class Settlement {
  final SettlementType type;
  final String description;
  final String details;

  const Settlement({
    required this.type,
    required this.description,
    required this.details,
  });
}

/// ========================================
/// MODELOS PARA GUARDIÕES (Tabela A1.1)
/// ========================================

/// Modelo para guardiões
class Guardian {
  final GuardianType type;
  final String description;
  final String details;

  const Guardian({
    required this.type,
    required this.description,
    required this.details,
  });
}

/// Modelo para armadilhas
class Trap {
  final TrapType type;
  final String description;
  final String damage;
  final String details;

  const Trap({
    required this.type,
    required this.description,
    required this.damage,
    required this.details,
  });
}

/// Modelo para gigantes
class Giant {
  final GiantType type;
  final String description;
  final String details;

  const Giant({
    required this.type,
    required this.description,
    required this.details,
  });
}

/// Modelo para mortos-vivos
class Undead {
  final UndeadType type;
  final String description;
  final String details;

  const Undead({
    required this.type,
    required this.description,
    required this.details,
  });
}

/// Modelo para outros guardiões
class OtherGuardian {
  final OtherGuardianType type;
  final String description;
  final String details;

  const OtherGuardian({
    required this.type,
    required this.description,
    required this.details,
  });
}

/// Modelo para dragões
class Dragon {
  final DragonType type;
  final String description;
  final String details;

  const Dragon({
    required this.type,
    required this.description,
    required this.details,
  });
}
