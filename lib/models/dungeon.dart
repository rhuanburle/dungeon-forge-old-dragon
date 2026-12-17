// models/dungeon.dart

import 'room.dart';

class Dungeon {
  final String type;
  final String builderOrInhabitant;
  final String status;
  final String objective;
  final String location;
  final String entry;
  final int roomsCount;
  final String occupant1;
  final String occupant2;
  final String leader;

  /// Quantidade de cada grupo com a rolagem ("3d10: 17", "solitário").
  /// Na Tabela 9.1 é o número de covil do LB3; o Líder fica vazio.
  final String occupant1Quantity;
  final String occupant2Quantity;
  final String leaderQuantity;

  /// Porte da Coluna 9 da Tabela 9.1: Pequena, Média ou Grande.
  final String size;
  final String rumor1;
  final List<Room> rooms;

  Dungeon({
    required this.type,
    required this.builderOrInhabitant,
    required this.status,
    required this.objective,
    required this.location,
    required this.entry,
    required this.roomsCount,
    required this.occupant1,
    required this.occupant2,
    required this.leader,
    this.occupant1Quantity = '',
    this.occupant2Quantity = '',
    this.leaderQuantity = '',
    this.size = '',
    required this.rumor1,
    required this.rooms,
  });

  /// Grupo com a quantidade, ex.: "Orcs, 1d6 × 10: 40" quando a
  /// quantidade traz a rolagem, "Hidra (5 cabeças, solitário)" ou só
  /// "Trolls".
  Map<String, dynamic> toJson() => {
    'type': type,
    'builderOrInhabitant': builderOrInhabitant,
    'status': status,
    'objective': objective,
    'location': location,
    'entry': entry,
    'roomsCount': roomsCount,
    'occupant1': occupant1,
    'occupant2': occupant2,
    'leader': leader,
    'occupant1Quantity': occupant1Quantity,
    'occupant2Quantity': occupant2Quantity,
    'leaderQuantity': leaderQuantity,
    'size': size,
    'rumor1': rumor1,
    'rooms': [for (final r in rooms) r.toJson()],
  };

  factory Dungeon.fromJson(Map<String, dynamic> j) => Dungeon(
    type: j['type'] as String,
    builderOrInhabitant: j['builderOrInhabitant'] as String,
    status: j['status'] as String,
    objective: j['objective'] as String,
    location: j['location'] as String,
    entry: j['entry'] as String,
    roomsCount: j['roomsCount'] as int,
    occupant1: j['occupant1'] as String,
    occupant2: j['occupant2'] as String,
    leader: j['leader'] as String,
    occupant1Quantity: j['occupant1Quantity'] as String,
    occupant2Quantity: j['occupant2Quantity'] as String,
    leaderQuantity: j['leaderQuantity'] as String,
    size: j['size'] as String,
    rumor1: j['rumor1'] as String,
    rooms: [
      for (final r in j['rooms'] as List)
        Room.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
  );

  static String withQuantity(String name, String quantity) {
    final q = quantity.trim();
    if (q.isEmpty || name.trim().isEmpty) return name;
    if (q.contains(': ')) return '$name, $q';
    if (name.endsWith(')')) {
      return '${name.substring(0, name.length - 1)}, $q)';
    }
    return '$name ($q)';
  }

  String get occupant1Label => withQuantity(occupant1, occupant1Quantity);
  String get occupant2Label => withQuantity(occupant2, occupant2Quantity);
  String get leaderLabel => withQuantity(leader, leaderQuantity);

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.writeln('Masmorra');
    buffer.writeln('- Tipo: $type');
    buffer.writeln('- Construída ou habitada por: $builderOrInhabitant');
    buffer.writeln('- Os construtores estão: $status');
    buffer.writeln('- Objetivo: $objective');
    buffer.writeln('- Localização: $location');
    buffer.writeln('- Entrada: $entry');
    buffer.writeln('- Salas: $roomsCount');
    buffer.writeln('- Ocupantes: $occupant1Label e $occupant2Label');
    buffer.writeln('- Líder: $leaderLabel');
    buffer.writeln('- Rumor: $rumor1');
    buffer.writeln('\n--- Salas ---');
    for (final room in rooms) {
      buffer.writeln(room);
    }
    return buffer.toString();
  }
}
