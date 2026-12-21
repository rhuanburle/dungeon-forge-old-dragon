// Clima do dia (Guia de Campanha Ermos, cap. 1, Tabelas 1.1 a 1.4,
// p.12-17) e seus efeitos no combate (p.41).

import '../../utils/dice_roller.dart';

/// Clima da região: escolhe a tabela do tempo (1.1 a 1.3) e o bloco da
/// Tabela 4.2 (p.47).
enum ClimaHex {
  polar('Polar', 'Tabela 1.1'),
  temperado('Temperado', 'Tabela 1.2'),
  tropical('Tropical', 'Tabela 1.3');

  const ClimaHex(this.descricao, this.tabelaDoTempo);
  final String descricao;
  final String tabelaDoTempo;
}

enum Estacao {
  primavera('Primavera'),
  verao('Verão'),
  outono('Outono'),
  inverno('Inverno');

  const Estacao(this.descricao);
  final String descricao;
}

/// Coluna das Tabelas 1.1 a 1.3, pelo tempo de ontem.
enum ColunaDoTempo {
  aberto('Aberto'),
  chuvoso('Chuvoso'),
  tempestuoso('Tempestuoso');

  const ColunaDoTempo(this.descricao);
  final String descricao;
}

/// O tempo do dia, já com a neve resolvida (p.15-16).
enum Tempo {
  bom('Tempo bom'),
  nublado('Tempo bom e nublado'),
  ventania('Tempo bom com ventania'),
  chuvaLeve('Chuva leve'),
  neveLeve('Neve leve'),
  chuvaForte('Chuva forte'),
  neveForte('Neve forte'),
  tempestade('Tempestade'),
  nevasca('Nevasca'),
  furacao('Furacão');

  const Tempo(this.descricao);
  final String descricao;

  /// Tira 4 do teste de navegação, como o nevoeiro (Tabela 2.3, p.24).
  bool get fechaANavegacao =>
      this == tempestade || this == nevasca || this == furacao;

  /// O que o tempo muda na viagem e no combate (p.15-16 e 41).
  List<String> get efeitos => switch (this) {
    bom || nublado || chuvaLeve || neveLeve => const [],
    ventania => const [
      'Ataques à distância difíceis (-4) e chamas expostas se apagam.',
    ],
    chuvaForte || neveForte => const [
      'O chão vira lama e atrapalha a viagem, também por ar e por mar.',
    ],
    tempestade => const [
      'Corpo a corpo difícil; ataques à distância impossíveis.',
      'Sem cobertura robusta não há descanso. Voar é inviável e navegar, '
          'mortal.',
    ],
    nevasca => const [
      'Corpo a corpo difícil; ataques à distância impossíveis.',
      'Magia só com sucesso numa JPD; se falhar, a magia se perde. '
          'Movimento -2.',
    ],
    furacao => const [
      'Corpo a corpo muito difícil; ataques à distância impossíveis.',
      'Magia só com sucesso numa JPD com penalidade. Movimento 1 e teste de '
          'Força por rodada para não ser jogado ao chão.',
    ],
  };

  /// Quanto neva e em que ritmo (p.15-16).
  (int vezes, int lados, int mais, String porHora)? get neve => switch (this) {
    neveLeve => (1, 2, 0, '0,5'),
    neveForte => (1, 3, 1, '1'),
    nevasca => (1, 10, 10, '3'),
    _ => null,
  };

  /// A chuva que esta neve substitui.
  Tempo get semNeve => switch (this) {
    neveLeve => chuvaLeve,
    neveForte => chuvaForte,
    nevasca => tempestade,
    _ => this,
  };
}

/// Uma casa da tabela: o tempo e a marca de neve. [neve] é a chance em
/// 1d6 de nevar; 6 neva sempre (Neve Forte e Nevasca sem traço).
class _Casa {
  final Tempo tempo;
  final int neve;
  const _Casa(this.tempo, [this.neve = 0]);
}

