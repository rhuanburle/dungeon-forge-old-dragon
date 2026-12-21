// Um dia nos Ermos: acampar, forragear, caçar, pescar, procurar água e os
// testes de privação e de exposição (Guia de Campanha Ermos, p.17 e
// 25-37).

import '../../enums/exploration_enums.dart';
import '../../utils/dice_roller.dart';
import 'clima_ermos.dart';

/// Teste de acampamento (p.26): o dado da Tabela 2.5 sai do tipo.
enum TipoDeAcampamento {
  seguro('seguro', 12),
  normal('normal', 6),
  perigoso('perigoso', 4);

  const TipoDeAcampamento(this.descricao, this.lados);
  final String descricao;
  final int lados;
}

/// Tabela 2.5 (p.27): 1 encontro, 2 ocorrência, o resto nada.
enum OcorrenciaDaNoite { encontro, ocorrencia, nada }

class NoiteNoAcampamento {
  /// O 1d6 do teste de acampamento; nulo com ranger ou druida no grupo.
  final int? dadoDoTeste;
  final TipoDeAcampamento tipo;
  final int dado;

  const NoiteNoAcampamento(this.dadoDoTeste, this.tipo, this.dado);

  OcorrenciaDaNoite get ocorrencia => switch (dado) {
    1 => OcorrenciaDaNoite.encontro,
    2 => OcorrenciaDaNoite.ocorrencia,
    _ => OcorrenciaDaNoite.nada,
  };

  String get texto {
    final teste = switch (dadoDoTeste) {
      null =>
        'Ranger (6º nível ou mais) ou druida (3º ou mais) no grupo: '
            'acampamento seguro.',
      final d =>
        'Teste de acampamento, 1d6: $d, acampamento ${tipo.descricao}.',
    };
    final noite = switch (ocorrencia) {
      OcorrenciaDaNoite.encontro =>
        'encontro, e o sono é interrompido. O encontro sai do Hex e da '
            'periculosidade.',
      OcorrenciaDaNoite.ocorrencia =>
        'ocorrência, algo ruim interrompe o sono: barulhos, insetos, chuva '
            'ou neve repentina, uma fagulha que vira incêndio, um ladrão na '
            'noite.',
      OcorrenciaDaNoite.nada => 'nada acontece, a noite passa tranquila.',
    };
    final exaustao = ocorrencia == OcorrenciaDaNoite.nada
        ? ''
        : ' Cada personagem acordado tem 1-2 em 1d6 de ficar exausto até '
              'dormir 6 horas seguidas.';
    return '$teste Tabela 2.5, 1d${tipo.lados}: $dado: $noite$exaustao';
  }
}

/// O que uma atividade do dia rendeu.
class Atividade {
  /// Pontos de jornada gastos; 0 quando não houve tentativa.
  final double custo;
  final String texto;
  final int racoes;

  /// Água para o grupo no dia.
  final bool achou;

  /// Caçar pede um teste extra de encontro (p.34).
  final bool encontroExtra;

  const Atividade(
    this.texto, {
    this.custo = 0,
    this.racoes = 0,
    this.achou = false,
    this.encontroExtra = false,
  });
}

/// Teste com chance que cresce a cada dia ou período (p.17 e 37).
class TesteCumulativo {
  final int vezes;
  final int dado;
  final String texto;

  const TesteCumulativo(this.vezes, this.dado, this.texto);

  bool get sofreu => dado <= vezes;
}

class SobrevivenciaErmos {
  final DiceRoller _dados;

