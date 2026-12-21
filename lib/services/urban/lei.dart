// services/urban/lei.dart
//
// Lei e crime: a guarda, o julgamento, a pena e os fugitivos (Guia de
// Campanha Urbana pp. 42–47, Tabelas 2.11 e 2.12), e a pena simples do
// Livro II (Tabela 6.14, p. 83).

import 'dart:math';

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Tabela 2.11 Testes de Reação da Guarda (p. 42).
enum ReacaoDaGuarda {
  hostil('Hostil', 'Ataca e leva preso.'),
  ameaca('Ameaça', 'Voz de prisão; quem se render vai preso.'),
  neutro('Neutro', 'Leva todo mundo para a cadeia, na dúvida.'),
  indiferente('Indiferente', 'Prende só quem ela achar culpado.'),
  amigavel('Amigável', 'Defende o grupo e ataca quem ele acusar.');

  const ReacaoDaGuarda(this.rotulo, this.atitude);
  final String rotulo;
  final String atitude;

  static ReacaoDaGuarda doTotal(int total) => switch (total) {
    <= 3 => hostil,
    <= 6 => ameaca,
    <= 9 => neutro,
    <= 11 => indiferente,
    _ => amigavel,
  };
}

String _comSinal(int n) => n == 0 ? '' : (n > 0 ? ' +$n' : ' $n');

/// Teste de reação: 2d6 mais o modificador.
class TesteDeReacao {
  final int dados;
  final int modificador;

  const TesteDeReacao(this.dados, this.modificador);

  int get total => dados + modificador;
  ReacaoDaGuarda get reacao => ReacaoDaGuarda.doTotal(total);

  String get rolagem => modificador == 0
      ? '2d6: $dados'
      : '2d6: $dados${_comSinal(modificador)} = $total';
}

/// A guarda chamada a uma confusão (pp. 42–43).
class ChamadoDaGuarda implements Ficha {
  /// Status do distrito: a chance de atender, em 1d6.
  final int status;
  final int dadoDoSocorro;

  /// 1d4 minutos até chegar, quando atende.
  final int? minutos;

  /// 1d3+1 soldados na patrulha.
  final int? soldados;
  final TesteDeReacao? reacao;

  const ChamadoDaGuarda({
    required this.status,
    required this.dadoDoSocorro,
    this.minutos,
    this.soldados,
    this.reacao,
  });

  bool get atendeu => dadoDoSocorro <= status;

  @override
  String get titulo => switch (reacao) {
    final r? => 'A guarda: ${r.reacao.rotulo.toLowerCase()}',
    null => 'A guarda não veio',
  };

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Socorro, $status em 1d6: $dadoDoSocorro',
      atendeu
          ? 'Uma patrulha de $soldados soldados (1d3+1) chega em $minutos '
                '${minutos == 1 ? 'minuto' : 'minutos'} (1d4).'
          : 'Ninguém atende ao chamado.',
    ),
    if (reacao case final r?)
      MapEntry(
        'Reação, ${r.rolagem}',
        '${r.reacao.rotulo}. ${r.reacao.atitude}',
      ),
    if (atendeu)
      const MapEntry(
        'Quando é óbvio',
        'Monstro atacando, faca no pescoço, ladrão correndo: a guarda vai '
            'direto no culpado, sem teste.',
      ),
  ];
}

/// Tentativa de subornar a patrulha (p. 43).
class Suborno implements Ficha {
  final int dado;

  /// Novo teste com -4 quando o suborno sai pela culatra.
  final TesteDeReacao? reacao;

  const Suborno(this.dado, this.reacao);

  bool get deuCerto => dado > 2;

  @override
  String get titulo => deuCerto ? 'Suborno aceito' : 'Suborno recusado';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Pela culatra, 1–2 em 1d6: $dado',
      deuCerto
          ? 'Conta como reação 12, Amigável. ${ReacaoDaGuarda.amigavel.atitude}'
          : 'A patrulha se enfurece.',
    ),
    if (reacao case final r?)
      MapEntry(
        'Nova reação, ${r.rolagem}',
        '${r.reacao.rotulo}. ${r.reacao.atitude}',
      ),
  ];
}

