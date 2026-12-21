// services/mesa/reinos.dart
//
// Reinos instantâneos (Livro II, Tabela 9.17, p. 143), seus assentamentos
// (Tabela 9.18, p. 143) e os distritos comerciais das cidades (Tabela 9.19,
// p. 144 e 145).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Linha da Tabela 9.17 pelo 1d10: 1–4, 5–6, 7–8, 9 e 10.
int _faixa(int d) => switch (d) {
  <= 4 => 0,
  <= 6 => 1,
  <= 8 => 2,
  9 => 3,
  _ => 4,
};

/// As seis colunas da Tabela 9.17.
enum ColunaDoReino {
  cultura('Cultura e nível tecnológico', [
    'Medieval',
    'Era do Bronze',
    'Renascimento',
    'Tribal, selvagem',
    'Oriental',
  ]),
  extensao('Extensão territorial', [
    'Pequeno (1d6)',
    'Pequeno (1d6+2)',
    'Médio (2d6+2)',
    'Grande (5d6+2)',
    'Cidade-estado (1)',
  ]),
  economia('Situação econômica', [
    'Pobre, extrativista',
    'Pobre, comercial',
    'Pobre, agrícola',
    'Rica, comercial',
    'Muito rica, centro do mundo',
  ]),
  governo('Sistema de governo', [
    'Monarquia',
    'Império',
    'Conselho',
    'Teocracia',
    'Magocracia',
  ]),
  leis('Leis e alinhamento do governo', [
    'Rígidas e ordeiro',
    'Tolerantes e ordeiro',
    'Rígidas e caótico',
    'Tolerantes e caótico',
    'Neutras e neutro',
  ]),
  povo('Alinhamento do povo', [
    'Ordeiro',
    'Ordeiro',
    'Ordeiro',
    'Neutro',
    'Caótico',
  ]);

  final String rotulo;
  final List<String> linhas;
  const ColunaDoReino(this.rotulo, this.linhas);
}

String colunaDoReino(ColunaDoReino c, int d) => c.linhas[_faixa(d)];

String _milhar(int n) {
  final s = n.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Livro II, Tabela 9.18 (p. 143).
enum TipoDeAssentamento {
  aldeia('Aldeia', '1d4 × 100', 10, 5),
  vila('Vila', '(1d6+4) × 100', 20, 15),
  cidade('Cidade', '1d10 × 1.000', 1000, 50),
  metropole('Metrópole', '1d10 × 10.000', null, 95);

  final String rotulo;
  final String formula;

  /// Teto do preço em PO; a metrópole não tem.
  final int? teto;

  /// Chance, em %, de achar um especialista.
  final int especialistas;
  const TipoDeAssentamento(
    this.rotulo,
    this.formula,
    this.teto,
    this.especialistas,
  );

  static TipoDeAssentamento doDado(int d) => switch (d) {
    <= 6 => aldeia,
    <= 8 => vila,
    9 => cidade,
    _ => metropole,
  };
}

class Assentamento implements Ficha {
  final int dado;
  final int dadoDaPopulacao;

  const Assentamento(this.dado, this.dadoDaPopulacao);

  TipoDeAssentamento get tipo => TipoDeAssentamento.doDado(dado);

  int get populacao => switch (tipo) {
    TipoDeAssentamento.aldeia => dadoDaPopulacao * 100,
    TipoDeAssentamento.vila => (dadoDaPopulacao + 4) * 100,
    TipoDeAssentamento.cidade => dadoDaPopulacao * 1000,
    TipoDeAssentamento.metropole => dadoDaPopulacao * 10000,
  };

  String get resumo =>
      '${tipo.rotulo} de ${_milhar(populacao)} habitantes, teto '
      '${tipo.teto == null ? 'livre' : '${_milhar(tipo.teto!)} PO'}, '
      'especialistas ${tipo.especialistas}%';

  @override
  String get titulo => '${tipo.rotulo} de ${_milhar(populacao)} habitantes';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Tipo, Tabela 9.18, 1d10: $dado', tipo.rotulo),
    MapEntry(
      'População, ${tipo.formula}: $dadoDaPopulacao',
      '${_milhar(populacao)} habitantes',
    ),
    MapEntry(
      'Teto do preço',
      tipo.teto == null
          ? 'Sem teto: acha-se de tudo.'
          : '${_milhar(tipo.teto!)} PO',
    ),
    MapEntry('Especialistas', '${tipo.especialistas}%'),
  ];
}

