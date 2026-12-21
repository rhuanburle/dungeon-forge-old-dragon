// services/mesa/viagem.dart
//
// Pano de fundo para viagens (Livro II, Tabela 9.16, p. 142), fuga e
// perseguição (Livro II, Tabela 6.16, p. 85 e 86) e viagem por água: ventos
// (Tabela 6.13, p. 79 e 80) e embarcações (Tabela 5.11, p. 55).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// As seis colunas da Tabela 9.16.
enum OcasiaoDaViagem {
  planicies('Planícies e colinas', [
    'Rastro de sangue cruzando a estrada',
    'Incêndios nas colinas próximas',
    'Acampamento abandonado às pressas',
    'Placa em um idioma estranho',
  ]),
  rios('Ao longo dos rios', [
    'Muitas carcaças de peixes',
    'Restos de madeira flutuando',
    'Uma ilha que não está no mapa',
    'Navio à deriva sem tripulação',
  ]),
  florestas('Selvas e florestas', [
    'Chuva ininterrupta',
    'Plantas invadem a estrada ou a trilha',
    'Insetos, insetos e mais insetos',
    'Um templo perdido é descoberto',
  ]),
  inverno('O inverno está chegando', [
    'A primeira neve surpreende a todos',
    'Névoa densa cobre todo o caminho',
    'Falta comida e caça para todos',
    'Caravana atolada na neve',
  ]),
  colheita('Época da colheita', [
    'Agricultores contratando',
    'Caravana com carroças cheias de itens',
    'Comerciantes indo buscar comida',
    'Ladrões de colheitas',
  ]),
  guerra('Devastação da guerra', [
    'Refugiados famintos',
    'Campos e casas incendiados',
    'Corpos e mais corpos podres',
    'Patrulha bloqueando a estrada',
  ]);

  final String rotulo;

  /// Entradas de 1–4, 5–7, 8–9 e 10 no 1d10.
  final List<String> entradas;
  const OcasiaoDaViagem(this.rotulo, this.entradas);

  String doDado(int d) =>
      entradas[switch (d) {
        <= 4 => 0,
        <= 7 => 1,
        <= 9 => 2,
        _ => 3,
      }];
}

class PanoDeFundo implements Ficha {
  final OcasiaoDaViagem ocasiao;
  final int dado;

  const PanoDeFundo(this.ocasiao, this.dado);

  @override
  String get titulo => ocasiao.doDado(dado);

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('${ocasiao.rotulo}, Tabela 9.16, 1d10: $dado', titulo),
  ];
}

// ---------------------------------------------------------------------------
// Fuga e perseguição
// ---------------------------------------------------------------------------

/// Faixa de velocidade da Tabela 6.16: 1–5, 6–9, 10–15 e 16 ou mais.
int _faixa(int velocidade) => switch (velocidade) {
  <= 5 => 0,
  <= 9 => 1,
  <= 15 => 2,
  _ => 3,
};

/// Livro II, Tabela 6.16 (p. 85): linha do perseguidor, coluna do fugitivo;
/// o fugitivo foge com 1 a N em 1d6.
const _chancesDeFuga = [
  [3, 4, 4, 4],
  [2, 3, 4, 4],
  [2, 2, 3, 4],
  [2, 2, 2, 3],
];

/// Chance de fuga, de 1 a 6 em 1d6. Cada modificador de fuga (mata
/// fechada, labirinto, multidão) soma 1; 6 é fuga certa (Livro II, p. 85).
int chanceDeFuga({
  required int perseguidor,
  required int fugitivo,
  int modificadores = 0,
}) {
  final base = _chancesDeFuga[_faixa(perseguidor)][_faixa(fugitivo)];
  return (base + modificadores).clamp(1, 6);
}

enum DesfechoDaRodada {
  /// Os fugitivos escaparam.
  fuga('Fuga'),

  /// Os perseguidores alcançaram os fugitivos: começa um combate.
  alcancados('Alcançados'),

  /// Ninguém desistiu nem foi alcançado: os fugitivos decidem se param.
  continua('A perseguição continua');

  final String rotulo;
  const DesfechoDaRodada(this.rotulo);
}

/// Uma rodada de perseguição, passo a passo (Livro II, p. 85 e 86).
class RodadaDePerseguicao implements Ficha {
  final int numero;
  final int chance;

