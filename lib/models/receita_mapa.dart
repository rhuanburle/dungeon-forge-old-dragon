/// O bastante para refazer a mesma planta: vai junto do documento salvo.
class ReceitaMapa {
  final int salas;
  final String porte;

  /// Números das salas que tiraram "Porta Secreta" (LB1 p. 145).
  final List<int> secretas;
  final int semente;

  /// Na mesa virtual a masmorra fica no escuro; só as [luzes] e as tochas
  /// dos personagens iluminam.
  final bool escura;

  /// Salas que o Mestre marcou com uma luz acesa (tocha de 9 m, LB1 p.70).
  final List<int> luzes;

  const ReceitaMapa({
    required this.salas,
    required this.porte,
    required this.secretas,
    required this.semente,
    this.escura = false,
    this.luzes = const [],
  });

  ReceitaMapa _com({List<int>? secretas, int? semente, bool? escura, List<int>? luzes}) =>
      ReceitaMapa(
        salas: salas,
        porte: porte,
        secretas: secretas ?? this.secretas,
        semente: semente ?? this.semente,
        escura: escura ?? this.escura,
        luzes: luzes ?? this.luzes,
      );

  ReceitaMapa comSemente(int nova) => _com(semente: nova);

  /// A mesma planta com outras portas secretas (o Mestre editou as salas).
  ReceitaMapa comSecretas(List<int> novas) => _com(secretas: novas);

  /// A mesma planta com outra iluminação para a mesa virtual.
  ReceitaMapa comIluminacao({required bool escura, required List<int> luzes}) =>
      _com(escura: escura, luzes: luzes);

  Map<String, dynamic> toJson() => {
    'salas': salas,
    'porte': porte,
    'secretas': secretas,
    'semente': semente,
    if (escura) 'escura': true,
    if (luzes.isNotEmpty) 'luzes': luzes,
  };

  factory ReceitaMapa.fromJson(Map<String, dynamic> json) => ReceitaMapa(
    salas: json['salas'] as int,
    porte: json['porte'] as String? ?? 'Média',
    secretas: [for (final s in (json['secretas'] as List? ?? const [])) s as int],
    semente: json['semente'] as int,
    escura: json['escura'] as bool? ?? false,
    luzes: [for (final s in (json['luzes'] as List? ?? const [])) s as int],
  );
}
