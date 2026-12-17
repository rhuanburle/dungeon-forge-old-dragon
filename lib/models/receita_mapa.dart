/// O bastante para refazer a mesma planta: vai junto do documento salvo.
class ReceitaMapa {
  final int salas;
  final String porte;

  /// Números das salas que tiraram "Porta Secreta" (LB1 p. 145).
  final List<int> secretas;
  final int semente;

  const ReceitaMapa({
    required this.salas,
    required this.porte,
    required this.secretas,
    required this.semente,
  });

  ReceitaMapa comSemente(int nova) =>
      ReceitaMapa(salas: salas, porte: porte, secretas: secretas, semente: nova);

  /// A mesma planta com outras portas secretas (o Mestre editou as salas).
  ReceitaMapa comSecretas(List<int> novas) =>
      ReceitaMapa(salas: salas, porte: porte, secretas: novas, semente: semente);

  Map<String, dynamic> toJson() => {
    'salas': salas,
    'porte': porte,
    'secretas': secretas,
    'semente': semente,
  };

  factory ReceitaMapa.fromJson(Map<String, dynamic> json) => ReceitaMapa(
    salas: json['salas'] as int,
    porte: json['porte'] as String? ?? 'Média',
    secretas: [for (final s in (json['secretas'] as List? ?? const [])) s as int],
    semente: json['semente'] as int,
  );
}