  /// 1–3 em 1d6 de a distração fazer os perseguidores desistirem.
  final int? dadoDaDistracao;

  /// 1d6 do teste de fuga; nulo quando a fuga é certa ou a distração
  /// resolveu antes.
  final int? dadoDaFuga;

  /// 2d6 contra o moral dos perseguidores.
  final int? dadoDoMoral;
  final int? moral;

  /// 1–3 em 1d6 de os perseguidores, mais rápidos, alcançarem.
  final int? dadoDoAlcance;
  final bool perseguidoresMaisRapidos;

  final DesfechoDaRodada desfecho;

  const RodadaDePerseguicao({
    required this.numero,
    required this.chance,
    this.dadoDaDistracao,
    this.dadoDaFuga,
    this.dadoDoMoral,
    this.moral,
    this.dadoDoAlcance,
    required this.perseguidoresMaisRapidos,
    required this.desfecho,
  });

  @override
  String get titulo => 'Rodada $numero: ${desfecho.rotulo.toLowerCase()}';

  String get _chanceTexto => chance >= 6 ? 'fuga certa' : '1–$chance em 1d6';

  @override
  List<MapEntry<String, String>> campos() => [
    if (dadoDaDistracao case final d?)
      MapEntry(
        'Distração, 1–3 em 1d6: $d',
        d <= 3
            ? 'Os perseguidores ficam com a isca e desistem.'
            : 'Os perseguidores ignoram a isca.',
      ),
    if (dadoDaDistracao == null || dadoDaDistracao! > 3)
      MapEntry(
        dadoDaFuga == null
            ? 'Teste de fuga, $_chanceTexto'
            : 'Teste de fuga, $_chanceTexto: $dadoDaFuga',
        dadoDaFuga == null || dadoDaFuga! <= chance
            ? 'Os fugitivos escapam.'
            : 'Não escapam.',
      ),
    if (dadoDoMoral case final m?)
      MapEntry(
        'Moral dos perseguidores ($moral), 2d6: $m',
        m > moral! ? 'Falham e desistem da perseguição.' : 'Não desistem.',
      ),
    if (dadoDoAlcance case final a?)
      MapEntry(
        'Perseguidores mais rápidos, 1–3 em 1d6: $a',
        a <= 3 ? 'Alcançam os fugitivos: começa um combate.' : 'Não alcançam.',
      )
    else if (desfecho == DesfechoDaRodada.continua)
      const MapEntry(
        'Alcance',
        'Os perseguidores não são mais rápidos e não alcançam.',
      ),
    if (desfecho == DesfechoDaRodada.continua)
      const MapEntry(
        'Agora',
        'Os fugitivos decidem: param e lutam, ou seguem fugindo e testam de '
            'novo na rodada seguinte.',
      ),
  ];
}

/// Uma perseguição inteira, rodada a rodada.
class Perseguicao {
  final DiceRoller _dados;

  /// Movimento do mais lento de cada grupo.
  int perseguidor;
  int fugitivo;

  /// Modificadores de fuga: cada um soma 1 à chance.
  int modificadores;

  /// Moral dos perseguidores (2 a 12), quando são monstros ou personagens
  /// do Mestre; nulo quando são os jogadores, que decidem sozinhos.
  int? moral;

  final List<RodadaDePerseguicao> rodadas = [];

  Perseguicao({
    DiceRoller? dados,
    this.perseguidor = 9,
    this.fugitivo = 9,
    this.modificadores = 0,
    this.moral,
  }) : _dados = dados ?? DiceRoller();

  bool get acabou =>
      rodadas.isNotEmpty && rodadas.last.desfecho != DesfechoDaRodada.continua;

  int get chance => chanceDeFuga(
    perseguidor: perseguidor,
    fugitivo: fugitivo,
    modificadores: modificadores,
  );

  void recomecar() => rodadas.clear();

