// services/mesa/dominio.dart
//
// Domínios, ano a ano (Livro II, p. 131 a 134): investimento, tesouro,
// apuração anual, colonos, impostos, exército e o teste de governo da
// Tabela 9.9 (p. 133).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'funil.dart' show modificadorDeAtributo;

String _sinal(int n) => n > 0 ? '+$n' : (n < 0 ? '−${-n}' : '0');

String _po(int n) {
  final s = n.abs().toString();
  final b = StringBuffer(n < 0 ? '−' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '$b PO';
}

/// Os estados de um Domínio depois do teste de governo (p. 133 e 134).
enum EstadoDoDominio {
  prospero('Domínio próspero', 15, 'Fanática: o exército luta com fervor.'),
  seguro('Domínio seguro', 12, 'Sem mudança.'),
  normalidade('Normalidade', 10, 'Sem mudança.'),
  instabilidade(
    'Instabilidade social',
    7,
    'Destreinada: o exército luta mal este ano.',
  ),
  convulsao(
    'Convulsão social',
    0,
    'O exército se rebela contra o governante, que só tem mercenários.',
  );

  final String rotulo;

  /// PO de imposto por família neste ano.
  final int imposto;
  final String exercito;
  const EstadoDoDominio(this.rotulo, this.imposto, this.exercito);

  /// Coluna da Tabela 9.9 no teste seguinte; a convulsão não tem teste
  /// enquanto durar.
  ColunaDoGoverno? get proximaColuna => switch (this) {
    prospero => ColunaDoGoverno.prosperidade,
    seguro || normalidade => ColunaDoGoverno.normalidadeOuSeguro,
    instabilidade => ColunaDoGoverno.instabilidade,
    convulsao => null,
  };
}

/// As colunas da Tabela 9.9: como estava o Domínio no ano passado.
enum ColunaDoGoverno {
  normalidadeOuSeguro('Normalidade ou seguro', [
    (5, EstadoDoDominio.instabilidade),
    (9, EstadoDoDominio.normalidade),
    (11, EstadoDoDominio.seguro),
    (12, EstadoDoDominio.prospero),
  ]),
  prosperidade('Prosperidade', [
    (4, EstadoDoDominio.instabilidade),
    (8, EstadoDoDominio.normalidade),
    (10, EstadoDoDominio.seguro),
    (12, EstadoDoDominio.prospero),
  ]),
  instabilidade('Instabilidade', [
    (6, EstadoDoDominio.convulsao),
    (8, EstadoDoDominio.instabilidade),
    (11, EstadoDoDominio.normalidade),
    (12, EstadoDoDominio.seguro),
  ]);

  final String rotulo;
  final List<(int, EstadoDoDominio)> faixas;
  const ColunaDoGoverno(this.rotulo, this.faixas);
}

/// Livro II, Tabela 9.9. Totais abaixo de 2 ou acima de 12 ficam na ponta.
EstadoDoDominio resultadoDoGoverno(ColunaDoGoverno c, int total) {
  final t = total.clamp(2, 12);
  return c.faixas.firstWhere((f) => t <= f.$1).$2;
}

/// Escala do dado da apuração (p. 131 e 132).
const _escala = [4, 6, 8, 10];

/// A fundação de um Domínio, para mostrar.
class FundacaoDoDominio implements Ficha {
  final int dado;
  final int familias;
  const FundacaoDoDominio(this.dado, this.familias);

  int get investimento => (dado + 4) * 1000;

  @override
  String get titulo => 'Domínio fundado: ${_po(investimento)}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Investimento inicial, (1d6+4) × 1.000: $dado',
      '${_po(investimento)}: ${_po(investimento ~/ 2)} em infraestrutura, '
          '${_po(investimento ~/ 4)} em divulgação e ${_po(investimento ~/ 4)} '
          'no tesouro.',
    ),
    MapEntry('Colonos do primeiro ano, 5d6', '$familias famílias.'),
    const MapEntry(
      'Fora da conta',
      'Fortes, castelos e a sede do Domínio se pagam à parte.',
    ),
  ];
}

/// O fechamento de um ano.
class AnoDoDominio implements Ficha {
  final int ano;
  final int dadoDeApuracao;
  final int entradas;
  final int despesas;
  final int tesouro;
  final bool falencia;
  final int dadoDoGoverno;
  final List<(String, int)> modificadores;
  final ColunaDoGoverno coluna;
  final EstadoDoDominio estado;
  final int? dadoDeColonos;
  final int variacaoDeFamilias;
  final int familias;
  final int? dadoDaConspiracao;

  const AnoDoDominio({
    required this.ano,
    required this.dadoDeApuracao,
    required this.entradas,
    required this.despesas,
    required this.tesouro,
    required this.falencia,
    required this.dadoDoGoverno,
    required this.modificadores,
    required this.coluna,
    required this.estado,
    this.dadoDeColonos,
    required this.variacaoDeFamilias,
    required this.familias,
    this.dadoDaConspiracao,
  });

