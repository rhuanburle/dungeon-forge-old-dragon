// services/mesa/seguidores.dart
//
// Seguidores do Modo Legado, que chegam no 11º nível (Livro II, Tabelas 6.4
// a 6.11, p. 62 a 69), e o custo deles por mês (p. 70).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'funil.dart' show modificadorDeAtributo;

/// Uma subtabela em 2d6, pelo maior resultado de cada faixa. Linha nula
/// manda rolar na subtabela especial.
typedef Subtabela = List<(int, String?)>;

/// As quatro subtabelas de uma classe básica: o chefe (Líder, ou Bedel do
/// Mago), o grupo (Tropa, Acólito, Agentes, Aprendizes) e as especiais.
class SeguidoresDeClasseBasica {
  final String nomeDoChefe;
  final String nomeDoGrupo;
  final String nomeDoGrupoEspecial;
  final Subtabela chefe;
  final Subtabela grupo;
  final Subtabela chefeEspecial;
  final Subtabela grupoEspecial;

  const SeguidoresDeClasseBasica(
    this.nomeDoChefe,
    this.nomeDoGrupo,
    this.nomeDoGrupoEspecial,
    this.chefe,
    this.grupo,
    this.chefeEspecial,
    this.grupoEspecial,
  );
}

enum ClasseDoPatrono {
  guerreiro('Guerreiro', '6.4', 62),
  barbaro('Bárbaro', '6.5', 63),
  paladino('Paladino', '6.5', 63),
  arqueiro('Arqueiro', '6.5', 63),
  anaoAventureiro('Anão aventureiro', '6.5', 63),
  clerigo('Clérigo', '6.6', 64),
  druida('Druida', '6.7', 65),
  academico('Acadêmico', '6.7', 65),
  xama('Xamã', '6.7', 65),
  proscrito('Proscrito', '6.7', 65),
  ladrao('Ladrão', '6.8', 66),
  ranger('Ranger', '6.9', 67),
  bardo('Bardo', '6.9', 67),
  assassino('Assassino', '6.9', 67),
  halflingAventureiro('Halfling aventureiro', '6.9', 67),
  mago('Mago', '6.10', 68),
  ilusionista('Ilusionista', '6.11', 69),
  necromante('Necromante', '6.11', 69),
  bruxo('Bruxo', '6.11', 69),
  elfoAventureiro('Elfo aventureiro', '6.11', 69);

  final String rotulo;
  final String tabela;
  final int pagina;
  const ClasseDoPatrono(this.rotulo, this.tabela, this.pagina);

  /// Classes básicas têm líder e grupo; as especializações, uma subtabela.
  SeguidoresDeClasseBasica? get basica => switch (this) {
    guerreiro => const SeguidoresDeClasseBasica(
      'Líder',
      'Tropa',
      'Tropa especial',
      _guerreiroLider,
      _guerreiroTropa,
      _guerreiroLiderEsp,
      _guerreiroTropaEsp,
    ),
    clerigo => const SeguidoresDeClasseBasica(
      'Líder',
      'Acólito',
      'Acólito especial',
      _clerigoLider,
      _clerigoTropa,
      _clerigoLiderEsp,
      _clerigoTropaEsp,
    ),
    ladrao => const SeguidoresDeClasseBasica(
      'Líder',
      'Agentes',
      'Agente especial',
      _ladraoLider,
      _ladraoTropa,
      _ladraoLiderEsp,
      _ladraoTropaEsp,
    ),
    mago => const SeguidoresDeClasseBasica(
      'Bedel',
      'Aprendizes',
      'Aprendiz especial',
      _magoLider,
      _magoTropa,
      _magoLiderEsp,
      _magoTropaEsp,
    ),
    _ => null,
  };

  Subtabela? get especializacao => switch (this) {
    barbaro => _barbaro,
    paladino => _paladino,
    arqueiro => _arqueiro,
    anaoAventureiro => _anao,
    druida => _druida,
    academico => _academico,
    xama => _xama,
    proscrito => _proscrito,
    ranger => _ranger,
    bardo => _bardo,
    assassino => _assassino,
    halflingAventureiro => _halfling,
    ilusionista => _ilusionista,
    necromante => _necromante,
    bruxo => _bruxo,
    elfoAventureiro => _elfo,
    _ => null,
  };
}

