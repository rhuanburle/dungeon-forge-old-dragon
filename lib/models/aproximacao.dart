import '../enums/table_enums.dart';

/// Como os dois grupos se veem: distância (LB2 p.84), surpresa (LB1 p.80)
/// e reação de encontro (LB2 p.84, Tabela 6.15). Os dados ficam todos
/// rolados; o Mestre decide se a surpresa e a reação se aplicam.
class AproximacaoDoEncontro {
  /// Dados da distância, ex.: "4d6 × 10 m". Nulo onde o livro não dá uma
  /// distância (Qualquer Habitat, Extraplanar).
  final String? dadosDaDistancia;

  /// Soma dos dados da distância e a distância em metros.
  final int? rolagemDaDistancia;
  final int? metros;

  /// 1d6 de surpresa de cada lado.
  final int surpresaDoGrupo;
  final int surpresaDosMonstros;

  /// 2d6 do teste de reação, sem o Carisma do porta-voz.
  final int reacao;

  const AproximacaoDoEncontro({
    required this.dadosDaDistancia,
    required this.rolagemDaDistancia,
    required this.metros,
    required this.surpresaDoGrupo,
    required this.surpresaDosMonstros,
    required this.reacao,
  });

  /// Dados e multiplicador da distância no terreno (LB2 p.84): masmorra
  /// 1d6 × 3 m; ermos abertos 4d6 × 10 m; montanhas, florestas e pântanos
  /// 1d6 × 10 m; rios e mar 4d6 × 10 m.
  static (int, int)? dadosPara(TerrainType t) => switch (t) {
    TerrainType.subterranean => (1, 3),
    TerrainType.plains ||
    TerrainType.hills ||
    TerrainType.glaciers ||
    TerrainType.deserts ||
    TerrainType.oceans => (4, 10),
    TerrainType.mountains ||
    TerrainType.forests ||
    TerrainType.swamps => (1, 10),
    TerrainType.any || TerrainType.extraplanar => null,
  };

  /// "18 m, 1d6 × 3 m: 6" ou a orientação para quando o livro não diz.
  String get distancia => metros == null
      ? 'A critério do Mestre; o livro não dá distância para este terreno.'
      : '$metros m, $dadosDaDistancia: $rolagemDaDistancia';

  /// Surpreso com 1-2 em 1d6, ou 1-3 se o outro lado estava escondido,
  /// camuflado ou no escuro (LB1 p.80).
  static bool surpreso(int d6, {bool outroEscondido = false}) =>
      d6 <= (outroEscondido ? 3 : 2);

  /// O veredito para 1-2; um 3 depende de o outro lado estar escondido,
  /// e isso só o Mestre sabe, então vira uma nota condicional.
  String get surpresa {
    final grupo = surpreso(surpresaDoGrupo);
    final monstros = surpreso(surpresaDosMonstros);
    final talvezGrupo =
        !grupo && surpreso(surpresaDoGrupo, outroEscondido: true);
    final talvezMonstros =
        !monstros && surpreso(surpresaDosMonstros, outroEscondido: true);
    final quem = switch ((grupo, monstros)) {
      (true, true) => 'Os dois lados se surpreendem.',
      (true, false) => 'O grupo é pego de surpresa e perde a 1ª rodada.',
      (false, true) =>
        'Os monstros são pegos de surpresa e perdem a 1ª rodada.',
      (false, false) when talvezGrupo || talvezMonstros => null,
      (false, false) => 'Ninguém é surpreendido.',
    };
    final partes = [
      'Grupo $surpresaDoGrupo, monstros $surpresaDosMonstros em 1d6, '
          'surpreso com 1-2 (1-3 se o outro lado estava escondido).',
      ?quem,
      if (talvezGrupo)
        'Com 3, o grupo é surpreendido se os monstros estavam escondidos, '
            'camuflados ou no escuro.',
      if (talvezMonstros)
        'Com 3, os monstros são surpreendidos se o grupo estava escondido, '
            'camuflado ou no escuro.',
    ];
    return partes.join(' ');
  }

  /// Faixa da Tabela 6.15 (LB2 p.84) para um total de 2d6 + Carisma.
  static String faixaDaReacao(int total) => switch (total) {
    <= 3 => 'Hostil: ataca na hora e o combate começa.',
    <= 6 => 'Ameaça: novo teste na próxima rodada, com -4.',
    <= 9 => 'Neutralidade: age com cautela; novo teste na próxima rodada.',
    <= 11 => 'Indiferente: novo teste na próxima rodada, com +4.',
    _ => 'Amigável: não haverá combate.',
  };

  String get reacaoTexto =>
      '2d6: $reacao, mais o Carisma de quem negocia. ${faixaDaReacao(reacao)}';
}
