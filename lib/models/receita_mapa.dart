/// Forma de uma câmara de caverna na Tabela 4.17 (Guia Ermos p. 58).
enum FormaCamara {
  larga,
  pequena,
  curvaEsquerda,
  curvaDireita,
  tunelEstreito,
  tunelBaixo;

  /// Passagem de 1 quadrado de largura, não uma câmara aberta.
  bool get passagem => this != larga && this != pequena;
}

/// Uma câmara da caverna para a planta: de onde se chega a ela, a forma e
/// as medidas em metros que a Tabela 4.17 sorteou.
class CamaraPlanta {
  /// Índice da câmara de onde se chega; nulo na primeira, junto da entrada.
  final int? pai;
  final FormaCamara forma;
  final double largura;
  final double comprimento;

  const CamaraPlanta({
    required this.pai,
    required this.forma,
    this.largura = 1,
    this.comprimento = 1,
  });

  Map<String, dynamic> toJson() => {
    'pai': pai,
    'forma': forma.name,
    'largura': largura,
    'comprimento': comprimento,
  };

  factory CamaraPlanta.fromJson(Map<String, dynamic> j) => CamaraPlanta(
    pai: j['pai'] as int?,
    forma: FormaCamara.values.byName(j['forma'] as String),
    largura: (j['largura'] as num).toDouble(),
    comprimento: (j['comprimento'] as num).toDouble(),
  );
}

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

  /// Largura e altura, em quadrados, de cada sala; vazia sorteia pelo porte.
  final List<(int, int)> tamanhos;

  /// Câmaras de uma caverna (Tabela 4.17); com elas a planta é de caverna.
  final List<CamaraPlanta> camaras;

  bool get caverna => camaras.isNotEmpty;

  const ReceitaMapa({
    required this.salas,
    required this.porte,
    required this.secretas,
    required this.semente,
    this.escura = false,
    this.luzes = const [],
    this.tamanhos = const [],
    this.camaras = const [],
  });

  ReceitaMapa _com({List<int>? secretas, int? semente, bool? escura, List<int>? luzes}) =>
      ReceitaMapa(
        salas: salas,
        porte: porte,
        secretas: secretas ?? this.secretas,
        semente: semente ?? this.semente,
        escura: escura ?? this.escura,
        luzes: luzes ?? this.luzes,
        tamanhos: tamanhos,
        camaras: camaras,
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
    if (tamanhos.isNotEmpty) 'tamanhos': [for (final (w, h) in tamanhos) [w, h]],
    if (camaras.isNotEmpty) 'camaras': [for (final c in camaras) c.toJson()],
  };

  factory ReceitaMapa.fromJson(Map<String, dynamic> json) => ReceitaMapa(
    salas: json['salas'] as int,
    porte: json['porte'] as String? ?? 'Média',
    secretas: [for (final s in (json['secretas'] as List? ?? const [])) s as int],
    semente: json['semente'] as int,
    escura: json['escura'] as bool? ?? false,
    luzes: [for (final s in (json['luzes'] as List? ?? const [])) s as int],
    tamanhos: [
      for (final t in (json['tamanhos'] as List? ?? const []))
        ((t as List)[0] as int, t[1] as int),
    ],
    camaras: [
      for (final c in (json['camaras'] as List? ?? const []))
        CamaraPlanta.fromJson(Map<String, dynamic>.from(c as Map)),
    ],
  );
}