/// Reforços para a guarda numa briga (p. 43).
class Reforcos implements Ficha {
  final int dado;
  final int? rodadas;
  final int? onda;

  const Reforcos(this.dado, this.rodadas, this.onda);

  bool get vem => dado <= 3;

  @override
  String get titulo => vem ? 'Reforços a caminho' : 'Sem reforços, por ora';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Reforço, 1–3 em 1d6: $dado',
      vem
          ? 'Outra patrulha chega em $rodadas rodadas (2d6), e depois outra '
                'a cada $onda rodadas (1d6+2).'
          : 'O barulho ainda não chamou ninguém.',
    ),
  ];
}

/// Grau do crime (p. 44).
enum GrauDoCrime {
  leve('Leve', 8, 0, 2, null, 'dias'),
  medio('Médio', 6, -1, 3, 100, 'meses'),
  grave('Grave', -4, -2, 4, 500, 'anos'),
  especial('Especial', -6, null, 5, 1000, null);

  const GrauDoCrime(
    this.rotulo,
    this.modificadorDaPena,
    this.modificadorDaApelacao,
    this.reputacao,
    this.recompensa,
    this.prisao,
  );

  final String rotulo;

  /// Modificador no teste da pena (p. 44).
  final int modificadorDaPena;

  /// Modificador na apelação; nulo para crimes especiais, que não apelam
  /// (p. 45).
  final int? modificadorDaApelacao;

  /// Reputação Infame do fugitivo (p. 46).
  final int reputacao;

  /// Recompensa pela captura, em PO (p. 47); nula abaixo de Infame 3.
  final int? recompensa;

  /// Unidade da prisão (p. 45).
  final String? prisao;

  /// Exemplos do livro, resumidos.
  String get exemplos => switch (this) {
    leve =>
      'bebedeira, briga de mãos nuas, furto ou fraude até 10 PO, desacato, '
          'jogo ilegal',
    medio =>
      'falso testemunho, agressão armada, furto até 100 PO, roubo até 10 '
          'PO, sonegação, profanação',
    grave =>
      'homicídio, mutilação, furto acima de 100 PO, roubo acima de 10 PO, '
          'falsificação, culto proibido',
    especial => 'atentado ao governo, motim, deserção em guerra, espionagem',
  };
}

/// Um dia do julgamento (Tabela 2.12, coluna Resultado do Dia).
class DiaDeJulgamento {
  final int dados;
  final int modificador;

  const DiaDeJulgamento(this.dados, this.modificador);

  int get total => dados + modificador;

  String get resultado => switch (total) {
    <= 3 => 'condenado',
    <= 6 => 'dia ruim, -4 amanhã',
    <= 9 => 'neutro',
    <= 11 => 'dia bom, +4 amanhã',
    _ => 'inocentado',
  };

  /// O que o resultado passa ao dia seguinte.
  int get paraAmanha => switch (total) {
    >= 4 && <= 6 => -4,
    >= 10 && <= 11 => 4,
    _ => 0,
  };
}

/// Pena de um condenado (Tabela 2.12, coluna Punição para Condenados).
class Pena {
  final int dados;
  final GrauDoCrime grau;

  /// Dado do detalhe: 1d6 da morte, 2d6 da prisão, multa, 1d4+1 dias do
  /// estigma.
  final int? detalhe;

  const Pena(this.dados, this.grau, this.detalhe);

  int get total => dados + grau.modificadorDaPena;

  String get rolagem =>
      '2d6: $dados${_comSinal(grau.modificadorDaPena)} = $total';

  String get descricao => switch (total) {
    <= 3 => 'Morte, ${_morte(detalhe!)} (1d6: $detalhe).',
    <= 6 => 'Degredo, banido para sempre da cidade, do país ou do reino.',
    <= 9 => 'Prisão por $detalhe ${grau.prisao} (2d6).',
    <= 11 => switch (grau) {
      GrauDoCrime.leve => 'Multa de $detalhe PO (1d6), paga na hora.',
      _ => 'Multa de $detalhe PO (2d6 × 10), paga na hora.',
    },
    _ =>
      'Édito público, com a primeira proibição que couber ao crime, nesta '
          'ordem: conjurar magias, portar armas, frequentar certos lugares, '
          'exercer a profissão. Se nenhuma couber, estigma público por '
          '$detalhe dias (1d4+1).',
  };