  int get saldo => (entradas - despesas) * 100;

  int get totalDoGoverno =>
      modificadores.fold(dadoDoGoverno, (s, m) => s + m.$2);

  String get _regraDosColonos => switch (estado) {
    EstadoDoDominio.convulsao => 'Colonos, 30% vão embora',
    EstadoDoDominio.instabilidade => 'Colonos, perde 5d6',
    EstadoDoDominio.prospero => 'Colonos, 5d6 × 3',
    EstadoDoDominio.seguro => 'Colonos, 5d6 × 2',
    EstadoDoDominio.normalidade => 'Colonos, 5d6',
  };

  @override
  String get titulo => 'Fim do ano $ano: ${estado.rotulo.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Apuração, 1d$dadoDeApuracao × 100: $entradas de entrada, '
          '$despesas de despesa',
      '${saldo >= 0 ? '+' : '−'}${_po(saldo.abs())}. Tesouro: '
          '${_po(tesouro)}${falencia ? ', em falência' : ''}.',
    ),
    MapEntry(
      'Teste de governo, 2d6: $dadoDoGoverno',
      '${[dadoDoGoverno, for (final (n, v) in modificadores) '$n ${_sinal(v)}'].join(', ')}'
          ' = $totalDoGoverno na coluna ${coluna.rotulo.toLowerCase()}: '
          '${estado.rotulo}.',
    ),
    MapEntry(
      '$_regraDosColonos${dadoDeColonos == null ? '' : ': $dadoDeColonos'}',
      '${variacaoDeFamilias >= 0 ? 'Chegam' : 'Saem'} '
          '${variacaoDeFamilias.abs()} famílias; agora são $familias.',
    ),
    MapEntry(
      'Impostos, ${estado.imposto} PO por família',
      estado.imposto == 0
          ? 'Ninguém paga este ano.'
          : '${_po(familias * estado.imposto)} para o governante.',
    ),
    MapEntry('Exército', estado.exercito),
    if (dadoDaConspiracao case final c?)
      MapEntry(
        'Conspiração, 1 em 1d6: $c',
        c == 1
            ? 'O governante sofre um atentado, talvez fatal.'
            : 'Nenhuma trama contra o governante.',
      ),
    if (estado == EstadoDoDominio.convulsao)
      const MapEntry(
        'Agora',
        'O governante abdica e foge, ou contrata mercenários contra a '
            'revolta. Vencendo, reconstrói; perdendo, é preso e executado.',
      ),
  ];
}

/// A reconstrução depois de vencer uma convulsão (p. 134).
class ReconstrucaoDoDominio implements Ficha {
  final int dado;
  const ReconstrucaoDoDominio(this.dado);

  int get investimento => (dado + 4) * 1000;

  @override
  String get titulo => 'Reconstrução: ${_po(investimento)}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Novo investimento, (1d6+4) × 1.000: $dado',
      '${_po(investimento)}; metade vira o novo tesouro '
          '(${_po(investimento ~/ 2)}).',
    ),
    const MapEntry(
      'Penalidade',
      '−2 nos testes de governo dos 3 anos seguintes.',
    ),
  ];
}

/// Um Domínio, ano a ano.
class Dominio {
  final DiceRoller _dados;
  int ano = 1;
  int investimento;
  int tesouro;
  int familias;

  /// Lados do dado da apuração: 4, 6, 8 ou 10.
  int dadoDeApuracao = 4;
  EstadoDoDominio estado = EstadoDoDominio.normalidade;

  /// Anos com −2 no teste de governo depois de uma rebelião.
  int anosDePenalidade = 0;

  int? _anoDaRetirada;
  int? _anoDaDistribuicao;
  bool _distribuiuEsteAno = false;

  Dominio({
    DiceRoller? dados,
    this.investimento = 0,
    this.tesouro = 0,
    this.familias = 0,
  }) : _dados = dados ?? DiceRoller();

  /// Investimento de (1d6+4) × 1.000 PO, um quarto no tesouro, e 5d6
  /// famílias no primeiro ano (p. 131 e 132).
  factory Dominio.fundar(DiceRoller dados) {
    final f = FundacaoDoDominio(dados.rollDice(1, 6), dados.rollDice(5, 6));
    return Dominio(
      dados: dados,
      investimento: f.investimento,
      tesouro: f.investimento ~/ 4,
      familias: f.familias,
    ).._fundacao = f;
  }

  FundacaoDoDominio? _fundacao;
  FundacaoDoDominio? get fundacao => _fundacao;

  bool get emConvulsao => estado == EstadoDoDominio.convulsao;

