// Viagem de Hex em Hex (Guia de Campanha Ermos, cap. 2 e 4).

import '../../enums/exploration_enums.dart';
import '../../enums/table_enums.dart';
import '../../utils/dice_roller.dart';
import 'animais_em_viagem.dart';
import 'clima_ermos.dart';

export 'clima_ermos.dart' show ClimaHex;

/// Trilhas e estradas baixam o custo do Hex, nunca abaixo de 1 (p.20).
enum CaminhoHex {
  nenhum('Sem trilha', 0),
  trilha('Trilha', 1),
  estrada('Estrada', 2);

  const CaminhoHex(this.descricao, this.reducao);
  final String descricao;
  final int reducao;
}

/// Períodos do dia da Tabela 2.4 (p.25).
enum PeriodoDaViagem {
  manha('Manhã'),
  tarde('Tarde'),
  noite('Noite'),
  madrugada('Madrugada');

  const PeriodoDaViagem(this.descricao);
  final String descricao;

  bool get noturno => this == noite || this == madrugada;
}

/// Teste de navegação livre (Tabela 2.3, p.24): 2d6 menos os redutores.
/// 2 ou mais segue na direção desejada; 1 ou menos o grupo se perde e o
/// total diz para que lado desviou (diagrama de navegação, p.24).
class Navegacao {
  final int dados;
  final int redutor;

  const Navegacao(this.dados, this.redutor);

  int get total => dados - redutor;
  bool get perdido => total <= 1;

  /// Para onde o grupo foi, pelo diagrama de navegação.
  String get direcao => switch (total) {
    >= 2 => 'na direção desejada',
    1 => 'um lado à direita da direção desejada',
    0 => 'um lado à esquerda da direção desejada',
    -1 => 'dois lados à esquerda da direção desejada',
    -2 => 'dois lados à direita da direção desejada',
    _ => 'na direção oposta à desejada',
  };

  /// "2d6: 7 - 6 = 1".
  String get rolagem =>
      '2d6: $dados${redutor == 0 ? '' : ' - $redutor = $total'}';

  String get texto =>
      '$rolagem, ${perdido ? 'perdido, segue $direcao' : 'segue $direcao'}.';
}

/// Um passo da viagem: o Hex sorteado na Tabela 4.2, a navegação e o custo.
class PassoDaJornada {
  final int dadoDoHex;
  final HexTerrain terreno;
  final DangerLevel perigo;
  final DangerLevel perigoAnterior;

  /// Nulo na navegação controlada (guia, mapa ou marco): não há teste.
  final Navegacao? navegacao;

  /// Custo em pontos de jornada; nulo no oceano, que a Tabela 2.2 não cobre.
  final double? custo;

  const PassoDaJornada({
    required this.dadoDoHex,
    required this.terreno,
    required this.perigo,
    required this.perigoAnterior,
    required this.navegacao,
    required this.custo,
  });

  /// O mesmo Hex com outro teste de navegação: quem parou antes de entrar
  /// testa a navegação quando entra de fato.
  PassoDaJornada comNavegacao(Navegacao? n) => PassoDaJornada(
    dadoDoHex: dadoDoHex,
    terreno: terreno,
    perigo: perigo,
    perigoAnterior: perigoAnterior,
    navegacao: n,
    custo: custo,
  );

  /// Sem a navegação, que é rolada de novo na entrada.
  Map<String, dynamic> toJson() => {
    'dadoDoHex': dadoDoHex,
    'terreno': terreno.name,
    'perigo': perigo.name,
    'perigoAnterior': perigoAnterior.name,
    'custo': custo,
  };

  factory PassoDaJornada.fromJson(Map<String, dynamic> j) => PassoDaJornada(
    dadoDoHex: j['dadoDoHex'] as int,
    terreno: HexTerrain.values.byName(j['terreno'] as String),
    perigo: DangerLevel.values.byName(j['perigo'] as String),
    perigoAnterior: DangerLevel.values.byName(j['perigoAnterior'] as String),
    navegacao: null,
    custo: (j['custo'] as num?)?.toDouble(),
  );