/// Todas as subtabelas, para os testes de cobertura.
List<Subtabela> get todasAsSubtabelasDeSeguidores => [
  for (final c in ClasseDoPatrono.values) ...[
    if (c.basica case final b?) ...[
      b.chefe,
      b.grupo,
      b.chefeEspecial,
      b.grupoEspecial,
    ],
    ?c.especializacao,
  ],
];

String? _linha(Subtabela t, int d) => t.firstWhere((l) => d <= l.$1).$2;
int _indice(Subtabela t, int d) => t.indexWhere((l) => d <= l.$1);

/// Quantos e de quantos DV: "12 piqueiros de 2 DV" dá (12, 2); "Humano
/// guerreiro de 4º nível" dá (1, 4), contando o nível como DV. Sem DV nem
/// nível (os animais), nulo.
(int, int)? quantosEDv(String linha) {
  // O que vem entre parênteses é nota ("escolhido no 1º nível" é o nível
  // do Xamã, não do animal).
  linha = linha.replaceAll(RegExp(r'\([^)]*\)'), '');
  final n = RegExp(r'^(\d+) ').firstMatch(linha);
  final dv =
      RegExp(r'(\d+) DV').firstMatch(linha) ??
      RegExp(r'(\d+)º nível').firstMatch(linha);
  if (dv == null) return null;
  return (n == null ? 1 : int.parse(n[1]!), int.parse(dv[1]!));
}

/// Livro II, p. 70: cada seguidor custa 2 PO por DV ao mês, e quem tem 1
/// DV ou menos custa 2 PO.
int? custoMensal(String linha) {
  final q = quantosEDv(linha);
  if (q == null) return null;
  final (n, dv) = q;
  return n * (dv < 1 ? 1 : dv) * 2;
}

/// Uma rolagem nas tabelas de seguidores.
class RolagemDeSeguidor {
  final String subtabela;
  final int dado;

  /// Quando a linha manda para a especial: o nome dela e o novo 2d6.
  final String? especial;
  final int? dadoEspecial;
  final String linha;
  final bool repetida;

  const RolagemDeSeguidor({
    required this.subtabela,
    required this.dado,
    this.especial,
    this.dadoEspecial,
    required this.linha,
    this.repetida = false,
  });

  String get rotulo => [
    '$subtabela, 2d6: $dado',
    if (especial != null) '$especial, 2d6: $dadoEspecial',
  ].join('; ');
}

class SeguidoresDoPatrono implements Ficha {
  final ClasseDoPatrono classe;
  final int carisma;
  final List<RolagemDeSeguidor> rolagens;

  const SeguidoresDoPatrono(this.classe, this.carisma, this.rolagens);

  Iterable<String> get _validas => [
    for (final r in rolagens)
      if (!r.repetida) r.linha,
  ];

  /// Soma do custo mensal das linhas que têm DV ou nível.
  int get custo => _validas.fold(0, (s, l) => s + (custoMensal(l) ?? 0));

  bool get _semCusto => _validas.any((l) => custoMensal(l) == null);

  @override
  String get titulo => 'Seguidores de ${classe.rotulo.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    for (final r in rolagens)
      MapEntry(
        r.rotulo,
        r.repetida ? 'Repetido: não conta (${r.linha}).' : r.linha,
      ),
    MapEntry(
      'Custo por mês, 2 PO por DV',
      '$custo PO${_semCusto ? ', mais os animais, pelo DV de cada um' : ''}.',
    ),
    if (_validas.any((l) => l.contains('mágic')))
      const MapEntry(
        'Itens mágicos',
        'Role as armas e armaduras mágicas no Capítulo 8 (p. 101).',
      ),
  ];
}