const _bom = _Casa(Tempo.bom);
const _nub = _Casa(Tempo.nublado);
const _ven = _Casa(Tempo.ventania);
const _leve = _Casa(Tempo.chuvaLeve);
const _forte = _Casa(Tempo.chuvaForte);
const _temp = _Casa(Tempo.tempestade);
const _furacao = _Casa(Tempo.furacao);
// "– Neve": 1-3 em 1d6 de virar neve; "– Nevasca": 1-4 em 1d6.
const _leveNeve = _Casa(Tempo.neveLeve, 3);
const _forteNeve = _Casa(Tempo.neveForte, 3);
const _tempNevasca = _Casa(Tempo.nevasca, 4);
const _neveForte = _Casa(Tempo.neveForte, 6);
const _nevasca = _Casa(Tempo.nevasca, 6);

/// Uma linha de 2d6: Aberto e Chuvoso com as três estações, Tempestuoso
/// com a estação fixa.
class _Linha {
  final _Casa aberto;
  final List<int> tAberto;
  final _Casa chuvoso;
  final List<int> tChuvoso;
  final _Casa tempestuoso;
  final int tTempestuoso;
  const _Linha(
    this.aberto,
    this.tAberto,
    this.chuvoso,
    this.tChuvoso,
    this.tempestuoso,
    this.tTempestuoso,
  );
}

/// Linhas de 2 a 12 das Tabelas 1.1 (p.12), 1.2 (p.13) e 1.3 (p.14).
const Map<ClimaHex, List<_Linha>> _tabelas = {
  ClimaHex.polar: [
    _Linha(_nevasca, [-15, 0, -25], _nevasca, [-20, -5, -30], _nevasca, -30),
    _Linha(_temp, [-15, 0, -25], _temp, [-15, 0, -25], _nevasca, -25),
    _Linha(_leve, [-15, 0, -25], _forteNeve, [-15, 0, -25], _nevasca, -20),
    _Linha(_leve, [-10, 5, -20], _forte, [-10, 5, -20], _neveForte, -15),
    _Linha(_ven, [-5, 10, -15], _ven, [-10, 5, -20], _neveForte, -10),
    _Linha(_bom, [-5, 10, -15], _nub, [-10, 5, -20], _ven, -5),
    _Linha(_nub, [-10, 5, -20], _ven, [-10, 5, -20], _neveForte, -10),
    _Linha(_forte, [-10, 5, -20], _leve, [-10, 5, -20], _neveForte, -15),
    _Linha(_forte, [-15, 0, -25], _leveNeve, [-15, 0, -25], _nevasca, -20),
    _Linha(_forteNeve, [-15, 0, -25], _temp, [-15, 0, -25], _nevasca, -25),
    _Linha(_nevasca, [-15, 0, -25], _nevasca, [-20, -5, -30], _nevasca, -30),
  ],
  ClimaHex.temperado: [
    _Linha(_temp, [15, 25, 5], _temp, [15, 25, 5], _tempNevasca, -15),
    _Linha(_forte, [15, 25, 5], _forte, [15, 25, 5], _tempNevasca, -15),
    _Linha(_leve, [15, 25, 5], _leve, [15, 25, 5], _tempNevasca, -10),
    _Linha(_nub, [15, 25, 5], _ven, [20, 30, 10], _leveNeve, -5),
    _Linha(_bom, [15, 25, 5], _nub, [15, 25, 5], _bom, -5),
    _Linha(_bom, [20, 30, 10], _bom, [20, 30, 10], _bom, 0),
    _Linha(_bom, [35, 35, 15], _nub, [15, 25, 5], _leveNeve, -5),
    _Linha(_nub, [15, 25, 5], _ven, [20, 30, 10], _forteNeve, -5),
    _Linha(_leve, [15, 25, 5], _leve, [15, 25, 5], _forteNeve, -10),
    _Linha(_forte, [15, 25, 5], _forte, [15, 25, 5], _tempNevasca, -10),
    _Linha(_temp, [15, 25, 5], _temp, [15, 25, 5], _tempNevasca, -15),
  ],
  ClimaHex.tropical: [
    _Linha(_temp, [30, 20, 25], _temp, [30, 20, 25], _furacao, 25),
    _Linha(_forte, [30, 25, 25], _forte, [30, 20, 25], _forte, 30),
    _Linha(_leve, [30, 25, 25], _leve, [30, 25, 25], _bom, 35),
    _Linha(_nub, [30, 30, 25], _ven, [30, 20, 25], _bom, 40),
    _Linha(_bom, [30, 25, 25], _nub, [30, 20, 25], _bom, 35),
    _Linha(_bom, [35, 30, 30], _bom, [35, 30, 30], _leve, 30),
    _Linha(_bom, [25, 25, 20], _nub, [25, 20, 20], _temp, 25),
    _Linha(_nub, [25, 20, 20], _ven, [25, 20, 20], _forte, 20),
    _Linha(_leve, [25, 20, 20], _leve, [25, 20, 20], _forte, 20),
    _Linha(_forte, [25, 20, 20], _forte, [25, 20, 20], _temp, 20),
    _Linha(_temp, [25, 20, 20], _temp, [25, 20, 20], _temp, 15),
  ],
};