  /// Um soldado a cada duas famílias; na guerra, dois por família, sem
  /// impostos naquele ano (p. 132).
  int get soldados => familias ~/ 2;
  int get soldadosNaGuerra => familias * 2;

  bool get _retirouEsteAno => _anoDaRetirada == ano;

  /// Sem retirada neste ano nem no anterior, e uma vez a cada três anos.
  bool get podeDistribuir =>
      !_distribuiuEsteAno &&
      (_anoDaRetirada == null || _anoDaRetirada! < ano - 1) &&
      (_anoDaDistribuicao == null || ano - _anoDaDistribuicao! >= 3);

  /// Tirar do tesouro para o governante: −2 no próximo teste.
  void retirar(int valor) {
    tesouro -= valor;
    _anoDaRetirada = ano;
  }

  /// O governante gasta 1.000 PO seus com os colonos: +1 no próximo teste.
  void distribuir() {
    if (!podeDistribuir) return;
    _distribuiuEsteAno = true;
    _anoDaDistribuicao = ano;
  }

  ReconstrucaoDoDominio reconstruir() {
    final r = ReconstrucaoDoDominio(_dados.rollDice(1, 6));
    investimento = r.investimento;
    tesouro = r.investimento ~/ 2;
    estado = EstadoDoDominio.normalidade;
    anosDePenalidade = 3;
    return r;
  }

  /// Fecha o ano: apuração, teste de governo (2d6 + modificadores) e o que
  /// o novo estado faz com colonos, impostos e exército.
  AnoDoDominio fecharAno({
    required int carisma,
    bool venceuGuerra = false,
    bool perdeuGuerra = false,
    bool ausente = false,
    int ajusteDoTurno = 0,
  }) {
    // Na convulsão não há apuração nem teste: quem resolve é a luta.
    if (emConvulsao) {
      throw StateError('Resolva a convulsão antes de fechar o ano.');
    }
    final lados = dadoDeApuracao;
    final entradas = _dados.rollDice(1, lados);
    final despesas = _dados.rollDice(1, lados);
    final saldo = entradas - despesas;
    tesouro += saldo * 100;
    final i = _escala.indexOf(lados);
    if (saldo > 0) dadoDeApuracao = _escala[(i + 1).clamp(0, 3)];
    if (saldo < 0) dadoDeApuracao = _escala[(i - 1).clamp(0, 3)];
    final falencia = tesouro < 0;
    final modificadores = <(String, int)>[
      if (modificadorDeAtributo(carisma) != 0)
        ('Carisma', modificadorDeAtributo(carisma)),
      if (_retirouEsteAno) ('retirada', -2),
      if (_distribuiuEsteAno) ('distribuição', 1),
      if (falencia) ('falência', -2),
      if (anosDePenalidade > 0) ('rebelião recente', -2),
      if (venceuGuerra) ('guerra vencida', 1),
      if (perdeuGuerra) ('guerra perdida', -2),
      if (ausente) ('ausente em aventura', -1),
      if (ajusteDoTurno != 0) ('turno de legado', ajusteDoTurno),
    ];
    final coluna = estado.proximaColuna!;
    final dado = _dados.rollDice(2, 6);
    final total = modificadores.fold(dado, (s, m) => s + m.$2);
    final novo = resultadoDoGoverno(coluna, total);

    int? dadoDeColonos;
    int variacao;
    switch (novo) {
      case EstadoDoDominio.convulsao:
        variacao = -(familias * 3 / 10).round();
      case EstadoDoDominio.instabilidade:
        dadoDeColonos = _dados.rollDice(5, 6);
        variacao = -dadoDeColonos;
      case EstadoDoDominio.prospero:
        dadoDeColonos = _dados.rollDice(5, 6);
        variacao = dadoDeColonos * 3;
      case EstadoDoDominio.seguro:
        dadoDeColonos = _dados.rollDice(5, 6);
        variacao = dadoDeColonos * 2;
      case EstadoDoDominio.normalidade:
        dadoDeColonos = _dados.rollDice(5, 6);
        variacao = dadoDeColonos;
    }
    if (familias + variacao < 0) variacao = -familias;
    familias += variacao;
    final conspiracao = novo == EstadoDoDominio.instabilidade
        ? _dados.rollDice(1, 6)
        : null;

    final r = AnoDoDominio(
      ano: ano,
      dadoDeApuracao: lados,
      entradas: entradas,
      despesas: despesas,
      tesouro: tesouro,
      falencia: falencia,
      dadoDoGoverno: dado,
      modificadores: modificadores,
      coluna: coluna,
      estado: novo,
      dadoDeColonos: dadoDeColonos,
      variacaoDeFamilias: variacao,
      familias: familias,
      dadoDaConspiracao: conspiracao,
    );
    estado = novo;
    if (anosDePenalidade > 0) anosDePenalidade--;
    _distribuiuEsteAno = false;
    ano++;
    return r;
  }
}