  static String _morte(int d) => switch (d) {
    <= 3 => 'na forca',
    4 => 'na guilhotina',
    5 => 'na fogueira',
    _ => 'empalado',
  };
}

/// Julgamento inteiro, dia a dia até o fim, e a pena (pp. 44–45).
class Julgamento implements Ficha {
  final GrauDoCrime grau;

  /// Modificador fixo de cada dia: reputação, alinhamento e forasteiro.
  final int modificador;
  final List<DiaDeJulgamento> dias;
  final Pena? pena;

  const Julgamento({
    required this.grau,
    required this.modificador,
    required this.dias,
    this.pena,
  });

  bool get condenado => pena != null;

  @override
  String get titulo => condenado ? 'Condenado' : 'Inocentado';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Crime', '${grau.rotulo}, como ${grau.exemplos}.'),
    if (grau == GrauDoCrime.especial)
      const MapEntry(
        'Julgamento',
        'Crime especial termina sempre em condenação.',
      )
    else
      MapEntry(
        '${dias.length} ${dias.length == 1 ? 'dia' : 'dias'}, 2d6'
        '${_comSinal(modificador)} por dia',
        [
          for (final (i, d) in dias.indexed)
            'dia ${i + 1}: ${d.dados}${d.modificador == 0 ? '' : '${_comSinal(d.modificador)} = ${d.total}'}, ${d.resultado}',
        ].join('; '),
      ),
    if (pena case final p?) ...[
      MapEntry('Pena, ${p.rolagem}', p.descricao),
      if (grau != GrauDoCrime.especial)
        const MapEntry(
          'Saídas',
          'Apelar ao nobre local. Aventureiros de 3º nível ou mais podem '
              'ter a pena trocada por uma missão forçada.',
        ),
    ],
  ];
}

/// Apelação e clemência (Tabela 2.12, p. 45).
class Apelacao implements Ficha {
  final GrauDoCrime grau;
  final int dados;

  const Apelacao(this.grau, this.dados);

  int get total => dados + (grau.modificadorDaApelacao ?? 0);
  bool get perdoado => total >= 10;

  @override
  String get titulo => perdoado ? 'Crime perdoado' : 'Apelação indeferida';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Apelação, 2d6: $dados${_comSinal(grau.modificadorDaApelacao ?? 0)}'
      '${grau.modificadorDaApelacao == 0 ? '' : ' = $total'}',
      perdoado ? 'A pena é anulada.' : 'Cumpra-se a pena original.',
    ),
  ];
}

/// Classes de crime do Livro II e o dado de cada uma (p. 83).
enum ClasseDoLivroII {
  simples('Simples', 1, 4, 0),
  medio('Médio', 1, 6, 0),
  grave('Grave', 1, 6, 4),
  gravissimo('Gravíssimo', 1, 6, 6);

  const ClasseDoLivroII(this.rotulo, this.vezes, this.lados, this.bonus);
  final String rotulo;
  final int vezes;
  final int lados;
  final int bonus;

  String get dado => '${vezes}d$lados${bonus == 0 ? '' : '+$bonus'}';
}

/// Tabela 6.14 Penas para Crimes (Livro II, p. 83).
class PenaDoLivroII implements Ficha {
  final ClasseDoLivroII classe;
  final int dado;

  /// Os dados da própria pena (multa, dias, semanas, meses ou anos).
  final List<int> detalhes;

  const PenaDoLivroII(this.classe, this.dado, this.detalhes);

  int get linha => min(dado + classe.bonus, 10);