  /// Joga a rodada seguinte. Com [distracao], os fugitivos largam algo
  /// para trás antes do teste de fuga.
  RodadaDePerseguicao rodada({bool distracao = false}) {
    if (acabou) recomecar();
    final numero = rodadas.length + 1;
    final c = chance;
    final maisRapidos = perseguidor > fugitivo;
    RodadaDePerseguicao fim(
      DesfechoDaRodada d, {
      int? distr,
      int? fuga,
      int? mor,
      int? alc,
    }) {
      final r = RodadaDePerseguicao(
        numero: numero,
        chance: c,
        dadoDaDistracao: distr,
        dadoDaFuga: fuga,
        dadoDoMoral: mor,
        moral: mor == null ? null : moral,
        dadoDoAlcance: alc,
        perseguidoresMaisRapidos: maisRapidos,
        desfecho: d,
      );
      rodadas.add(r);
      return r;
    }

    int? distr;
    if (distracao) {
      distr = _dados.rollDice(1, 6);
      if (distr <= 3) return fim(DesfechoDaRodada.fuga, distr: distr);
    }
    if (c >= 6) return fim(DesfechoDaRodada.fuga, distr: distr);
    final fuga = _dados.rollDice(1, 6);
    if (fuga <= c) return fim(DesfechoDaRodada.fuga, distr: distr, fuga: fuga);
    // A perseguição continua: 1) moral; 2) alcance; 3) os fugitivos decidem.
    int? mor;
    if (moral != null) {
      mor = _dados.rollDice(2, 6);
      if (mor > moral!) {
        return fim(DesfechoDaRodada.fuga, distr: distr, fuga: fuga, mor: mor);
      }
    }
    int? alc;
    if (maisRapidos) {
      alc = _dados.rollDice(1, 6);
      if (alc <= 3) {
        return fim(
          DesfechoDaRodada.alcancados,
          distr: distr,
          fuga: fuga,
          mor: mor,
          alc: alc,
        );
      }
    }
    return fim(
      DesfechoDaRodada.continua,
      distr: distr,
      fuga: fuga,
      mor: mor,
      alc: alc,
    );
  }

  /// O que vem depois de uma fuga (Livro II, p. 86).
  String? get depois {
    if (!acabou || rodadas.last.desfecho != DesfechoDaRodada.fuga) return null;
    final n = rodadas.length;
    return 'Os fugitivos correram $n ${n == 1 ? 'rodada' : 'rodadas'} na '
        'velocidade máxima, para onde o Mestre decidir, sem mapear. Se '
        'entraram em área desconhecida, estão perdidos.';
  }
}

// ---------------------------------------------------------------------------
// Viagem por água
// ---------------------------------------------------------------------------

/// Livro II, Tabela 5.11 (p. 55). O movimento é em Hex por dia, como o de
/// viagem a pé (p. 75): cada Hex tem uns 6 km.
enum Embarcacao {
  barcaca(
    'Barcaça',
    10,
    40,
    [18],
    0,
    true,
    '8 pessoas ou 300 kg',
    'Só o condutor',
    '4.000 PO',
  ),
  canoa(
    'Canoa',
    12,
    10,
    [18],
    0,
    true,
    '1 pessoa ou 50 kg',
    'Só o condutor',
    '100 PO',
  ),
  barcoAVela(
    'Barco à vela',
    11,
    90,
    [36],
    1,
    false,
    '15 pessoas ou 1.000 kg',
    '1 capitão e 5 marinheiros',
    '2.000 PO',
  ),
  navioAVela(
    'Navio à vela',
    10,
    150,
    [36],
    2,
    false,
    '45 pessoas ou 3.000 kg',
    '1 capitão e 20 marinheiros',
    '20.000 PO',
  ),
  galeao(
    'Galeão',
    12,
    180,
    [45],
    3,
    false,
    '50 pessoas ou 10.000 kg',
    '1 capitão e 40 marinheiros',
    '50.000 PO',
  ),
  // O livro dá MV 27/54 à trirreme, que tem velas e remos.
  trirreme(
    'Trirreme',
    12,
    220,
    [27, 54],
    1,
    true,
    '80 soldados',
    '1 capitão, 20 marinheiros e 150 remadores',
    '30.000 PO',
  );

  final String rotulo;
  final int ca;
  final int pv;
  final List<int> movimentos;
  final int mastros;
  final bool remos;
  final String carga;
  final String tripulacao;
  final String custo;