  String get textoDoHex {
    final mudou = perigo == perigoAnterior
        ? 'periculosidade segue ${perigo.description}'
        : perigo.index > perigoAnterior.index
        ? 'periculosidade sobe para ${perigo.description}'
        : 'periculosidade cai para ${perigo.description}';
    return 'Tabela 4.2, 1d6: $dadoDoHex. ${terreno.description}, $mudou.';
  }
}

/// Se o grupo entra no próximo Hex agora.
enum EntradaNoHex {
  entra,

  /// Oceano vindo da terra: a pé não se entra (a Tabela 2.2 não o cobre).
  costa,

  /// Custa mais que os pontos de um dia inteiro: nem amanhã.
  alemDoDia,

  /// Faltam pontos hoje: o grupo para e entra no próximo dia (p.20).
  amanha,
}

class JornadaErmos {
  final DiceRoller _dados;

  JornadaErmos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Tabela 4.2 (p.47): terreno do novo Hex com 4, 5 e 6 no 1d6, pelo
  /// clima e pelo Hex de partida. Com 1-3 o terreno se repete. A
  /// periculosidade fica igual com 1-4, cai com 5 e sobe com 6.
  static const Map<ClimaHex, Map<HexTerrain, List<HexTerrain>>> tabela42 = {
    ClimaHex.polar: {
      HexTerrain.ocean: [_gel, _pla, _col],
      HexTerrain.glacier: [_pla, _oce, _mon],
      HexTerrain.swamp: [_gel, _flo, _pla],
      HexTerrain.forest: [_gel, _col, _mon],
      HexTerrain.plain: [_gel, _flo, _col],
      HexTerrain.desert: [_gel, _col, _mon],
      HexTerrain.hill: [_gel, _pla, _flo],
      HexTerrain.mountain: [_gel, _flo, _pla],
    },
    ClimaHex.temperado: {
      HexTerrain.ocean: [_pan, _pla, _des],
      HexTerrain.glacier: [_pla, _oce, _mon],
      HexTerrain.swamp: [_col, _flo, _pla],
      HexTerrain.forest: [_pla, _col, _mon],
      HexTerrain.plain: [_flo, _pan, _col],
      HexTerrain.desert: [_pla, _col, _mon],
      HexTerrain.hill: [_mon, _pla, _flo],
      HexTerrain.mountain: [_col, _flo, _gel],
    },
    ClimaHex.tropical: {
      HexTerrain.ocean: [_pan, _flo, _des],
      HexTerrain.glacier: [_pla, _oce, _flo],
      HexTerrain.swamp: [_col, _flo, _pla],
      HexTerrain.forest: [_pla, _col, _mon],
      HexTerrain.plain: [_flo, _pan, _col],
      HexTerrain.desert: [_pla, _col, _flo],
      HexTerrain.hill: [_mon, _pla, _flo],
      HexTerrain.mountain: [_col, _flo, _pla],
    },
  };

  static const _oce = HexTerrain.ocean;
  static const _gel = HexTerrain.glacier;
  static const _pan = HexTerrain.swamp;
  static const _flo = HexTerrain.forest;
  static const _pla = HexTerrain.plain;
  static const _des = HexTerrain.desert;
  static const _col = HexTerrain.hill;
  static const _mon = HexTerrain.mountain;

  /// Com 1-3 o terreno se repete, menos a Geleira no clima tropical, que
  /// vira Pântano (p.47).
  static HexTerrain _repetido(ClimaHex clima, HexTerrain atual) =>
      clima == ClimaHex.tropical && atual == HexTerrain.glacier
      ? HexTerrain.swamp
      : atual;