/// O tempo rolado para um dia.
class TempoDoDia {
  final ClimaHex clima;
  final Estacao estacao;

  /// A coluna usada de fato: na estação fixa é sempre Tempestuoso.
  final ColunaDoTempo coluna;

  /// O 2d6 da tabela.
  final int dados;
  final Tempo tempo;

  /// Temperatura média da tabela.
  final int media;

  /// Variação opcional rolada (2d10 no polar, 1d10 nos outros); nula sem
  /// variação.
  final int? variacao;

  /// O 1d6 da chance de neve, quando a casa tem a marca e faz 0° ou menos.
  final int? dadoDaNeve;

  /// Neve que caiu no dia, em centímetros.
  final int? neveCm;

  /// O 1d6 da tempestade elétrica (1-2 em 1d6, p.15).
  final int? dadoEletrico;

  const TempoDoDia({
    required this.clima,
    required this.estacao,
    required this.coluna,
    required this.dados,
    required this.tempo,
    required this.media,
    this.variacao,
    this.dadoDaNeve,
    this.neveCm,
    this.dadoEletrico,
  });

  /// Polar e temperado tiram a variação; o tropical soma (p.13-15).
  int get temperatura => switch (variacao) {
    null => media,
    final v => clima == ClimaHex.tropical ? media + v : media - v,
  };

  bool get eletrica => dadoEletrico != null && dadoEletrico! <= 2;

  /// O que o tempo muda na viagem e no combate.
  List<String> get efeitos => [
    ...tempo.efeitos,
    if (eletrica)
      'Tempestade elétrica: quem está em campo aberto ou no alto tem 1% '
          'de chance de levar um raio (3% no ponto mais alto, 5% com '
          'armadura ou arma grande de metal), 5d8 de dano, JPD para metade.',
  ];

  String get texto {
    final graus = switch (variacao) {
      null => '$media°',
      final v =>
        '$media° ${clima == ClimaHex.tropical ? '+' : '−'} $v '
            '(${clima == ClimaHex.polar ? '2d10' : '1d10'}) = $temperatura°',
    };
    final partes = [
      '${clima.tabelaDoTempo}, coluna ${coluna.descricao}, 2d6: $dados.',
      '${tempo.descricao}, $graus.',
      if (dadoDaNeve case final d?)
        neveCm == null
            ? 'Chance de neve, 1d6: $d, só chuva.'
            : 'Chance de neve, 1d6: $d.',
      if ((neveCm, tempo.neve) case (final cm?, (_, _, _, final ritmo)?))
        'Caem $cm cm de neve, $ritmo cm por hora.',
      if (dadoEletrico case final d?)
        eletrica ? 'Tempestade elétrica (1d6: $d).' : 'Sem raios (1d6: $d).',
    ];
    return partes.join(' ');
  }

  Map<String, dynamic> toJson() => {
    'clima': clima.name,
    'estacao': estacao.name,
    'coluna': coluna.name,
    'dados': dados,
    'tempo': tempo.name,
    'media': media,
    'variacao': variacao,
    'dadoDaNeve': dadoDaNeve,
    'neveCm': neveCm,
    'dadoEletrico': dadoEletrico,
  };