  const Embarcacao(
    this.rotulo,
    this.ca,
    this.pv,
    this.movimentos,
    this.mastros,
    this.remos,
    this.carga,
    this.tripulacao,
    this.custo,
  );

  String get propulsao => switch ((mastros, remos)) {
    (0, _) => 'remos',
    (final m, false) => 'velas (${m == 1 ? '1 mastro' : '$m mastros'})',
    (_, true) => 'velas e remos',
  };

  String get resumo =>
      'CA $ca, PV $pv, MV ${movimentos.join('/')}, $propulsao. Carga: '
      '$carga. Tripulação: $tripulacao. Custo: $custo.';
}

enum Aguas {
  mar('Mar (vento a cada dia)', 1),
  rioAFavor('Rio a favor da corrente', 2),
  rioContra('Rio contra a corrente', 0.25);

  final String rotulo;

  /// Quanto a corrente multiplica o movimento do dia (Livro II, p. 79).
  final double fator;
  const Aguas(this.rotulo, this.fator);
}

/// Livro II, Tabela 6.13 (p. 79): condição do vento em 2d6.
enum Vento {
  calmaria('Calmaria', 'Sem vento: não dá para velejar.'),
  normal('Ventos', 'Deslocamento normal.'),
  tempestade('Tempestade', 'A embarcação vai para onde o mar quiser.');

  final String rotulo;
  final String efeito;
  const Vento(this.rotulo, this.efeito);
}

Vento ventoDoDado(int d) => switch (d) {
  <= 2 => Vento.calmaria,
  <= 11 => Vento.normal,
  _ => Vento.tempestade,
};

/// Direções do diagrama de tempestades (Livro II, p. 80), em 1d8, a partir
/// da proa e no sentido horário.
const direcoesDaTempestade = [
  'em frente, pela proa',
  'à frente e a estibordo',
  'a estibordo',
  'para trás e a estibordo',
  'para trás, pela popa',
  'para trás e a bombordo',
  'a bombordo',
  'à frente e a bombordo',
];

/// 4.5 vira "4,5"; 36.0 vira "36".
String numeroComVirgula(double n) {
  if (n == n.roundToDouble()) return n.toInt().toString();
  var t = n.toStringAsFixed(2);
  while (t.endsWith('0')) {
    t = t.substring(0, t.length - 1);
  }
  return t.replaceAll('.', ',');
}

/// Um dia de viagem por água.
class DiaNaAgua implements Ficha {
  final int numero;
  final Embarcacao embarcacao;
  final int mv;
  final Aguas aguas;
  final int? dadoDoVento;
  final bool ancorada;
  final int? multiplicador;
  final int? direcao;
  final int? dadoDaCosta;
  final int? dadoDoNaufragio;
  final bool comCapitao;
  final int? dadoDoNevoeiro;

  const DiaNaAgua({
    required this.numero,
    required this.embarcacao,
    required this.mv,
    required this.aguas,
    this.dadoDoVento,
    this.ancorada = false,
    this.multiplicador,
    this.direcao,
    this.dadoDaCosta,
    this.dadoDoNaufragio,
    this.comCapitao = true,
    this.dadoDoNevoeiro,
  });

  Vento? get vento => switch (dadoDoVento) {
    final d? => ventoDoDado(d),
    null => null,
  };

  bool get _tempestade => vento == Vento.tempestade;

  /// Chance de naufrágio na tempestade: 2 em 1d6, ou 1 com dois mastros
  /// ou mais.
  int get chanceDeNaufragio => embarcacao.mastros >= 2 ? 1 : 2;

  bool get encalhou => dadoDaCosta != null && dadoDaCosta! <= 3;

  bool get naufragou =>
      dadoDoNaufragio != null && dadoDoNaufragio! <= chanceDeNaufragio;

  /// Hex percorridos no dia.
  double get hex {
    if (_tempestade) return ancorada ? 0 : (mv * multiplicador!).toDouble();
    if (vento == Vento.calmaria) {
      if (!embarcacao.remos) return 0;
      // Sem vento só os remos: a trirreme (27/54) anda o MV menor, que
      // lemos como o dos remos sozinhos.
      final soRemos = embarcacao.movimentos.reduce((a, b) => a < b ? a : b);
      return (mv < soRemos ? mv : soRemos) * aguas.fator;
    }
    return mv * aguas.fator;
  }