  /// Novo Hex e periculosidade pelo 1d6 da Tabela 4.2.
  static (HexTerrain, DangerLevel) proximo(
    HexTerrain atual,
    ClimaHex clima,
    DangerLevel perigo,
    int d6,
  ) {
    if (d6 <= 3) return (_repetido(clima, atual), perigo);
    final terreno = tabela42[clima]![atual]![d6 - 4];
    final niveis = DangerLevel.values;
    final novo = switch (d6) {
      5 => niveis[(perigo.index - 1).clamp(0, niveis.length - 1)],
      6 => niveis[(perigo.index + 1).clamp(0, niveis.length - 1)],
      _ => perigo,
    };
    return (terreno, novo);
  }

  /// Subtabelas opcionais 4.2A (p.48): vegetação e solo, 1d6 cada.
  static const Map<HexTerrain, (List<String>, List<String>)> tabela42A = {
    HexTerrain.ocean: (
      [
        'nenhuma',
        'gramíneas e cactos',
        'árvores esparsas',
        'árvores esparsas',
        'mata fechada',
        'mangue',
      ],
      [
        'praia arenosa',
        'praia de cascalho',
        'baía',
        'laguna',
        'falésias',
        'cabo ou pontal',
      ],
    ),
    HexTerrain.glacier: (
      [
        'nenhuma',
        'nenhuma',
        'gramíneas e musgo',
        'gramíneas e arbustos',
        'arbustos e musgos',
        'pinheiros esparsos',
      ],
      [
        'deserto gelado',
        'deserto gelado',
        'glaciar',
        'glaciar',
        'moraina',
        'fiorde',
      ],
    ),
    HexTerrain.swamp: (
      [
        'poucas árvores',
        'vegetação rasteira',
        'mato alto aquático',
        'bosque alagado',
        'floresta alagada',
        'turfeira',
      ],
      [
        'lamaçal',
        'lagoas esparsas',
        'alagado e raso',
        'alagado e raso',
        'alagado e profundo',
        'alagado e profundo',
      ],
    ),
    HexTerrain.forest: (
      [
        'bosque',
        'floresta heterogênea',
        'floresta heterogênea',
        'pinheiros',
        'pinheiros',
        'selva fechada',
      ],
      [
        'plano e regular',
        'plano e regular',
        'levemente irregular',
        'ondulações constantes',
        'rochoso e irregular',
        'acidentado com ravinas',
      ],
    ),
    HexTerrain.plain: (
      [
        'gramíneas',
        'mato alto e fechado',
        'arbustos esparsos',
        'árvores pequenas isoladas',
        'pequenos bosques',
        'árvores grandes esparsas',
      ],
      [
        'plano e regular',
        'levemente irregular',
        'ondulações constantes',
        'acidentado com ravinas',
        'cânions',
        'leito rachado de lago seco',
      ],
    ),
    HexTerrain.desert: (
      [
        'nenhuma',
        'nenhuma',
        'gramíneas',
        'arbustos esparsos',
        'árvores isoladas e retorcidas',
        'cactos',
      ],
      [
        'plano e arenoso',
        'dunas de areia fofa',
        'acidentado com pedras',
        'deserto de sal plano',
        'acidentado com ravinas',
        'cânions profundos',
      ],
    ),
    HexTerrain.hill: (
      [
        'gramíneas',
        'mato alto e fechado',
        'arbustos esparsos',
        'árvores isoladas',
        'pequenos bosques',
        'árvores grandes esparsas',
      ],
      [
        'irregular com vales rasos',
        'irregular com vales profundos',
        'mar de morros',
        'acidentado com ravinas',
        'platôs do tipo mesa',
        'irregular com vales rasos',
      ],
    ),
    HexTerrain.mountain: (
      [
        'nenhuma',
        'nenhuma',
        'gramíneas',
        'mato alto e fechado',
        'arbustos esparsos',
        'árvores isoladas',
      ],
      [
        'rochoso e liso',
        'cascalho solto',
        'rochas pontudas',
        'rochas lisas com reentrâncias',
        'rochas escorregadias',
        'desfiladeiro',
      ],
    ),
  };