class Reino implements Ficha {
  /// O 1d10 de cada coluna, na ordem de [ColunaDoReino].
  final List<int> dados;

  /// Os dados da extensão; vazio na cidade-estado.
  final int? dadoDaExtensao;
  final List<Assentamento> assentamentos;

  const Reino(this.dados, this.dadoDaExtensao, this.assentamentos);

  String coluna(ColunaDoReino c) => colunaDoReino(c, dados[c.index]);

  @override
  String get titulo =>
      '${coluna(ColunaDoReino.governo)} '
      '${coluna(ColunaDoReino.cultura).toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() {
    final n = assentamentos.length;
    return [
      for (final c in ColunaDoReino.values)
        MapEntry(
          '${c.rotulo}, 1d10: ${dados[c.index]}',
          c == ColunaDoReino.extensao
              ? '${coluna(c)}: $n '
                    '${n == 1 ? 'assentamento' : 'assentamentos'}'
                    '${dadoDaExtensao == null ? '' : ' (rolou $dadoDaExtensao)'}'
              : coluna(c),
        ),
      for (var i = 0; i < n; i++)
        MapEntry('Assentamento ${i + 1}', assentamentos[i].resumo),
    ];
  }
}

// ---------------------------------------------------------------------------
// Distritos comerciais
// ---------------------------------------------------------------------------

/// Livro II, Tabela 9.19 (p. 145): as colunas, de 1 a 20, e a chance de
/// achar em dia de feira um negócio que não está no mercado.
enum TamanhoDoMercado {
  pequeno('Mercado pequeno', 5, [
    'Taverneiro',
    'Padeiro',
    'Marceneiro',
    'Cervejeiro',
    'Açougueiro',
    'Carpinteiro/marceneiro',
    'Ferreiro',
    'Costureiro',
    'Curtidor',
    'Estábulo/cavalariço',
    'Barbeiro',
    'Peixeiro',
    'Granjeiro ou pecuarista',
    'Agricultor (cereais)',
    'Agricultor (hortaliças)',
    'Agricultor (frutas)',
    'Pedreiro',
    'Tecelão',
    'Sapateiro',
    'Armeiro',
  ]),
  // A linha 1 do médio e do grande é "todos das colunas anteriores".
  medio('Mercado médio', 3, [
    '',
    'Construtor de caixões',
    'Construtor',
    'Moleiro',
    'Ourives',
    'Oleiro',
    'Cinzelador',
    'Carvoeiro',
    'Armadureiro',
    'Papeleiro',
    'Tosquiador',
    'Fabricante de cordas',
    'Fabricante de velas',
    'Tanoeiro',
    'Vidraceiro',
    'Construtor de carroças',
    'Construtor de barcos',
    'Flecheiro',
    'Peleiro',
    'Tapeceiro',
  ]),
  grande('Mercado grande', 2, [
    '',
    'Treinador de animais',
    'Mercador de especiarias',
    'Mercador de sedas',
    'Seleiro',
    'Tabelião/escriba',
    'Pintor de afrescos',
    'Afiador de lâminas',
    'Soprador de vidros',
    'Florista',
    'Perfumista',
    'Luthier',
    'Cartógrafo',
    'Veterinário',
    'Tatuador',
    'Agiota',
    'Mercenário',
    'Corretor de imóveis',
    'Joalheiro',
    'Tabelião/copista',
  ]);

  final String rotulo;

  /// Chance em 1d6 de achar, em dia de feira, um negócio desta coluna.
  final int chanceNaFeira;
  final List<String> negocios;
  const TamanhoDoMercado(this.rotulo, this.chanceNaFeira, this.negocios);

  /// Todos os negócios da tabela, com a coluna de cada um.
  static List<(TamanhoDoMercado, String)> get todos => [
    for (final m in values)
      for (final n in m.negocios)
        if (n.isNotEmpty) (m, n),
  ];
}

class DistritoComercial implements Ficha {
  final TamanhoDoMercado tamanho;
  final int dado;

  const DistritoComercial(this.tamanho, this.dado);

  /// 1d10+10.
  int get resultado => dado + 10;

