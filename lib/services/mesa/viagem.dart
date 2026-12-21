// services/mesa/viagem.dart
//
// Pano de fundo para viagens (Livro II, Tabela 9.16, p. 142) e fuga e
// perseguição (Livro II, Tabela 6.16, p. 85 e 86).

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
