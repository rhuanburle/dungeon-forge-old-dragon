// Animais de carga e de montaria nos ermos (Guia de Campanha Ermos,
// Tabela 2.6, p.29-31).

import '../../enums/exploration_enums.dart';
import '../../utils/dice_roller.dart';
import '../../utils/money_format.dart';
import 'jornada_ermos.dart';

/// Linhas da Tabela 2.6 (p.29). O moral vem das fichas do LB3 (p.15-18);
/// boi e iaque não têm ficha lá, e a parelha usa o do cão.
enum AnimalDeViagem {
  cavaloDeTracao('Cavalo de Tração', 12, 4500, true, 4, moral: 6),
  cavaloDeMontaria(
    'Cavalo de Montaria',
    12,
    3000,
    false,
    4,
    moral: 7,
    montaria: true,
  ),
  cavaloDeGuerra(
    'Cavalo de Guerra',
    12,
    4000,
    false,
    4,
    moral: 9,
    montaria: true,
  ),
  ponei('Pônei', 9, 1500, true, 3, moral: 7, montaria: true),
  poneiDeGuerra('Pônei de Guerra', 9, 1500, false, 3, moral: 9, montaria: true),
  jumentoOuMula('Jumento ou Mula', 9, 2000, false, 4, moral: 7, montaria: true),
  bufalo('Búfalo', 9, 4000, true, 6, moral: 5),
  camelo('Camelo', 9, 3000, false, 10, moral: 7, montaria: true),
  elefante('Elefante', 9, 5000, true, 15, moral: 8, montaria: true),
  parelhaDeCaes('Parelha de 7 cães', 12, 2000, true, 2, moral: 8),
  boiOuIaque('Boi ou Iaque', 9, 2000, true, 4);

  const AnimalDeViagem(
    this.descricao,
    this.movimento,
    this.moedas,
    this.puxaVeiculo,
    this.racoes, {
    this.moral,
    this.montaria = false,
  });

  final String descricao;
  final int movimento;

  /// Carga em moedas, sem montador.
  final int moedas;
  final bool puxaVeiculo;

  /// Rações por dia para não perder força nem deslocamento (p.30).
  final int racoes;
  final int? moral;

  /// Leva montador: as fichas do LB3 (p.15-18) dão a carga com um.
  final bool montaria;

  /// Treinados para a guerra: perigo só pressentido não os agita (p.31).
  bool get deGuerra => this == cavaloDeGuerra || this == poneiDeGuerra;

  /// Só iaques e cães de trenó andam na geleira sem ser forçados (p.30).
  bool get daGeleira => this == boiOuIaque || this == parelhaDeCaes;

  /// Montado (p.29): um montador toma metade da carga, dois tomam toda.
  int cargaMontado(int montadores) => switch (montadores) {
    0 => moedas,
    1 => moedas ~/ 2,
    _ => 0,
  };
}

/// Por que o moral é testado (p.30-31).
enum MotivoDoMoral { forcado, perigo }

class AnimaisEmViagem {
  final DiceRoller _dados;