  /// "Tabela 4.2A, 1d6: 4 e 6. Vegetação: pinheiros; solo: acidentado com
  /// ravinas."
  String paisagem(HexTerrain t) {
    final v = _dados.rollDice(1, 6);
    final s = _dados.rollDice(1, 6);
    final (vegetacao, solo) = tabela42A[t]!;
    return 'Tabela 4.2A, 1d6: $v e $s. Vegetação: ${vegetacao[v - 1]}; '
        'solo: ${solo[s - 1]}.';
  }

  /// Custo de entrada (Tabela 2.2, p.20). Nulo no oceano.
  static int? custoBase(HexTerrain t) => switch (t) {
    HexTerrain.plain => 1,
    HexTerrain.hill || HexTerrain.forest || HexTerrain.desert => 2,
    HexTerrain.glacier || HexTerrain.swamp => 3,
    HexTerrain.mountain => 4,
    HexTerrain.ocean => null,
  };

  /// Custo com trilha ou estrada (nunca abaixo de 1) e, em marcha, pela
  /// metade (p.20-21).
  static double? custo(
    HexTerrain t, {
    CaminhoHex caminho = CaminhoHex.nenhum,
    bool marcha = false,
  }) {
    final base = custoBase(t);
    if (base == null) return null;
    final comCaminho = (base - caminho.reducao).clamp(1, base);
    return marcha ? comCaminho / 2 : comCaminho.toDouble();
  }

  /// Redutor do terreno no teste de navegação (Tabela 2.3, p.24). O oceano
  /// não está na tabela.
  static int redutorDoTerreno(HexTerrain t) => switch (t) {
    HexTerrain.plain => 1,
    HexTerrain.hill || HexTerrain.forest || HexTerrain.desert => 2,
    HexTerrain.glacier || HexTerrain.swamp => 3,
    HexTerrain.mountain => 4,
    HexTerrain.ocean => 0,
  };

  /// Redutor total: terreno do Hex adentrado, mais 4 com nevoeiro,
  /// tempestade ou nevasca, 2 sem luz natural e 4 viajando à noite.
  static int redutor(
    HexTerrain t, {
    bool nevoeiro = false,
    bool semLuz = false,
    bool noite = false,
  }) =>
      redutorDoTerreno(t) +
      (nevoeiro ? 4 : 0) +
      (semLuz ? 2 : 0) +
      (noite ? 4 : 0);

  static const _manhaETarde = {PeriodoDaViagem.manha, PeriodoDaViagem.tarde};

  /// Períodos com luz natural por clima e estação (Tabela 2.4, p.25).
  static const Map<ClimaHex, Map<Estacao, Set<PeriodoDaViagem>>> tabela24 = {
    ClimaHex.polar: {
      Estacao.primavera: {PeriodoDaViagem.tarde, PeriodoDaViagem.noite},
      Estacao.verao: {...PeriodoDaViagem.values},
      Estacao.outono: {PeriodoDaViagem.tarde},
      Estacao.inverno: {},
    },
    ClimaHex.temperado: {
      Estacao.primavera: _manhaETarde,
      Estacao.verao: {
        PeriodoDaViagem.manha,
        PeriodoDaViagem.tarde,
        PeriodoDaViagem.noite,
      },
      Estacao.outono: _manhaETarde,
      Estacao.inverno: {PeriodoDaViagem.tarde},
    },
    ClimaHex.tropical: {
      Estacao.primavera: _manhaETarde,
      Estacao.verao: _manhaETarde,
      Estacao.outono: _manhaETarde,
      Estacao.inverno: _manhaETarde,
    },
  };

  static bool luzNatural(ClimaHex c, Estacao e, PeriodoDaViagem p) =>
      tabela24[c]![e]!.contains(p);

  /// Terreno de encontro do Hex, para o teste da Tabela 3.1.
  static TerrainType terrenoDeEncontro(HexTerrain t) => switch (t) {
    HexTerrain.ocean => TerrainType.oceans,
    HexTerrain.glacier => TerrainType.glaciers,
    HexTerrain.swamp => TerrainType.swamps,
    HexTerrain.forest => TerrainType.forests,
    HexTerrain.plain => TerrainType.plains,
    HexTerrain.desert => TerrainType.deserts,
    HexTerrain.hill => TerrainType.hills,
    HexTerrain.mountain => TerrainType.mountains,
  };