  factory TempoDoDia.fromJson(Map<String, dynamic> j) => TempoDoDia(
    clima: ClimaHex.values.byName(j['clima'] as String),
    estacao: Estacao.values.byName(j['estacao'] as String),
    coluna: ColunaDoTempo.values.byName(j['coluna'] as String),
    dados: j['dados'] as int,
    tempo: Tempo.values.byName(j['tempo'] as String),
    media: j['media'] as int,
    variacao: j['variacao'] as int?,
    dadoDaNeve: j['dadoDaNeve'] as int?,
    neveCm: j['neveCm'] as int?,
    dadoEletrico: j['dadoEletrico'] as int?,
  );
}

class ClimaErmos {
  final DiceRoller _dados;

  ClimaErmos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Estação em que a coluna Tempestuoso vale todo dia: o inverno polar e
  /// o temperado, e o verão tropical (p.13-15).
  static Estacao estacaoFixa(ClimaHex c) =>
      c == ClimaHex.tropical ? Estacao.verao : Estacao.inverno;

  /// As três estações das colunas Aberto e Chuvoso, na ordem da tabela.
  static List<Estacao> _estacoes(ClimaHex c) => c == ClimaHex.tropical
      ? const [Estacao.primavera, Estacao.inverno, Estacao.outono]
      : const [Estacao.primavera, Estacao.verao, Estacao.outono];

  /// Rola o tempo do dia. O primeiro dia usa a coluna Aberto (p.12).
  ///
  /// Fora da estação fixa, a coluna Tempestuoso é o dia depois de uma
  /// tempestade (p.15). Ela só traz a temperatura da estação fixa; para as
  /// outras, vale a temperatura da coluna Chuvoso na mesma linha. A neve
  /// só cai com 0° ou menos: nas colunas do livro isso sempre vale, e
  /// assim o verão depois da tempestade não neva.
  TempoDoDia rolar({
    required ClimaHex clima,
    required Estacao estacao,
    ColunaDoTempo coluna = ColunaDoTempo.aberto,
    bool variacao = false,
  }) {
    final fixa = estacao == estacaoFixa(clima);
    final usada = fixa ? ColunaDoTempo.tempestuoso : coluna;
    final dados = _dados.rollDice(2, 6);
    final linha = _tabelas[clima]![dados - 2];
    final i = fixa ? -1 : _estacoes(clima).indexOf(estacao);
    final (casa, media) = switch (usada) {
      _ when fixa => (linha.tempestuoso, linha.tTempestuoso),
      ColunaDoTempo.aberto => (linha.aberto, linha.tAberto[i]),
      ColunaDoTempo.chuvoso => (linha.chuvoso, linha.tChuvoso[i]),
      ColunaDoTempo.tempestuoso => (linha.tempestuoso, linha.tChuvoso[i]),
    };
    final v = variacao
        ? _dados.rollDice(clima == ClimaHex.polar ? 2 : 1, 10)
        : null;
    final temperatura = switch (v) {
      null => media,
      _ when clima == ClimaHex.tropical => media + v,
      _ => media - v,
    };
    var tempo = casa.tempo;
    int? dadoDaNeve;
    int? neveCm;
    if (casa.neve > 0) {
      if (temperatura > 0) {
        tempo = tempo.semNeve;
      } else {
        if (casa.neve < 6) {
          dadoDaNeve = _dados.rollDice(1, 6);
          if (dadoDaNeve > casa.neve) tempo = tempo.semNeve;
        }
        if (tempo.neve case (final n, final l, final mais, _)?) {
          neveCm = _dados.rollDice(n, l) + mais;
        }
      }
    }
    final dadoEletrico = tempo == Tempo.tempestade || tempo == Tempo.furacao
        ? _dados.rollDice(1, 6)
        : null;
    return TempoDoDia(
      clima: clima,
      estacao: estacao,
      coluna: usada,
      dados: dados,
      tempo: tempo,
      media: media,
      variacao: v,
      dadoDaNeve: dadoDaNeve,
      neveCm: neveCm,
      dadoEletrico: dadoEletrico,
    );
  }