  AnimaisEmViagem([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  static int moedas(Map<AnimalDeViagem, int> grupo) =>
      grupo.entries.fold(0, (soma, e) => soma + e.key.moedas * e.value);

  static int racoesPorDia(Map<AnimalDeViagem, int> grupo) =>
      grupo.entries.fold(0, (soma, e) => soma + e.key.racoes * e.value);

  /// O animal mais lento dita o passo, como no grupo (p.19).
  static int? menorMovimento(Map<AnimalDeViagem, int> grupo) => grupo.isEmpty
      ? null
      : grupo.keys.map((a) => a.movimento).reduce((a, b) => a < b ? a : b);

  /// Quem o Hex de agora ou a marcha forçam (p.30): fora da geleira só a
  /// marcha do 2º dia. Carga, ração e outros terrenos impróprios ficam com
  /// o Mestre, que testa animal por animal.
  static List<AnimalDeViagem> forcados(
    Map<AnimalDeViagem, int> grupo, {
    required HexTerrain terreno,
    required bool segundoDiaDeMarcha,
  }) => [
    for (final a in grupo.keys)
      if (segundoDiaDeMarcha || (terreno == HexTerrain.glacier && !a.daGeleira))
        a,
  ];

  /// O que o terreno, o caminho e a marcha de hoje pedem dos animais
  /// (p.30). Só aparece o que vale para quem está no grupo.
  static List<String> avisos(
    Map<AnimalDeViagem, int> grupo, {
    required HexTerrain terreno,
    required ClimaHex clima,
    required CaminhoHex caminho,
    required bool segundoDiaDeMarcha,
  }) {
    if (grupo.isEmpty) return const [];
    final tem = grupo.keys.contains;
    String nomes(Iterable<AnimalDeViagem> a) =>
        a.map((x) => x.descricao).join(', ');
    final foraDaGeleira = forcados(
      grupo,
      terreno: terreno,
      segundoDiaDeMarcha: false,
    );
    return [
      if (terreno == HexTerrain.glacier && foraDaGeleira.isNotEmpty)
        'Geleira: ${nomes(foraDaGeleira)} só avança forçado.',
      if (segundoDiaDeMarcha)
        'Marcha no 2º dia seguido: os animais são forçados.',
      if (caminho != CaminhoHex.estrada && grupo.keys.any((a) => a.puxaVeiculo))
        'Carroça e carruagem só rodam em estrada; trenó e jangada, não.',
      if (tem(AnimalDeViagem.elefante)) ...[
        if (terreno == HexTerrain.desert)
          'Deserto de areia: o elefante afunda. Na pedra, passa.',
        if (terreno == HexTerrain.mountain)
          'Montanha: o elefante não se dá com ribanceiras e passagens '
              'estreitas.',
        if (terreno == HexTerrain.forest && clima != ClimaHex.tropical)
          'Floresta fria: o elefante sofre fora do clima tropical.',
      ],
      if (terreno == HexTerrain.desert && grupo.keys.any(_sofreNaAreia))
        'Na areia, só camelos e cavalos andam bem.',
      if (terreno == HexTerrain.mountain)
        'Montanha: os de carga passam levando só carga, sem montador.',
      if (terreno == HexTerrain.swamp)
        'Pântano: longe da água funda. Elefante, cavalo e búfalo não '
            'aceitam nadar muito.',
    ];
  }

  static bool _sofreNaAreia(AnimalDeViagem a) => switch (a) {
    AnimalDeViagem.camelo ||
    AnimalDeViagem.cavaloDeTracao ||
    AnimalDeViagem.cavaloDeMontaria ||
    AnimalDeViagem.cavaloDeGuerra ||
    AnimalDeViagem.elefante => false, // o elefante tem aviso próprio
    _ => true,
  };

  /// Teste de moral (2d6 até o moral passa; LB1 p.86) de um animal forçado
  /// ou diante de um perigo (p.30-31). O Guia não diz se é animal por animal;
  /// como no LB1, um grupo de iguais testa uma vez, com o moral da ficha.
  String testarMoral(AnimalDeViagem a, MotivoDoMoral motivo) {
    final titulo =
        '${a.descricao}, ${switch (motivo) {
          MotivoDoMoral.forcado => 'forçado',
          MotivoDoMoral.perigo => 'perigo',
        }}';
    final moral = a.moral;
    if (moral == null) {
      return '$titulo: o LB3 não dá o moral; o Mestre decide.';
    }
    final d = _dados.rollDice(2, 6);
    final passou = d <= moral;
    final resultado = switch ((motivo, passou)) {
      (MotivoDoMoral.forcado, true) => 'obedece.',
      (MotivoDoMoral.forcado, false) =>
        'tenta fugir; sem como, empaca e só anda no passo normal.',
      (MotivoDoMoral.perigo, true) => 'se agita, mas fica sob controle.',
      (MotivoDoMoral.perigo, false) =>
        'foge se puder; senão fica agitado (coices, mordidas, carga e '
            'montador no chão) até o perigo passar. Acalmar leva 2 rodadas.',
    };
    final guerra = motivo == MotivoDoMoral.perigo && a.deGuerra
        ? ' Treino de guerra: ameaça que só se pressente não o assusta.'
        : '';
    return '$titulo (moral $moral, 2d6: $d): $resultado$guerra';
  }

  /// Linha da tabela para a tela: "Mov 12, 3.000 moedas (1.500 montado)".
  static String resumo(AnimalDeViagem a) => [
    'Mov ${a.movimento}',
    a.montaria
        ? '${formatMilhar(a.moedas)} moedas '
              '(${formatMilhar(a.cargaMontado(1))} com montador)'
        : '${formatMilhar(a.moedas)} moedas',
    if (a.puxaVeiculo) 'puxa veículo',
    '${a.racoes} ${a.racoes == 1 ? 'ração' : 'rações'}/dia',
    a.moral == null ? 'moral: sem ficha no LB3' : 'moral ${a.moral}',
  ].join(' · ');
}