  /// Se o grupo, em [atual], entra agora num Hex de [destino] que custa
  /// [custo] (nulo no oceano). Já no oceano, de barco, segue sem pontos.
  static EntradaNoHex entrada({
    required HexTerrain atual,
    required HexTerrain destino,
    required double? custo,
    required DiaDeViagem dia,
  }) {
    if (custo == null) {
      return atual == HexTerrain.ocean
          ? EntradaNoHex.entra
          : EntradaNoHex.costa;
    }
    if (custo > dia.pontosDoDia) return EntradaNoHex.alemDoDia;
    if (custo > dia.restante) return EntradaNoHex.amanha;
    return EntradaNoHex.entra;
  }

  /// Teste de navegação para [terreno] com as condições do [dia]; nulo na
  /// navegação controlada (guia, mapa ou marco).
  Navegacao? navegar(HexTerrain terreno, DiaDeViagem dia) => dia.navegacaoLivre
      ? Navegacao(
          _dados.rollDice(2, 6),
          redutor(
            terreno,
            nevoeiro: dia.navegacaoFechada,
            semLuz: dia.semLuz,
            noite: dia.noite,
          ),
        )
      : null;

  /// Rola o próximo Hex. O teste de navegação usa o terreno do Hex
  /// adentrado, como no exemplo da p.23; com [navegacaoLivre] falso (guia,
  /// mapa ou marco) não há teste.
  PassoDaJornada seguir({
    required HexTerrain atual,
    required ClimaHex clima,
    required DangerLevel perigo,
    CaminhoHex caminho = CaminhoHex.nenhum,
    bool marcha = false,
    bool navegacaoLivre = true,
    bool nevoeiro = false,
    bool semLuz = false,
    bool noite = false,
  }) {
    final d6 = _dados.rollDice(1, 6);
    final (terreno, novoPerigo) = proximo(atual, clima, perigo, d6);
    final navegacao = navegacaoLivre
        ? Navegacao(
            _dados.rollDice(2, 6),
            redutor(terreno, nevoeiro: nevoeiro, semLuz: semLuz, noite: noite),
          )
        : null;
    return PassoDaJornada(
      dadoDoHex: d6,
      terreno: terreno,
      perigo: novoPerigo,
      perigoAnterior: perigo,
      navegacao: navegacao,
      custo: custo(terreno, caminho: caminho, marcha: marcha),
    );
  }
}

/// "2", "0,5", "1,5".
String pontosLegiveis(double p) => p == p.roundToDouble()
    ? p.toInt().toString()
    : p.toString().replaceAll('.', ',');

/// Um dia de viagem: escolhas do grupo e pontos de jornada (p.19-23).
class DiaDeViagem {
  DiaDeViagem();

  ClimaHex clima = ClimaHex.temperado;
  DangerLevel perigo = DangerLevel.normal;
  CaminhoHex caminho = CaminhoHex.nenhum;
  bool marcha = false;

  /// Sem guia, mapa ou marco: o Mestre testa a navegação a cada Hex.
  bool navegacaoLivre = true;
  bool nevoeiro = false;
  bool semLuz = false;
  bool noite = false;

  /// Período de agora; com o clima e a estação, diz se há luz (p.25).
  PeriodoDaViagem periodo = PeriodoDaViagem.manha;

  /// Pontos do dia: o menor movimento do grupo (p.19).
  int pontosDoDia = 9;
  double gastos = 0;

  /// Parte dos [gastos] feita em marcha (p.21).
  double gastosEmMarcha = 0;

  /// Quanto já estava gasto quando o grupo fez o último descanso do dia;
  /// nulo se ainda não descansou.
  double? gastosNoDescanso;

  /// [gastosEmMarcha] no último descanso: a marcha até ali já descansou.
  double marchaNoDescanso = 0;