  SobrevivenciaErmos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Chances do clima temperado, por estação (primavera, verão, outono,
  /// inverno).
  static const Map<HexTerrain, List<int>> _forragear = {
    HexTerrain.plain: [4, 5, 4, 3],
    HexTerrain.hill: [4, 5, 4, 3],
    HexTerrain.forest: [5, 5, 5, 4],
    HexTerrain.desert: [1, 1, 1, 1],
    HexTerrain.glacier: [1, 1, 1, 1],
    HexTerrain.swamp: [3, 3, 3, 2],
    HexTerrain.mountain: [2, 2, 2, 1],
  };

  static const Map<HexTerrain, List<int>> _cacar = {
    HexTerrain.plain: [3, 3, 3, 2],
    HexTerrain.hill: [3, 3, 3, 2],
    HexTerrain.forest: [3, 3, 3, 2],
    HexTerrain.desert: [1, 1, 1, 1],
    HexTerrain.glacier: [1, 1, 1, 1],
    HexTerrain.swamp: [2, 3, 3, 1],
    HexTerrain.mountain: [2, 2, 2, 1],
  };

  /// O deserto rola 2d6 (p.36); o oceano é a costa.
  static const Map<HexTerrain, List<int>> _agua = {
    HexTerrain.plain: [3, 2, 2, 2],
    HexTerrain.hill: [3, 2, 2, 2],
    HexTerrain.forest: [3, 2, 2, 2],
    HexTerrain.desert: [2, 2, 2, 2],
    HexTerrain.ocean: [3, 2, 3, 3],
    HexTerrain.swamp: [4, 5, 4, 4],
    HexTerrain.mountain: [2, 1, 2, 2],
  };

  static int _estacao(Estacao e) => switch (e) {
    Estacao.primavera => 0,
    Estacao.verao => 1,
    Estacao.outono => 2,
    Estacao.inverno => 3,
  };

  /// Tabela 2.7 (p.33): tropical +1, polar -1. Nulo no oceano, que a
  /// tabela não cobre.
  static int? chanceDeForragear(HexTerrain t, Estacao e, ClimaHex c) =>
      switch (_forragear[t]) {
        null => null,
        final l => l[_estacao(e)] + _ajuste(c, polar: -1),
      };

  /// Tabela 2.8 (p.34): tropical +1, polar -1.
  static int? chanceDeCacar(HexTerrain t, Estacao e, ClimaHex c) =>
      switch (_cacar[t]) {
        null => null,
        final l => l[_estacao(e)] + _ajuste(c, polar: -1),
      };

  /// Tabela 2.10 (p.36): tropical e polar +1. Nulo na geleira, onde a água
  /// sobra.
  static int? chanceDeAgua(HexTerrain t, Estacao e, ClimaHex c) =>
      switch (_agua[t]) {
        null => null,
        final l => l[_estacao(e)] + _ajuste(c, polar: 1),
      };

  static int _ajuste(ClimaHex c, {required int polar}) => switch (c) {
    ClimaHex.tropical => 1,
    ClimaHex.polar => polar,
    ClimaHex.temperado => 0,
  };

  /// "1-4 em 1d6", "1 em 1d6", "2-3 em 2d6".
  static String _chance(int c, {int dados = 1}) {
    final menor = dados;
    final maior = dados * 6;
    final teto = c.clamp(0, maior);
    final d = '${dados}d6';
    if (teto < menor) return '0 em $d';
    if (teto == menor) return '$teto em $d';
    return '$menor-$teto em $d';
  }

  /// Teste de acampamento e a noite (p.26-27).
  NoiteNoAcampamento acampar({bool rangerOuDruida = false}) {
    final int? teste = rangerOuDruida ? null : _dados.rollDice(1, 6);
    final tipo = switch (teste) {
      null || <= 2 => TipoDeAcampamento.seguro,
      <= 5 => TipoDeAcampamento.normal,
      _ => TipoDeAcampamento.perigoso,
    };
    return NoiteNoAcampamento(teste, tipo, _dados.rollDice(1, tipo.lados));
  }

  /// Forragear (p.32-33): 1 ponto; cada pessoa rola e cada sucesso é uma
  /// ração. Com [rastrear], a primeira pessoa é o ranger: soma Rastrear à
  /// chance e forrageia uma ração por ponto.
  Atividade forragear({
    required HexTerrain terreno,
    required Estacao estacao,
    required ClimaHex clima,
    int pessoas = 1,
    int rastrear = 0,
  }) {
    final base = chanceDeForragear(terreno, estacao, clima);
    if (base == null) {
      return const Atividade(
        'A Tabela 2.7 não cobre o oceano: no mar, pesque.',
      );
    }
    if (base + rastrear < 1) {
      return Atividade(
        'Forragear aqui é ${_chance(base)} (Tabela 2.7): não há o que '
        'colher.',
      );
    }
    final dados = <int>[];
    var racoes = 0;
    for (var i = 0; i < pessoas; i++) {
      final ranger = i == 0 && rastrear > 0;
      final d = _dados.rollDice(1, 6);
      dados.add(d);
      if (d <= base + (ranger ? rastrear : 0)) racoes += ranger ? rastrear : 1;
    }
    final ranger = rastrear > 0
        ? ' (o ranger, primeiro, ${_chance(base + rastrear)})'
        : '';
    return Atividade(
      'Forragear, 1 ponto: ${_chance(base)}$ranger, 1d6: '
      '${dados.join(', ')}. ${_racoes(racoes)}.',
      custo: 1,
      racoes: racoes,
    );
  }

  /// Linha da Tabela 2.9 (p.34) em (vezes, lados, fixo).
  static (int, int, int) racoesDaCaca(int linha) => switch (linha) {
    <= 1 => (0, 0, 1),
    2 => (0, 0, 2),
    3 => (1, 4, 0),
    4 => (2, 6, 0),
    5 => (4, 6, 0),
    6 => (6, 6, 0),
    _ => (6, 10, 0),
  };

  /// Caçar (p.33-34): 2 pontos e um teste extra de encontro. Dois ou mais
  /// caçadores tiram 2 da chance e somam 1 ao resultado; o ranger soma
  /// Rastrear à chance. O resultado é o dado do teste (com o +1 do grupo)
  /// na Tabela 2.9: a regra diz isso, e o exemplo do livro, que rola outro
  /// d6, nem bate com a própria tabela.
  Atividade cacar({
    required HexTerrain terreno,
    required Estacao estacao,
    required ClimaHex clima,
    int pessoas = 1,
    int rastrear = 0,
  }) {
    final base = chanceDeCacar(terreno, estacao, clima);
    if (base == null) {
      return const Atividade(
        'A Tabela 2.8 não cobre o oceano: no mar, pesque.',
      );
    }
    final grupo = pessoas >= 2;
    final chance = base + rastrear - (grupo ? 2 : 0);
    if (chance < 1) {
      return Atividade(
        'Caçar aqui é ${_chance(chance)} (Tabela 2.8): não há presa ao '
        'alcance.',
      );
    }
    final d = _dados.rollDice(1, 6);
    final quem = grupo ? '$pessoas caçadores' : 'um caçador';
    final inicio = 'Caçar, 2 pontos, $quem: ${_chance(chance)}, 1d6: $d.';
    if (d > chance) {
      return Atividade('$inicio Nenhuma presa.', custo: 2, encontroExtra: true);
    }
    final linha = d + (grupo ? 1 : 0);
    final (vezes, lados, fixo) = racoesDaCaca(linha);
    final racoes = vezes == 0 ? fixo : _dados.rollDice(vezes, lados);
    final rolagem = vezes == 0 ? '' : ' (${vezes}d$lados)';
    return Atividade(
      '$inicio Tabela 2.9, linha $linha: ${_racoes(racoes)}$rolagem.',
      custo: 2,
      racoes: racoes,
      encontroExtra: true,
    );
  }

  /// Pescar (p.35): 1 ponto, só no pântano, no oceano ou com rio ou lago.
  /// Cada pessoa pesca 1d6-1, ou 1d6-2 com mais gente, e cada tentativa
  /// anterior na mesma região tira 1. O ranger soma Rastrear.
  Atividade pescar({
    required HexTerrain terreno,
    required bool comRio,
    int pessoas = 1,
    int rastrear = 0,
    int tentativasAnteriores = 0,
  }) {
    final temAgua =
        comRio || terreno == HexTerrain.swamp || terreno == HexTerrain.ocean;
    if (!temAgua) {
      return const Atividade(
        'Sem água para pescar: só no pântano, no oceano ou num Hex com rio '
        'ou lago.',
      );
    }
    final menos = (pessoas >= 2 ? 2 : 1) + tentativasAnteriores;
    final dados = <int>[];
    var racoes = 0;
    for (var i = 0; i < pessoas; i++) {
      final d = _dados.rollDice(1, 6);
      dados.add(d);
      final pescou = d - menos + (i == 0 ? rastrear : 0);
      if (pescou > 0) racoes += pescou;
    }
    final ranger = rastrear > 0 ? ', o ranger +$rastrear' : '';
    return Atividade(
      'Pescar, 1 ponto: 1d6-$menos por pessoa$ranger, 1d6: '
      '${dados.join(', ')}. ${_racoes(racoes)}.',
      custo: 1,
      racoes: racoes,
    );
  }

  /// Procurar água (p.36): 1 ponto; com rio ou lago, ou na geleira, a água
  /// sobra sem teste. O ranger soma Rastrear à chance.
  Atividade procurarAgua({
    required HexTerrain terreno,
    required Estacao estacao,
    required ClimaHex clima,
    required bool comRio,
    int rastrear = 0,
  }) {
    final base = chanceDeAgua(terreno, estacao, clima);
    if (comRio || base == null) {
      return const Atividade(
        'Com rio, lago ou geleira o grupo tem toda a água que precisa.',
        achou: true,
      );
    }
    final deserto = terreno == HexTerrain.desert;
    final chance = base + rastrear;
    final d = deserto ? _dados.rollDice(2, 6) : _dados.rollDice(1, 6);
    final achou = d <= chance;
    return Atividade(
      'Procurar água, 1 ponto: ${_chance(chance, dados: deserto ? 2 : 1)}, '
      '${deserto ? '2d6' : '1d6'}: $d. '
      '${achou ? 'Água para todo o grupo hoje.' : 'Nenhuma fonte.'}',
      custo: 1,
      achou: achou,
    );
  }

  /// Privação (p.37): um dia inteiro sem comida ou água é 1 em 1d6, e cada
  /// dia a mais soma 1.
  TesteCumulativo privacao(int dias) {
    final d = _dados.rollDice(1, 6);
    final sofreu = d <= dias;
    return TesteCumulativo(
      dias,
      d,
      'Privação, ${_chance(dias)}: $d. '
      '${sofreu ? 'Fica exausto (testes difíceis) e -1 de movimento por dia sem '
                'comer ou beber. Com 5 dias seguidos, uma JPC por dia para '
                'não morrer. Comer ou beber encerra tudo.' : 'Aguenta mais '
                'um dia.'}',
    );
  }

  /// Hipotermia ou hipertermia (p.17): 1 em 1d6 por período exposto, e
  /// cada período a mais soma 1.
  TesteCumulativo exposicao(int periodos) {
    final d = _dados.rollDice(1, 6);
    final sofreu = d <= periodos;
    return TesteCumulativo(
      periodos,
      d,
      'Temperatura, ${_chance(periodos)}: $d. '
      '${sofreu ? 'Fica exausto (testes difíceis) e -3 de movimento; a cada '
                'período, 1-3 em 1d6 de congelar uma extremidade ou de '
                'insolação, 1d4 de dano. No frio, 1d6 diz a extremidade (1 '
                'nariz, 2 orelhas, 3-4 mãos, 5-6 pés), e a que congela duas '
                'vezes gangrena e é amputada; no calor, a insolação não '
                'deixa fazer nenhuma atividade física. Com 4 períodos '
                'seguidos, uma JPC por período para não morrer. Aquecer-se '
                'ou se proteger encerra tudo.' : 'Aguenta mais um período.'}',
    );
  }

  static String _racoes(int n) => switch (n) {
    0 => 'Nenhuma ração',
    1 => '1 ração',
    _ => '$n rações',
  };
}