  String get descricao => switch (linha) {
    1 => 'Reprimenda pública.',
    2 => 'Multa de ${detalhes[0]} PO (1d6).',
    3 => '${detalhes[0]} dias de prisão (1d4).',
    4 =>
      '${detalhes[0]} dias de prisão (1d6) e ${detalhes[1]} PO de multa '
          '(1d10 × 10).',
    5 => '${detalhes[0]} semanas de prisão (2d6).',
    6 => '${detalhes[0]} meses de prisão (3d6).',
    7 => 'Banimento por ${detalhes[0]} anos (1d6+4).',
    8 => 'Banimento perpétuo.',
    9 => 'Prisão perpétua.',
    _ => 'Execução pública.',
  };

  @override
  String get titulo => 'Pena pelo Livro II';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Crime ${classe.rotulo.toLowerCase()}, ${classe.dado}: '
      '${classe.bonus == 0 ? dado : '$dado+${classe.bonus} = ${dado + classe.bonus}'}',
      descricao,
    ),
  ];
}

/// Quem vem atrás de um fugitivo reconhecido (p. 47).
enum Cacadores {
  cidadaos('cidadãos com armas improvisadas', 2, 10, 10, 187),
  guarda('guardas de um destacamento', 2, 6, 0, 190),
  bandidos('bandidos atrás da recompensa', 2, 4, 0, 183),
  mercenarios('mercenários', 2, 6, 0, 188),
  iniciantes('aventureiros iniciantes', 1, 4, 1, 180),
  experientes('aventureiros experientes', 1, 4, 2, 181);

  const Cacadores(this.nome, this.vezes, this.lados, this.bonus, this.pagina);
  final String nome;
  final int vezes;
  final int lados;
  final int bonus;

  /// Página do Livro III.
  final int pagina;

  String get dado => '${vezes}d$lados${bonus == 0 ? '' : '+$bonus'}';
}

/// Fugitivo da lei: reputação, recompensa e o teste de ser reconhecido
/// (pp. 46–47).
class Fugitivo implements Ficha {
  final GrauDoCrime grau;
  final int dadoDoReconhecimento;
  final int? dadoDosCacadores;
  final Cacadores? cacadores;
  final int? dadoDoGrupo;
  final int? quantos;

  const Fugitivo({
    required this.grau,
    required this.dadoDoReconhecimento,
    this.dadoDosCacadores,
    this.cacadores,
    this.dadoDoGrupo,
    this.quantos,
  });

  bool get reconhecido => dadoDoReconhecimento <= grau.reputacao;

  @override
  String get titulo => reconhecido
      ? (cacadores == null ? 'Reconhecido' : 'Reconhecido e caçado')
      : 'Passou despercebido';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Reputação',
      'Infame ${grau.reputacao}, pelo crime ${grau.rotulo.toLowerCase()} '
          '(Livro II, p. 58).',
    ),
    MapEntry('Recompensa', switch (grau.recompensa) {
      final po? =>
        'Cartaz de procura-se: $po PO'
            '${grau == GrauDoCrime.especial ? ', vivo ou morto' : ''}.',
      null => 'Nenhuma: a reputação ainda é baixa para cartaz.',
    }),
    MapEntry(
      'Reconhecido, ${grau.reputacao} em 1d6: $dadoDoReconhecimento',
      reconhecido
          ? 'Alguém da cidade reconheceu e espalhou rumores.'
          : 'Ninguém reparou desta vez.',
    ),
    if (reconhecido)
      MapEntry('Caçadores, 1–3 em 1d6: $dadoDosCacadores', switch (cacadores) {
        final c? =>
          '1d6: $dadoDoGrupo, $quantos ${c.nome} (${c.dado}) aparecem nos '
              'próximos dias. Livro III, p. ${c.pagina}.',
        null => 'Os rumores não chegaram a quem caça recompensas.',
      }),
  ];
}

/// Sorteios de lei e crime.
class GeradorDaLei {
  final DiceRoller _dados;

