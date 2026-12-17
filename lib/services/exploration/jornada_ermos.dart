// Viagem de Hex em Hex (Guia de Campanha Ermos, cap. 2 e 4).

import '../../enums/exploration_enums.dart';
import '../../enums/table_enums.dart';
import '../../utils/dice_roller.dart';

/// Clima da região, que escolhe o bloco da Tabela 4.2 (p.47).
enum ClimaHex {
  polar('Polar'),
  temperado('Temperado'),
  tropical('Tropical');

  const ClimaHex(this.descricao);
  final String descricao;
}

/// Trilhas e estradas baixam o custo do Hex, nunca abaixo de 1 (p.20).
enum CaminhoHex {
  nenhum('Sem trilha', 0),
  trilha('Trilha', 1),
  estrada('Estrada', 2);

  const CaminhoHex(this.descricao, this.reducao);
  final String descricao;
  final int reducao;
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

  String get texto =>
      '2d6: $dados${redutor == 0 ? '' : ' - $redutor = $total'}, '
      '${perdido ? 'perdido, segue $direcao' : 'segue $direcao'}.';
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

  String get textoDoHex {
    final mudou = perigo == perigoAnterior
        ? 'periculosidade segue ${perigo.description}'
        : perigo.index > perigoAnterior.index
        ? 'periculosidade sobe para ${perigo.description}'
        : 'periculosidade cai para ${perigo.description}';
    return 'Tabela 4.2, 1d6: $dadoDoHex. ${terreno.description}, $mudou.';
  }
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

  /// Pontos do dia: o menor movimento do grupo (p.19).
  int pontosDoDia = 9;
  double gastos = 0;
  bool descansou = false;

  double get restante => pontosDoDia - gastos;

  /// Sem descanso depois de gastar metade dos pontos, o grupo fica exausto
  /// até descansar (p.22).
  bool get exausto => !descansou && gastos > pontosDoDia / 2;

  /// Descanso de 1 ponto, ou 2 depois de marchar (p.22).
  double get custoDoDescanso => marcha ? 2 : 1;

  bool descansar() {
    if (custoDoDescanso > restante) return false;
    gastos += custoDoDescanso;
    descansou = true;
    return true;
  }

  /// Depois de acampar, a contagem recomeça (p.23).
  void novoDia() {
    gastos = 0;
    descansou = false;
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
    'pontosDoDia': pontosDoDia,
    'gastos': gastos,
    'descansou': descansou,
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
    ..pontosDoDia = j['pontosDoDia'] as int
    ..gastos = (j['gastos'] as num).toDouble()
    ..descansou = j['descansou'] as bool;
}