class GeradorDeSeguidores {
  final DiceRoller _dados;
  GeradorDeSeguidores([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Classe básica: um 2d6 no chefe e um no grupo, mais um no grupo por
  /// ponto de modificador positivo de Carisma. Especialização: dois 2d6,
  /// mais um por ponto. Resultados repetidos não contam.
  SeguidoresDoPatrono gerar(ClasseDoPatrono classe, int carisma) {
    final extras = modificadorDeAtributo(carisma).clamp(0, 9);
    final rolagens = <RolagemDeSeguidor>[];
    final vistos = <(String, int)>{};

    void rolar(String nome, Subtabela t, String? nomeEsp, Subtabela? esp) {
      final d = _dados.rollDice(2, 6);
      final linha = _linha(t, d);
      if (linha != null || esp == null) {
        rolagens.add(
          RolagemDeSeguidor(
            subtabela: nome,
            dado: d,
            linha: linha!,
            repetida: !vistos.add((nome, _indice(t, d))),
          ),
        );
        return;
      }
      final de = _dados.rollDice(2, 6);
      rolagens.add(
        RolagemDeSeguidor(
          subtabela: nome,
          dado: d,
          especial: nomeEsp,
          dadoEspecial: de,
          linha: _linha(esp, de)!,
          repetida: !vistos.add((nomeEsp!, _indice(esp, de))),
        ),
      );
    }

    if (classe.basica case final b?) {
      rolar(
        b.nomeDoChefe,
        b.chefe,
        '${b.nomeDoChefe} especial',
        b.chefeEspecial,
      );
      for (var i = 0; i < 1 + extras; i++) {
        rolar(b.nomeDoGrupo, b.grupo, b.nomeDoGrupoEspecial, b.grupoEspecial);
      }
    } else {
      for (var i = 0; i < 2 + extras; i++) {
        rolar(classe.rotulo, classe.especializacao!, null, null);
      }
    }
    return SeguidoresDoPatrono(classe, carisma, rolagens);
  }
}

// ---------------------------------------------------------------------------
// Livro II, Tabelas 6.4 a 6.11 (p. 62 a 69)
// ---------------------------------------------------------------------------

const _guerreiroLider = <(int, String?)>[
  (3, 'Humano guerreiro de 4º nível: armadura de placas e espada mágica'),
  (5, 'Humano guerreiro de 3º nível: armadura de placas e espada longa'),
  (7, 'Humano guerreiro de 2º nível: cota de malha e espada longa'),
  (9, 'Humano guerreiro de 2º nível: armadura de placas e espada longa'),
  (12, null),
];

const _guerreiroTropa = <(int, String?)>[
  (3, '12 piqueiros de 2 DV: armadura de couro batido, pique e espada curta'),
  (5, '18 soldados pesados de 1 DV: armadura de couro batido e espada longa'),
  (7, '12 soldados leves de 1 DV: armadura de couro e espada curta'),
  (9, '18 soldados leves de 1 DV: armadura de couro e espada curta'),
  (12, null),
];

const _guerreiroLiderEsp = <(int, String?)>[
  (3, 'Anão guerreiro de 6º nível: armadura completa mágica e arma mágica'),
  (5, 'Elfo guerreiro de 5º nível: armadura de placas e arma mágica'),
  (7, 'Humano guerreiro de 5º nível: armadura de placas e arma mágica'),
  (9, 'Anão guerreiro de 5º nível: armadura de placas e arma mágica'),
  (12, 'Humano guerreiro de 7º nível: armadura completa mágica e arma mágica'),
];

const _guerreiroTropaEsp = <(int, String?)>[
  (
    3,
    '8 cavaleiros de guerra de 2 DV: cavalo de guerra, armadura de placas, lança longa e espada bastarda',
  ),
  (
    5,
    '6 cavaleiros leves de 1 DV: cavalo de montaria, cota de malha, lança longa e espada longa',
  ),
  (
    7,
    '10 arqueiros de 1 DV: armadura de couro batido, arco curto e espada curta',
  ),
  (9, '10 besteiros de 1 DV: armadura de couro batido, besta e espada curta'),
  (
    12,
    '10 cavaleiros de guerra de 2 DV: cavalo de guerra, armadura de placas, lança longa e espada bastarda',
  ),
];

const _barbaro = <(int, String?)>[
  (
    3,
    '6 bárbaros montados de 1 DV: cavalo de montaria, armadura de couro batido e espadas longas',
  ),
  (5, 'Xamã humano de 3º nível: armadura de couro batido e clava'),
  (7, '18 bárbaros soldados leves de 1 DV: armadura de couro e espada curta'),
  (
    9,
    '12 bárbaros arqueiros de 1 DV: armadura de couro batido, arco curto e espada curta',
  ),
  (12, 'Bárbaro humano de 7º nível: armadura de couro batido e espada longa'),
];

const _paladino = <(int, String?)>[
  (3, '1 paladino anão de 7º nível: armadura completa mágica e arma mágica'),
  (
    5,
    '6 paladinos montados de 1 DV: cavalo de guerra, armadura de placas, lança longa e espada bastarda',
  ),
  (7, '18 soldados leves de 1 DV: armadura de couro e espada longa'),
  (9, '12 soldados pesados de 2 DV: armadura de couro batido e espada longa'),
  (12, '2 paladinos elfos de 5º nível: armadura de placas e arma mágica'),
];

const _arqueiro = <(int, String?)>[
  (
    3,
    '6 arqueiros montados de 1 DV: cavalo de montaria, armadura de couro batido e arco longo',
  ),
  (
    5,
    'Arqueiro elfo de 6º nível: armadura de couro batido e arco longo mágico',
  ),
  (7, '18 arqueiros leves de 1 DV: armadura de couro e arco curto'),
  (9, '12 arqueiros pesados de 2 DV: armadura de couro batido e arco longo'),
  (11, '2 arqueiros elfos de 4º nível: armadura de couro e arco longo'),
  (
    12,
    'Arqueiro humano de 7º nível: armadura de couro batido mágica e arco longo mágico',
  ),
];

const _anao = <(int, String?)>[
  (
    3,
    '1 guerreiro anão de 8º nível: armadura completa mágica e machado de batalha mágico',
  ),
  (
    5,
    '4 anões aventureiros de 5º nível: armadura de placas e machado de batalha',
  ),
  (7, '18 anões aventureiros de 1 DV: armadura de couro e machado'),
  (
    9,
    '12 anões aventureiros de 2 DV: armadura de couro batido e martelo de batalha',
  ),
  (
    11,
    '6 anões montados de 1 DV: pônei de guerra, cota de malha, lança longa e martelo de batalha',
  ),
  (
    12,
    '2 paladinos anões de 5º nível: armadura de placas e martelo de batalha mágico',
  ),
];

const _clerigoLider = <(int, String?)>[
  (3, 'Humano clérigo de 4º nível: armadura de placas e maça mágica'),
  (5, 'Humano clérigo de 3º nível: armadura de placas e martelo de batalha'),
  (7, 'Humano clérigo de 2º nível: cota de malha e maça'),
  (9, 'Humano clérigo de 2º nível: armadura de placas e maça'),
  (12, null),
];

const _clerigoTropa = <(int, String?)>[
  (3, '12 clérigos de 1º nível'),
  (5, '18 aprendizes de clérigo de 1 DV'),
  (7, '12 aprendizes de clérigo de 1 DV'),
  (9, '18 aprendizes de clérigo de 1 DV'),
  (12, null),
];

const _clerigoLiderEsp = <(int, String?)>[
  (3, 'Anão clérigo de 6º nível: armadura completa mágica e maça mágica'),
  (5, 'Elfo clérigo de 5º nível: armadura de placas e maça mágica'),
  (7, 'Humano clérigo de 5º nível: armadura de placas e maça mágica'),
  (9, 'Anão clérigo de 5º nível: armadura de placas e martelo mágico'),
  (12, 'Humano clérigo de 7º nível: armadura completa mágica e martelo mágico'),
];

const _clerigoTropaEsp = <(int, String?)>[
  (
    3,
    '8 cavaleiros de guerra de 2 DV: cavalo de guerra, armadura de placas, lança longa e espada bastarda',
  ),
  (
    5,
    '6 cavaleiros leves de 1 DV: cavalo de montaria, cota de malha, lança longa e espada longa',
  ),
  (
    7,
    '10 arqueiros de 1 DV: armadura de couro batido, arco curto e espada curta',
  ),
  (9, '10 besteiros de 1 DV: armadura de couro batido, besta e espada curta'),
  (
    12,
    '10 cavaleiros de guerra de 2 DV: cavalo de guerra, armadura de placas, lança longa e espada bastarda',
  ),
];

const _druida = <(int, String?)>[
  (3, '3 animais médios (águia, leão)'),
  (5, 'Elfo druida de 5º nível: armadura de couro batido e bordões'),
  (7, '18 druidas de 1 DV: armadura acolchoada e bordões'),
  (9, '12 druidas de 2 DV: armadura de couro e bordões'),
  (
    12,
    'Humano druida de 7º nível: armadura de couro batido mágica e bordão mágico',
  ),
];

const _academico = <(int, String?)>[
  (3, '1 acadêmico anão de 7º nível: armadura completa mágica e maça mágica'),
  (5, '8 acadêmicos de 1 DV: cota de malha e maça'),
  (7, '18 acadêmicos soldados leves de 1 DV: armadura de couro e martelo'),
  (
    9,
    '12 acadêmicos soldados pesados de 2 DV: armadura de couro batido e maça',
  ),
  (12, '2 acadêmicos elfos de 5º nível: armadura de placas e maça mágica'),
];

const _xama = <(int, String?)>[
  (3, '1 animal (do mesmo tipo do animal sagrado escolhido no 1º nível)'),
  (5, 'Bárbaro humano de 6º nível: armadura de couro batido e montante'),
  (7, '18 xamãs soldados leves de 1 DV: armadura de couro e clavas'),
  (9, '12 xamãs soldados pesados de 2 DV: armadura de couro batido e clavas'),
  (
    11,
    '8 xamãs montados de 1 DV: cavalo de montaria, armadura de couro, lança longa e clavas',
  ),
  (12, '2 xamãs de 5º nível: armadura de couro e clavas'),
];

const _proscrito = <(int, String?)>[
  (
    3,
    '1 proscrito de 7º nível: armadura completa mágica e espada longa mágica',
  ),
  (5, 'Ladrão humano de 6º nível: armadura de couro batido e espada curta'),
  (7, '18 proscritos soldados leves de 1 DV: armadura de couro e espada curta'),
  (
    9,
    '12 proscritos soldados pesados de 2 DV: armadura de couro batido e espada longa',
  ),
  (
    11,
    '8 proscritos montados de 1 DV: cavalo de montaria, cota de malha, lança longa e espada curta',
  ),
  (12, '2 proscritos de 5º nível: armadura de placas e espada mágica'),
];

const _ladraoLider = <(int, String?)>[
  (3, 'Humano ladrão de 4º nível: armadura de couro e espada curta'),
  (5, 'Humano ladrão de 3º nível: armadura de couro e adagas'),
  (7, 'Humano ladrão de 2º nível: armadura acolchoada e adagas'),
  (9, 'Humano ladrão de 2º nível: armadura de couro e adagas'),
  (12, null),
];

const _ladraoTropa = <(int, String?)>[
  (3, '12 ladrões de 1º nível'),
  (5, '18 aprendizes de ladrão de 1 DV'),
  (7, '12 aprendizes de ladrão de 1 DV'),
  (9, '18 aprendizes de ladrão de 1 DV'),
  (12, null),
];

const _ladraoLiderEsp = <(int, String?)>[
  (3, 'Halfling ladrão de 6º nível: armadura de couro e espada curta mágica'),
  (5, 'Elfo ladrão de 5º nível: armadura de couro e espada curta mágica'),
  (7, 'Humano ladrão de 5º nível: armadura de couro e espada curta mágica'),
  (9, 'Halfling ladrão de 5º nível: armadura de couro e espada curta mágica'),
  (12, 'Humano ladrão de 7º nível: armadura de couro e espada curta mágica'),
];

const _ladraoTropaEsp = <(int, String?)>[
  (3, '8 ladrões halflings de 2º nível: armadura acolchoada e adagas'),
  (
    5,
    '6 proscritos humanos de 1º nível: armadura acolchoada, arco curto e espada curta',
  ),
  (
    7,
    '10 ladrões humanos de 1º nível: armadura de couro, besta e espada curta',
  ),
  (9, '10 ladrões elfos de 1º nível: armadura de couro, besta e espada curta'),
  (
    11,
    '4 assassinos de 1º nível: armadura de couro, arco curto e espada curta',
  ),
  (12, '5 bardos de 2º nível: armadura de couro e espada curta'),
];

const _ranger = <(int, String?)>[
  (
    3,
    '1 companheiro animal adicional de tamanho grande como um urso ou cavalo',
  ),
  (5, '4 animais médios (águia, leão)'),
  (7, '18 rangers de 1 DV: armadura acolchoada, arco pequeno e espada curta'),
  (9, '12 rangers de 2 DV: armadura de couro, arco pequeno e cimitarra'),
  (12, '2 rangers de 5º nível: armadura de couro e cimitarra mágica'),
];

const _bardo = <(int, String?)>[
  (3, '1 bardo elfo de 7º nível: armadura de couro e espada curta mágica'),
  (
    5,
    '6 bardos montados de 1 DV: cavalo de guerra, armadura de couro e espada curta',
  ),
  (7, '18 bardos de 1 DV: armadura acolchoada e espada curta'),
  (9, '12 bardos de 2 DV: armadura de couro e espada curta'),
  (12, '2 ladrões de 5º nível: armadura de couro e espada curta mágica'),
];

const _assassino = <(int, String?)>[
  (3, '1 assassino elfo de 7º nível: armadura de couro e espada curta mágica'),
  (
    5,
    '6 assassinos montados de 1 DV: cavalo de guerra, armadura de couro e espada curta',
  ),
  (7, '18 assassinos de 1 DV: armadura acolchoada e adagas'),
  (9, '12 assassinos de 2 DV: armadura de couro e espada curta'),
  (
    11,
    '8 assassinos besteiros de 1 DV: armadura de couro, besta e espada curta',
  ),
  (12, '2 ladrões de 5º nível: armadura de couro e espada curta mágica'),
];

const _halfling = <(int, String?)>[
  (
    3,
    '1 halfling aventureiro de 8º nível: armadura de couro e espada curta mágica',
  ),
  (5, '2 halflings bardos de 5º nível: armadura de couro e adagas'),
  (7, '18 halflings aventureiros de 1 DV: armadura acolchoada, funda e adagas'),
  (
    9,
    '12 halflings aventureiros de 2 DV: armadura de couro, funda e espada curta',
  ),
  (
    11,
    '8 halflings aventureiros montados de 1 DV: pôneis, armadura de couro, funda e espada curta',
  ),
  (
    12,
    '2 ladrões halflings de 5º nível: armadura de couro e espada curta mágica',
  ),
];

const _magoLider = <(int, String?)>[
  (3, 'Humano mago de 4º nível: adaga e cajado'),
  (5, 'Humano mago de 3º nível: adaga'),
  (7, 'Humano mago de 2º nível: cajado'),
  (9, 'Humano mago de 2º nível: adaga'),
  (12, null),
];

const _magoTropa = <(int, String?)>[
  (3, '3 magos de 1º nível'),
  (5, '4 aprendizes de mago de 1 DV'),
  (7, '3 aprendizes de mago de 1 DV'),
  (9, '6 aprendizes de mago de 1 DV'),
  (12, null),
];

const _magoLiderEsp = <(int, String?)>[
  (3, 'Ilusionista de 6º nível: adaga e cajado'),
  (5, 'Elfo mago de 5º nível: arco curto e cajado'),
  (7, 'Humano mago de 5º nível: adaga e cajado'),
  (9, 'Humano mago de 4º nível: espada curta e cajado'),
  (12, 'Necromante mago de 6º nível: adaga e cajado'),
];

const _magoTropaEsp = <(int, String?)>[
  (3, '2 magos humanos de 2º nível: adaga e cajado'),
  (5, '3 aprendizes elfos de 1º nível: adagas'),
  (7, '4 aprendizes humanos de 1º nível: adagas'),
  (9, '3 aprendizes halflings de 1º nível: funda'),
  (12, '2 magos elfos de 2º nível: adaga e cajado'),
];

const _ilusionista = <(int, String?)>[
  (3, '1 ilusionista de 8º nível: espada curta e cajado'),
  (5, '2 ilusionistas de 5º nível: adaga e cajado'),
  (7, '5 ilusionistas de 1 DV: adaga'),
  (9, '4 ilusionistas de 2 DV: cajado'),
  (12, '2 magos de 5º nível: adagas e cajado'),
];

const _necromante = <(int, String?)>[
  (3, '1 necromante de 8º nível: espada curta e cajado'),
  (5, '2 necromantes de 5º nível: adagas e cajado'),
  (7, '5 necromantes de 1 DV: adagas'),
  (9, '4 necromantes de 2 DV: cajado'),
  (
    11,
    '3 necromantes montados de 1 DV: cavalos de montaria, arco curto e cajado',
  ),
  (12, '2 magos de 5º nível: adagas e cajado'),
];

const _bruxo = <(int, String?)>[
  (3, '1 bruxo de 8º nível: armadura de placas e espada longa'),
  (5, '2 bruxos de 5º nível: armadura de couro batido e espada curta'),
  (7, '5 bruxos de 1 DV: armadura acolchoada, adagas e cajado'),
  (9, '4 bruxos de 2 DV: armadura de couro batido, adagas e cajado'),
  (
    11,
    '3 bruxos montados de 1 DV: cavalo de montaria, armadura acolchoada, arco curto e cajado',
  ),
  (12, '2 magos de 5º nível: adagas e cajado'),
];

const _elfo = <(int, String?)>[
  (3, '1 elfo aventureiro de 8º nível: armadura de placas e cimitarra mágica'),
  (5, '2 elfos aventureiros de 5º nível: armadura de placas e arco longo'),
  (7, '5 elfos aventureiros de 1 DV: armadura de couro e cimitarra'),
  (9, '4 elfos aventureiros de 2 DV: armadura de couro batido e arco longo'),
  (
    11,
    '3 elfos aventureiros montados de 1 DV: cavalo de guerra, cota de malha e cimitarra',
  ),
  (12, '2 magos elfos de 5º nível: adaga e cajado'),
];