  @override
  String get titulo {
    final h = hex;
    final km = h * 6;
    final base =
        'Dia $numero: ${numeroComVirgula(h)} Hex (${numeroComVirgula(km)} km)';
    if (naufragou) return '$base e naufrágio';
    if (encalhou) return '$base e encalhe';
    return base;
  }

  @override
  List<MapEntry<String, String>> campos() => [
    if (aguas != Aguas.mar)
      MapEntry(
        aguas.rotulo,
        aguas == Aguas.rioAFavor
            ? 'A corrente dobra o movimento.'
            : 'A corrente divide o movimento por quatro.',
      ),
    if (vento case final v?)
      MapEntry(
        'Vento, Tabela 6.13, 2d6: $dadoDoVento',
        '${v.rotulo}. ${v.efeito}'
            '${v == Vento.calmaria && embarcacao.remos ? ' Os remos seguem.' : ''}',
      ),
    if (_tempestade && ancorada)
      const MapEntry('Porto', 'O capitão lançou âncora em porto protegido.'),
    if (multiplicador case final m?)
      MapEntry('Arrastada, MV × 1d3: $m', '$mv × $m = ${mv * m} Hex.'),
    if (direcao case final d?)
      MapEntry('Direção, 1d8: $d', direcoesDaTempestade[d - 1]),
    if (dadoDaCosta case final c?)
      MapEntry(
        'Paralelo à costa, 1–3 em 1d8: $c',
        c <= 3
            ? 'Chega perto demais e encalha ou naufraga na praia.'
            : 'Fica longe da costa.',
      ),
    if (dadoDoNaufragio case final n?)
      MapEntry(
        'Naufrágio, $chanceDeNaufragio em 1d6: $n',
        naufragou ? 'A água invade e o barco afunda.' : 'Aguenta.',
      ),
    if (_tempestade && !ancorada && !comCapitao)
      const MapEntry(
        'Perdidos',
        'Sem capitão nem navegador, ninguém sabe onde estão.',
      ),
    if (dadoDoNevoeiro case final n?)
      MapEntry(
        'Nevoeiro, 10% em 1d100: $n',
        n <= 10
            ? 'Nevoeiro: terra e barcos só se veem no mesmo Hex.'
            : 'Sem nevoeiro: terra visível a 6 Hex, barcos a 2 Hex.',
      ),
  ];
}

class GeradorDeViagemPorAgua {
  final DiceRoller _dados;
  GeradorDeViagemPorAgua([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Um dia de viagem. No mar, o vento é rolado uma vez ao dia (Livro II,
  /// p. 80); nos rios, só a corrente conta.
  DiaNaAgua dia(
    int numero, {
    required Embarcacao embarcacao,
    required int mv,
    Aguas aguas = Aguas.mar,
    bool comCapitao = true,
    bool paraleloACosta = false,
    bool ancorada = false,
  }) {
    if (aguas != Aguas.mar) {
      return DiaNaAgua(
        numero: numero,
        embarcacao: embarcacao,
        mv: mv,
        aguas: aguas,
      );
    }
    final vento = _dados.rollDice(2, 6);
    if (ventoDoDado(vento) != Vento.tempestade) {
      return DiaNaAgua(
        numero: numero,
        embarcacao: embarcacao,
        mv: mv,
        aguas: aguas,
        dadoDoVento: vento,
        dadoDoNevoeiro: _dados.rollDice(1, 100),
      );
    }
    if (ancorada) {
      return DiaNaAgua(
        numero: numero,
        embarcacao: embarcacao,
        mv: mv,
        aguas: aguas,
        dadoDoVento: vento,
        ancorada: true,
      );
    }
    final multiplicador = _dados.rollDice(1, 3);
    final direcao = _dados.rollDice(1, 8);
    final costa = paraleloACosta ? _dados.rollDice(1, 8) : null;
    return DiaNaAgua(
      numero: numero,
      embarcacao: embarcacao,
      mv: mv,
      aguas: aguas,
      dadoDoVento: vento,
      multiplicador: multiplicador,
      direcao: direcao,
      dadoDaCosta: costa,
      dadoDoNaufragio: _dados.rollDice(1, 6),
      comCapitao: comCapitao,
    );
  }
}