  GeradorDaLei([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  int _d(int vezes, int lados) => _dados.rollDice(vezes, lados);

  TesteDeReacao reacao([int modificador = 0]) =>
      TesteDeReacao(_d(2, 6), modificador);

  ChamadoDaGuarda chamar({required int status, int modificador = 0}) {
    final socorro = _d(1, 6);
    if (socorro > status) {
      return ChamadoDaGuarda(status: status, dadoDoSocorro: socorro);
    }
    final minutos = _d(1, 4);
    final soldados = _d(1, 3) + 1;
    return ChamadoDaGuarda(
      status: status,
      dadoDoSocorro: socorro,
      minutos: minutos,
      soldados: soldados,
      reacao: reacao(modificador),
    );
  }

  Suborno subornar() {
    final d = _d(1, 6);
    return Suborno(d, d <= 2 ? reacao(-4) : null);
  }

  Reforcos reforcos() {
    final d = _d(1, 6);
    if (d > 3) return Reforcos(d, null, null);
    return Reforcos(d, _d(2, 6), _d(1, 6) + 2);
  }

  /// Modificador fixo de cada dia do julgamento (p. 44).
  static int modificadorDoReu({
    int reputacao = 0,
    bool mesmoAlinhamento = false,
    bool forasteiro = false,
  }) => reputacao + (mesmoAlinhamento ? 1 : 0) - (forasteiro ? 1 : 0);

  /// Um teste por dia até sair Condenado ou Inocentado; crime especial é
  /// sempre condenado. [limite] só protege de um laço sem fim.
  Julgamento julgar({
    required GrauDoCrime grau,
    int modificador = 0,
    int limite = 365,
  }) {
    final dias = <DiaDeJulgamento>[];
    var condenado = grau == GrauDoCrime.especial;
    if (!condenado) {
      var deOntem = 0;
      while (dias.length < limite) {
        final dia = DiaDeJulgamento(_d(2, 6), modificador + deOntem);
        dias.add(dia);
        if (dia.total <= 3) {
          condenado = true;
          break;
        }
        if (dia.total >= 12) break;
        deOntem = dia.paraAmanha;
      }
    }
    return Julgamento(
      grau: grau,
      modificador: modificador,
      dias: dias,
      pena: condenado ? pena(grau) : null,
    );
  }

  Pena pena(GrauDoCrime grau) {
    final dados = _d(2, 6);
    final total = dados + grau.modificadorDaPena;
    final detalhe = switch (total) {
      <= 3 => _d(1, 6),
      <= 6 => null,
      <= 9 => _d(2, 6),
      <= 11 => grau == GrauDoCrime.leve ? _d(1, 6) : _d(2, 6) * 10,
      _ => _d(1, 4) + 1,
    };
    return Pena(dados, grau, detalhe);
  }

  Apelacao apelar(GrauDoCrime grau) {
    if (grau.modificadorDaApelacao == null) {
      throw ArgumentError('Crime especial não tem apelação.');
    }
    return Apelacao(grau, _d(2, 6));
  }

  PenaDoLivroII penaDoLivroII(ClasseDoLivroII classe) {
    final dado = _d(classe.vezes, classe.lados);
    final linha = min(dado + classe.bonus, 10);
    final detalhes = switch (linha) {
      2 => [_d(1, 6)],
      3 => [_d(1, 4)],
      4 => [_d(1, 6), _d(1, 10) * 10],
      5 => [_d(2, 6)],
      6 => [_d(3, 6)],
      7 => [_d(1, 6) + 4],
      _ => <int>[],
    };
    return PenaDoLivroII(classe, dado, detalhes);
  }

  Fugitivo fugitivo(GrauDoCrime grau) {
    final reconhecimento = _d(1, 6);
    if (reconhecimento > grau.reputacao) {
      return Fugitivo(grau: grau, dadoDoReconhecimento: reconhecimento);
    }
    final chance = _d(1, 6);
    if (chance > 3) {
      return Fugitivo(
        grau: grau,
        dadoDoReconhecimento: reconhecimento,
        dadoDosCacadores: chance,
      );
    }
    final g = _d(1, 6);
    final c = Cacadores.values[g - 1];
    return Fugitivo(
      grau: grau,
      dadoDoReconhecimento: reconhecimento,
      dadoDosCacadores: chance,
      cacadores: c,
      dadoDoGrupo: g,
      quantos: _d(c.vezes, c.lados) + c.bonus,
    );
  }
}