  /// Para onde o grupo segue desde a última falha de navegação; nulo na
  /// direção desejada. Vale de um dia para o outro (p.24).
  String? desvio;

  Estacao estacao = Estacao.primavera;

  /// O tempo de hoje; nulo até a primeira rolagem.
  TempoDoDia? tempo;

  /// Coluna das Tabelas 1.1 a 1.3 para o tempo de hoje: Aberto no primeiro
  /// dia, depois a que o tempo de ontem manda (p.15-16).
  ColunaDoTempo colunaDoTempo = ColunaDoTempo.aberto;

  /// Variação opcional da temperatura média (p.13-15).
  bool variacaoDeTemperatura = false;

  /// Ranger do 6º nível ou druida do 3º: acampamento sempre seguro (p.26).
  bool rangerOuDruida = false;

  /// Quantos forrageiam, caçam ou pescam juntos.
  int pessoas = 1;

  /// Rastrear do ranger que participa; 0 sem ranger.
  int rastrear = 0;

  /// Pescas já feitas na região: cada uma tira 1 da próxima (p.35).
  int pescasNoHex = 0;

  /// Períodos seguidos em hipotermia ou hipertermia (p.17).
  int periodosExpostos = 1;

  /// Dias seguidos sem comida ou água (p.37).
  int diasDePrivacao = 1;

  /// Animais do grupo e quantos de cada (Tabela 2.6, p.29).
  Map<AnimalDeViagem, int> animais = {};

  /// Marchou ontem: marchar hoje força os animais (p.30).
  bool marchouOntem = false;

  /// O que aconteceu hoje: a noite, o tempo, as provisões.
  List<String> registro = [];

  bool get luzNatural => JornadaErmos.luzNatural(clima, estacao, periodo);

  /// O Mestre mexeu nas chaves de luz por algo fora da Tabela 2.4 (fumaça,
  /// escuridão mágica): clima e estação não as mudam mais.
  bool luzManual = false;

  /// "Sem luz natural" ligada pelo Mestre, não pela tabela: só essa
  /// escuridão passa para o dia novo.
  bool escuridaoAMao = false;

  void mudarSemLuz(bool v) {
    semLuz = v;
    escuridaoAMao = v;
    luzManual = true;
  }

  void mudarNoite(bool v) {
    noite = v;
    luzManual = true;
  }

  /// Escolher o período devolve as chaves à tabela.
  void escolherPeriodo(PeriodoDaViagem p) {
    periodo = p;
    luzManual = false;
    escuridaoAMao = false;
    aplicarLuzNatural();
  }

  /// Liga as chaves da navegação pela Tabela 2.4: de dia sem luz é "sem luz
  /// natural" (-2), de noite sem luz é "viajando à noite" (-4), sem somar
  /// os dois (o exemplo da p.24 dá -6 na floresta à noite). Com luz, como
  /// no verão polar, a noite não pesa. Chave mexida à mão vale até o
  /// Mestre escolher um período.
  void aplicarLuzNatural() {
    if (luzManual) return;
    final escuro = !luzNatural;
    semLuz = escuro && !periodo.noturno;
    noite = escuro && periodo.noturno;
  }

  /// Tempestade, nevasca ou furacão tiram 4 da navegação, como o nevoeiro.
  bool get tempestuoso => tempo?.tempo.fechaANavegacao ?? false;

  bool get navegacaoFechada => nevoeiro || tempestuoso;

  double get restante => pontosDoDia - gastos;
  double get metade => pontosDoDia / 2;

  /// Entra num Hex: [custo] já vem com a marcha aplicada.
  void gastar(double custo, {required bool emMarcha}) {
    gastos += custo;
    if (emMarcha) gastosEmMarcha += custo;
  }

  /// O descanso que conta é o feito a partir da metade dos pontos (p.22).
  bool get descansouNaSegundaMetade =>
      gastosNoDescanso != null && gastosNoDescanso! >= metade;