  /// Coluna de amanhã (p.15-16). Tempo bom, nublado, ventania e chuva
  /// forte vão para Aberto; chuva leve, para Chuvoso; tempestade, para
  /// Tempestuoso, e o dia seguinte a ele volta para Chuvoso seja qual for
  /// o resultado. Na estação fixa a coluna é sempre Tempestuoso, mas a
  /// regra vale para quando a estação muda.
  static ColunaDoTempo seguinte(TempoDoDia hoje) {
    final fixa = hoje.estacao == estacaoFixa(hoje.clima);
    if (!fixa && hoje.coluna == ColunaDoTempo.tempestuoso) {
      return ColunaDoTempo.chuvoso;
    }
    return switch (hoje.tempo) {
      Tempo.tempestade ||
      Tempo.nevasca ||
      Tempo.furacao => ColunaDoTempo.tempestuoso,
      Tempo.chuvaLeve || Tempo.neveLeve => ColunaDoTempo.chuvoso,
      _ => ColunaDoTempo.aberto,
    };
  }
}

/// Faixas da Tabela 1.4 (p.16).
enum FaixaDeTemperatura {
  muitoFrio('muito frio', '-50° a -20°'),
  frio('frio', '-19° a 0°'),
  moderado('moderado', '1° a 20°'),
  quente('quente', '21° a 35°'),
  muitoQuente('muito quente', '36° a 50°');

  const FaixaDeTemperatura(this.descricao, this.faixa);
  final String descricao;
  final String faixa;

  static FaixaDeTemperatura de(int graus) => graus <= -20
      ? muitoFrio
      : graus <= 0
      ? frio
      : graus <= 20
      ? moderado
      : graus <= 35
      ? quente
      : muitoQuente;
}

enum EfeitoDaTemperatura { hipotermia, hipertermia }

/// Roupas e armaduras da Tabela 1.4 (p.16). Cada letra é uma faixa, de
/// muito frio a muito quente: f é hipotermia, q é hipertermia, o é OK.
enum Roupa {
  exploracao('Traje de exploração', 'ffooo'),
  nobre('Traje nobre', 'ffooq'),
  inverno('Traje para inverno', 'ooqqq'),
  acolchoada('Armadura acolchoada', 'ooooq'),
  couro('Armadura de couro', 'foooo'),
  couroBatido('Armadura de couro batido', 'ffooo'),
  malha('Cota de malha', 'ffooq'),
  placas('Armadura de placas', 'ffoqq'),
  completa('Armadura completa', 'ffoqq');

  const Roupa(this.descricao, this._faixas);
  final String descricao;
  final String _faixas;

  /// Nulo quando a roupa vai bem nessa faixa.
  EfeitoDaTemperatura? efeito(FaixaDeTemperatura f) =>
      switch (_faixas[f.index]) {
        'f' => EfeitoDaTemperatura.hipotermia,
        'q' => EfeitoDaTemperatura.hipertermia,
        _ => null,
      };
}

/// "Tabela 1.4, quente (21° a 35°): hipertermia com traje para inverno,
/// armadura de placas e armadura completa."
String resumoDasRoupas(int graus) {
  final f = FaixaDeTemperatura.de(graus);
  String lista(EfeitoDaTemperatura e) {
    final nomes = [
      for (final r in Roupa.values)
        if (r.efeito(f) == e) r.descricao.toLowerCase(),
    ];
    if (nomes.isEmpty) return '';
    final juntos = nomes.length == 1
        ? nomes.single
        : '${nomes.sublist(0, nomes.length - 1).join(', ')} e ${nomes.last}';
    return '${e.name} com $juntos';
  }

  final partes = [
    for (final e in EfeitoDaTemperatura.values) lista(e),
  ].where((p) => p.isNotEmpty).toList();
  final corpo = partes.isEmpty
      ? 'todas as roupas e armaduras vão bem'
      : partes.join('; ');
  return 'Tabela 1.4, ${f.descricao} (${f.faixa}): $corpo.';
}