  /// O que o mercado tem: as colunas menores inteiras e a sua até o
  /// resultado.
  List<String> get presentes => [
    for (final m in TamanhoDoMercado.values)
      if (m.index < tamanho.index)
        ...m.negocios.where((n) => n.isNotEmpty)
      else if (m == tamanho)
        ...m.negocios.take(resultado).where((n) => n.isNotEmpty),
  ];

  bool tem(String negocio) => presentes.contains(negocio);

  List<(TamanhoDoMercado, String)> get ausentes => [
    for (final (m, n) in TamanhoDoMercado.todos)
      if (!tem(n)) (m, n),
  ];

  @override
  String get titulo => '${tamanho.rotulo}: ${presentes.length} negócios';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Tabela 9.19, 1d10+10: $resultado',
      '${presentes.length} '
          'negócios fixos.',
    ),
    for (final m in TamanhoDoMercado.values)
      if (m.index < tamanho.index)
        MapEntry(m.rotulo, 'Todos.')
      else if (m == tamanho)
        MapEntry(
          m.rotulo,
          '${m.negocios.take(resultado).where((n) => n.isNotEmpty).join(', ')}.',
        ),
    for (final m in TamanhoDoMercado.values)
      if (ausentes.where((a) => a.$1 == m).toList() case final fora
          when fora.isNotEmpty)
        MapEntry(
          'Só em dia de feira, 1–${m.chanceNaFeira} em 1d6',
          '${fora.map((a) => a.$2).join(', ')}.',
        ),
  ];
}

/// Procurar um negócio que falta no mercado, num dia de feira.
class ProcuraNaFeira implements Ficha {
  final String negocio;
  final TamanhoDoMercado coluna;

  /// Nulo quando o mercado já tem o negócio.
  final int? dado;

  const ProcuraNaFeira(this.negocio, this.coluna, this.dado);

  bool get achou => dado == null || dado! <= coluna.chanceNaFeira;

  @override
  String get titulo => '$negocio: ${achou ? 'achou' : 'não achou'}';

  @override
  List<MapEntry<String, String>> campos() => [
    if (dado case final d?)
      MapEntry(
        'Feira, 1–${coluna.chanceNaFeira} em 1d6: $d',
        achou ? 'Um ambulante oferece o serviço.' : 'Ninguém na feira faz.',
      )
    else
      const MapEntry('Mercado', 'Tem loja fixa: nem precisa de feira.'),
  ];
}

class GeradorDeReinos {
  final DiceRoller _dados;
  GeradorDeReinos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Um 1d10 em cada coluna da 9.17; a extensão dá quantos assentamentos
  /// rolar na 9.18 (a cidade-estado tem um).
  Reino reino() {
    final dados = [
      for (final _ in ColunaDoReino.values) _dados.rollDice(1, 10),
    ];
    final (quantos, dadoDaExtensao) = switch (_faixa(
      dados[ColunaDoReino.extensao.index],
    )) {
      0 => _comDado(_dados.rollDice(1, 6)),
      1 => _comDado(_dados.rollDice(1, 6) + 2),
      2 => _comDado(_dados.rollDice(2, 6) + 2),
      3 => _comDado(_dados.rollDice(5, 6) + 2),
      _ => (1, null),
    };
    return Reino(dados, dadoDaExtensao, [
      for (var i = 0; i < quantos; i++) assentamento(),
    ]);
  }

  (int, int?) _comDado(int n) => (n, n);

  Assentamento assentamento() {
    final d = _dados.rollDice(1, 10);
    final p = switch (TipoDeAssentamento.doDado(d)) {
      TipoDeAssentamento.aldeia => _dados.rollDice(1, 4),
      TipoDeAssentamento.vila => _dados.rollDice(1, 6),
      _ => _dados.rollDice(1, 10),
    };
    return Assentamento(d, p);
  }

  DistritoComercial distrito(TamanhoDoMercado tamanho) =>
      DistritoComercial(tamanho, _dados.rollDice(1, 10));

  ProcuraNaFeira procurarNaFeira(DistritoComercial m, String negocio) {
    final coluna = TamanhoDoMercado.todos.firstWhere((t) => t.$2 == negocio).$1;
    return ProcuraNaFeira(
      negocio,
      coluna,
      m.tem(negocio) ? null : _dados.rollDice(1, 6),
    );
  }
}