  /// Gastou mais da metade sem o descanso da segunda metade (p.22).
  bool get exaustoSemDescanso => gastos > metade && !descansouNaSegundaMetade;

  bool get marchouDesdeODescanso => gastosEmMarcha > marchaNoDescanso;

  /// Ao menos metade dos pontos em marcha cansa, até um descanso dobrado
  /// feito depois da marcha (p.21-22).
  bool get exaustoDaMarcha => gastosEmMarcha >= metade && marchouDesdeODescanso;

  bool get exausto => exaustoSemDescanso || exaustoDaMarcha;

  /// Por que o grupo está exausto, ou nulo.
  String? get motivoDaExaustao => exaustoDaMarcha
      ? 'Metade dos pontos do dia em marcha: grupo exausto até um descanso '
            'dobrado.'
      : exaustoSemDescanso
      ? 'Passou da metade dos pontos sem descanso: grupo exausto até '
            'descansar.'
      : null;

  /// Descanso de 1 ponto, ou 2 se o grupo marchou desde o último (p.22).
  double get custoDoDescanso => marchouDesdeODescanso ? 2 : 1;

  bool descansar() {
    final custo = custoDoDescanso;
    if (custo > restante) return false;
    gastosNoDescanso = gastos;
    marchaNoDescanso = gastosEmMarcha;
    gastos += custo;
    return true;
  }

  /// Texto do teste de navegação ao entrar num Hex. Quem falha segue o
  /// desvio do diagrama, e o desvio vale nos Hex seguintes até outra falha
  /// (p.24) ou um Reorientar certeiro.
  String navegar(Navegacao n) {
    if (n.perdido) {
      desvio = n.direcao;
      return n.texto;
    }
    if (desvio case final d?) {
      return '${n.rolagem}, sem nova falha: o grupo mantém o desvio e '
          'segue $d.';
    }
    return n.texto;
  }

  /// Reorientar (p.24): 1 ponto parado no mesmo Hex, com outro teste de
  /// navegação em segredo. Conta como descanso (não o dobrado da marcha).
  /// Nulo quando não há ponto.
  String? reorientar(Navegacao n) {
    if (restante < 1) return null;
    gastosNoDescanso = gastos;
    gastos += 1;
    final String resultado;
    if (n.perdido) {
      resultado = desvio == null
          ? 'falha: o Mestre diz que estão na direção certa, e estão.'
          : 'falha: o Mestre diz que estão na direção certa, mas o desvio '
                'continua ($desvio).';
    } else if (desvio != null) {
      resultado =
          'sucesso: estavam fora de curso. O Mestre confirma e aponta a '
          'direção certa, sem dizer desde quando.';
      desvio = null;
    } else {
      resultado = 'sucesso: o Mestre diz que estão na direção certa.';
    }
    return 'Reorientar, ${n.rolagem}, $resultado';
  }

  /// Depois de acampar, a contagem recomeça (p.23).
  void novoDia() {
    marchouOntem = gastosEmMarcha > 0;
    gastos = 0;
    gastosEmMarcha = 0;
    gastosNoDescanso = null;
    marchaNoDescanso = 0;
    periodo = PeriodoDaViagem.manha;
    // O dia começa de manhã pela tabela. Só a falta de luz posta à mão
    // (fumaça, escuridão mágica) segue para o dia novo; a noite à mão não.
    final continua = escuridaoAMao && semLuz;
    luzManual = false;
    escuridaoAMao = false;
    aplicarLuzNatural();
    if (continua) {
      escuridaoAMao = true;
      semLuz = true;
      luzManual = true;
    }
  }

  Map<String, dynamic> toJson() => {
    'clima': clima.name,
    'perigo': perigo.name,
    'caminho': caminho.name,
    'marcha': marcha,
    'navegacaoLivre': navegacaoLivre,
    'nevoeiro': nevoeiro,
    'semLuz': semLuz,
    'noite': noite,
    'periodo': periodo.name,
    'luzManual': luzManual,
    'escuridaoAMao': escuridaoAMao,
    'pontosDoDia': pontosDoDia,
    'gastos': gastos,
    'gastosEmMarcha': gastosEmMarcha,
    'gastosNoDescanso': gastosNoDescanso,
    'marchaNoDescanso': marchaNoDescanso,
    'desvio': desvio,
    'estacao': estacao.name,
    'tempo': tempo?.toJson(),
    'colunaDoTempo': colunaDoTempo.name,
    'variacaoDeTemperatura': variacaoDeTemperatura,
    'rangerOuDruida': rangerOuDruida,
    'pessoas': pessoas,
    'rastrear': rastrear,
    'pescasNoHex': pescasNoHex,
    'periodosExpostos': periodosExpostos,
    'diasDePrivacao': diasDePrivacao,
    'registro': registro,
    'animais': {for (final e in animais.entries) e.key.name: e.value},
    'marchouOntem': marchouOntem,
  };

  factory DiaDeViagem.fromJson(Map<String, dynamic> j) => DiaDeViagem()
    ..clima = ClimaHex.values.byName(j['clima'] as String)
    ..perigo = DangerLevel.values.byName(j['perigo'] as String)
    ..caminho = CaminhoHex.values.byName(j['caminho'] as String)
    ..marcha = j['marcha'] as bool
    ..navegacaoLivre = j['navegacaoLivre'] as bool
    ..nevoeiro = j['nevoeiro'] as bool
    ..semLuz = j['semLuz'] as bool
    ..noite = j['noite'] as bool
    ..periodo = PeriodoDaViagem.values.byName(
      j['periodo'] as String? ?? 'manha',
    )
    // Sessão de antes do período: as chaves salvas foram postas à mão.
    // Com período salvo, vieram da tabela.
    ..luzManual =
        j['luzManual'] as bool? ??
        (j['periodo'] == null &&
            ((j['semLuz'] as bool) || (j['noite'] as bool)))
    // No site de antes, "Sem luz natural" só ligava à mão; com a marca
    // manual salva, vale a marca.
    ..escuridaoAMao =
        j['escuridaoAMao'] as bool? ??
        ((j['luzManual'] as bool? ?? j['periodo'] == null) &&
            (j['semLuz'] as bool))
    ..pontosDoDia = j['pontosDoDia'] as int
    ..gastos = (j['gastos'] as num).toDouble()
    ..gastosEmMarcha = (j['gastosEmMarcha'] as num? ?? 0).toDouble()
    ..gastosNoDescanso = (j['gastosNoDescanso'] as num?)?.toDouble()
    ..marchaNoDescanso = (j['marchaNoDescanso'] as num? ?? 0).toDouble()
    ..desvio = j['desvio'] as String?
    // Sessões de antes do clima não têm o que segue.
    ..estacao = Estacao.values.byName(j['estacao'] as String? ?? 'primavera')
    ..tempo = j['tempo'] == null
        ? null
        : TempoDoDia.fromJson(Map<String, dynamic>.from(j['tempo'] as Map))
    ..colunaDoTempo = ColunaDoTempo.values.byName(
      j['colunaDoTempo'] as String? ?? 'aberto',
    )
    ..variacaoDeTemperatura = j['variacaoDeTemperatura'] as bool? ?? false
    ..rangerOuDruida = j['rangerOuDruida'] as bool? ?? false
    ..pessoas = j['pessoas'] as int? ?? 1
    ..rastrear = j['rastrear'] as int? ?? 0
    ..pescasNoHex = j['pescasNoHex'] as int? ?? 0
    ..periodosExpostos = j['periodosExpostos'] as int? ?? 1
    ..diasDePrivacao = j['diasDePrivacao'] as int? ?? 1
    ..registro = [
      for (final t in j['registro'] as List? ?? const []) t as String,
    ]
    ..animais = {
      for (final e in (j['animais'] as Map? ?? const {}).entries)
        AnimalDeViagem.values.byName(e.key as String): e.value as int,
    }
    ..marchouOntem = j['marchouOntem'] as bool? ?? false;
}
