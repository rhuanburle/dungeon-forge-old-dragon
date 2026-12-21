// services/urban/taverna.dart
//
// Tavernas, estalagens, bordéis e tábulas: categoria, comida e bebida,
// hospedagem, informações e rinhas (Guia de Campanha Urbana pp. 29–37,
// Tabelas 2.5, 2.6, 2.8 e 2.9).

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import '../../utils/money_format.dart';

/// Categoria da casa (p. 30).
enum CategoriaDeTaverna {
  rustica('rústica', 'Trabalhadores, com serviço simples e barato.', 10),
  padrao(
    'padrão',
    'Trabalhadores com mais dinheiro, comerciantes e artesãos abastados.',
    100,
  ),
  luxo(
    'de luxo',
    'Nobres, comerciantes ricos e outros abastados. Só existe em metrópoles.',
    1000,
  );

  const CategoriaDeTaverna(this.adjetivo, this.frequentadores, this.apostaPc);

  /// "rústica", "padrão", "de luxo".
  final String adjetivo;
  final String frequentadores;

  /// Aposta mínima numa tábula (p. 36), em PC.
  final int apostaPc;

  String get rotulo => switch (this) {
    rustica => 'Rústica',
    padrao => 'Padrão',
    luxo => 'Luxo',
  };
}

/// O que a casa oferece além do salão (p. 31).
enum TipoDeTaverna {
  taverna('Taverna', 'Só o salão, com comida, bebida e o quadro de avisos.'),
  estalagem('Estalagem', 'Hospedagem para viajantes.'),
  bordel('Bordel', 'Companhia, discrição e informação comprada.'),
  tabula('Tábula', 'Jogos de azar e rinhas, também chamada casa de fortuna.');

  const TipoDeTaverna(this.rotulo, this.servicos);
  final String rotulo;
  final String servicos;
}

enum TipoDoCardapio { comida, bebida, tabaco }

/// Linha da Tabela 2.5: preço em PC na rústica, na padrão e na de luxo;
/// nulo quando a categoria não serve.
class ItemDoCardapio {
  final String nome;
  final TipoDoCardapio tipo;
  final List<int?> pc;
  final bool sobremesa;

  const ItemDoCardapio(this.nome, this.tipo, this.pc, {this.sobremesa = false});

  int? precoEm(CategoriaDeTaverna c) => pc[c.index];
}

const _c = TipoDoCardapio.comida;
const _b = TipoDoCardapio.bebida;
const _t = TipoDoCardapio.tabaco;

/// Tabela 2.5 Comida e Bebida (p. 30).
const cardapio = <ItemDoCardapio>[
  ItemDoCardapio('Pão, queijo e frutas frescas', _c, [5, 8, 100]),
  ItemDoCardapio('Mingau de cereais', _c, [5, 8, null]),
  ItemDoCardapio('Ovos com vegetais', _c, [5, 8, null]),
  ItemDoCardapio('Ensopado de vegetais', _c, [8, 10, 300]),
  ItemDoCardapio('Torta de vegetais', _c, [8, 10, 300]),
  ItemDoCardapio('Torta de peixe ou aves', _c, [10, 30, 600]),
  ItemDoCardapio('Ensopado de carne', _c, [null, 50, 1000]),
  ItemDoCardapio('Carne ou ave assada', _c, [null, 100, 1000]),
  ItemDoCardapio('Frutas, geleias e mel', _c, [
    null,
    null,
    300,
  ], sobremesa: true),
  ItemDoCardapio('Aguardente', _b, [1, 2, 10]),
  ItemDoCardapio('Cerveja', _b, [5, 10, 50]),
  ItemDoCardapio('Licor', _b, [null, 50, 100]),
  ItemDoCardapio('Vinho', _b, [null, null, 500]),
  ItemDoCardapio('Vinho élfico', _b, [null, null, 1000]),
  ItemDoCardapio('Fumo para mascar', _t, [1, 2, null]),
  ItemDoCardapio('Fumo para cachimbo', _t, [2, 5, 10]),
  ItemDoCardapio('Fumo exótico para cachimbo', _t, [null, null, 500]),
];

/// Uma hospedagem numa categoria: preço, chance de vaga em 1d6 e o dado
/// das vagas (Tabela 2.6, p. 31).
class OfertaDeHospedagem {
  final int pc;
  final int chance;
  final int vezes;
  final int lados;

  const OfertaDeHospedagem(this.pc, this.chance, this.vezes, this.lados);

  String get dado => '${vezes}d$lados';
}

class Hospedagem {
  final String nome;
  final List<OfertaDeHospedagem?> ofertas;

  const Hospedagem(this.nome, this.ofertas);
}

/// Tabela 2.6 Hospedagem (p. 31).
const hospedagens = <Hospedagem>[
  Hospedagem('Baia no estábulo', [
    OfertaDeHospedagem(5, 2, 1, 4),
    OfertaDeHospedagem(5, 3, 1, 4),
    null,
  ]),
  Hospedagem('Chão do salão principal', [
    OfertaDeHospedagem(10, 2, 2, 6),
    OfertaDeHospedagem(10, 3, 2, 6),
    null,
  ]),
  Hospedagem('Quarto compartilhado', [
    null,
    OfertaDeHospedagem(100, 3, 1, 4),
    null,
  ]),
  Hospedagem('Quarto privado', [
    null,
    OfertaDeHospedagem(500, 2, 1, 6),
    OfertaDeHospedagem(1500, 4, 2, 6),
  ]),
];

/// Amenidades da Tabela 2.6, em PC por categoria. O corte de cabelo e
/// barba vem em branco na coluna padrão e fica como não oferecido.
const amenidades = <String, List<int?>>{
  'Banho coletivo': [null, 100, 300],
  'Banho privativo': [null, 200, 1000],
  'Corte de cabelo e barba': [null, null, 500],
};

/// Tabela 2.8 Comprando Informações (p. 35), em PC por categoria.
const precoDoRumor = <int?>[35000, 25000, null];
const precoDaPista = <int?>[null, 75000, 100000];

String _juntar(List<String> partes) => partes.length <= 1
    ? partes.join()
    : '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';

String _nomeDaCasa(TipoDeTaverna t, CategoriaDeTaverna c) =>
    '${t.rotulo} ${c.adjetivo}';

/// O salão: quem frequenta, pratos do dia e preços (p. 30).
class SalaoDaTaverna implements Ficha {
  final TipoDeTaverna tipo;
  final CategoriaDeTaverna categoria;

  /// Pratos sorteados e o dado de cada um.
  final List<(ItemDoCardapio, int)> pratos;

  /// 1d3+1 de pratos na casa de luxo; nulo nas outras (um prato do dia).
  final int? quantosPratos;

  const SalaoDaTaverna({
    required this.tipo,
    required this.categoria,
    required this.pratos,
    this.quantosPratos,
  });

  /// Bordel cobra o dobro da comida e da bebida (p. 35).
  int get _fator => tipo == TipoDeTaverna.bordel ? 2 : 1;

  String _preco(ItemDoCardapio i) => formatarPc(i.precoEm(categoria)! * _fator);

  String _lista(TipoDoCardapio t) => _juntar([
    for (final i in cardapio)
      if (i.tipo == t && i.precoEm(categoria) != null)
        '${i.nome.toLowerCase()} ${_preco(i)}',
  ]);

  int get _ladoDoPrato => cardapioDoDia(categoria).length;

  @override
  String get titulo => _nomeDaCasa(tipo, categoria);

  @override
  List<MapEntry<String, String>> campos() {
    final dados = pratos.map((p) => p.$2).toList();
    final sobremesa = cardapio.where(
      (i) => i.sobremesa && i.precoEm(categoria) != null,
    );
    return [
      MapEntry('Quem frequenta', categoria.frequentadores),
      MapEntry('Além do salão', tipo.servicos),
      if (tipo == TipoDeTaverna.bordel)
        const MapEntry(
          'Funciona',
          'Das 18h ao amanhecer, com comida e bebida pelo dobro.',
        ),
      MapEntry(
        quantosPratos == null
            ? 'Prato do dia, 1d$_ladoDoPrato: ${dados.first}'
            : 'Cardápio, 1d3+1: $quantosPratos; 1d$_ladoDoPrato: '
                  '${_juntar(dados.map((d) => '$d').toList())}',
        _juntar([
          for (final (i, _) in pratos) '${i.nome.toLowerCase()} ${_preco(i)}',
          for (final s in sobremesa)
            'de sobremesa ${s.nome.toLowerCase()} ${_preco(s)}',
        ]),
      ),
      MapEntry('Bebida', _lista(TipoDoCardapio.bebida)),
      MapEntry('Tabaco', _lista(TipoDoCardapio.tabaco)),
      MapEntry(
        'Informação',
        categoria == CategoriaDeTaverna.luxo
            ? 'Sem quadro de avisos, que casa de luxo não tem. Cada noite de '
                  'bebedeira rende 1d4 rumores, verdadeiros e falsos.'
            : 'Quadro de avisos com 1d4+1 anúncios úteis. Cada noite de '
                  'bebedeira rende 1d4 rumores, verdadeiros e falsos.',
      ),
    ];
  }
}

/// Pratos que podem sair no dia, sem a sobremesa.
List<ItemDoCardapio> cardapioDoDia(CategoriaDeTaverna c) => [
  for (final i in cardapio)
    if (i.tipo == TipoDoCardapio.comida && !i.sobremesa && i.precoEm(c) != null)
      i,
];

/// Uma hospedagem testada: o dado da chance e, se há vaga, quantas.
class VagaTestada {
  final Hospedagem hospedagem;
  final OfertaDeHospedagem oferta;
  final int dado;
  final int? vagas;

  const VagaTestada(this.hospedagem, this.oferta, this.dado, this.vagas);
}

/// Hospedagem de uma estalagem (Tabela 2.6, pp. 31–34).
class HospedagemDaEstalagem implements Ficha {
  final CategoriaDeTaverna categoria;
  final List<VagaTestada> vagas;

  const HospedagemDaEstalagem(this.categoria, this.vagas);

  @override
  String get titulo => 'Hospedagem';

  @override
  List<MapEntry<String, String>> campos() {
    final extras = [
      for (final MapEntry(:key, :value) in amenidades.entries)
        if (value[categoria.index] case final pc?)
          '${key.toLowerCase()} ${formatarPc(pc)}',
    ];
    return [
      for (final v in vagas)
        MapEntry(
          '${v.hospedagem.nome}, ${formatarPc(v.oferta.pc)}',
          '${v.oferta.chance} em 1d6: ${v.dado}, '
              '${v.vagas == null ? 'lotado' : '${v.vagas} ${v.vagas == 1 ? 'vaga' : 'vagas'} (${v.oferta.dado})'}',
        ),
      MapEntry('Amenidades', extras.isEmpty ? 'Nenhuma' : _juntar(extras)),
      const MapEntry(
        'Como é',
        'O chão do salão vale da hora de fechar até a família acordar. O '
            'quarto compartilhado é um cômodo de palha para vários; o '
            'privado tem tranca, baú e cama para dois.',
      ),
    ];
  }
}

/// Informação comprada ou espalhada num bordel (Tabela 2.8, p. 35).
class InformacaoDoBordel implements Ficha {
  final CategoriaDeTaverna categoria;

  /// 2d12+2 horas para uma informação espalhada chegar.
  final int horas;

  const InformacaoDoBordel(this.categoria, this.horas);

  String _preco(List<int?> tabela) => switch (tabela[categoria.index]) {
    final pc? => formatarPc(pc),
    null => 'não se vende nesta categoria',
  };

  @override
  String get titulo => 'Informação';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Rumor', _preco(precoDoRumor)),
    MapEntry('Pista para sussurro', _preco(precoDaPista)),
    const MapEntry(
      'Regras',
      'O rumor comprado aqui é sempre verdadeiro. Uma compra por aventura, '
          'rumor ou pista.',
    ),
    MapEntry(
      'Espalhar, 2d12+2: $horas',
      'Pelo mesmo preço, um rumor ou pista, falso ou não, chega a quem '
          'interessa em $horas horas.',
    ),
    const MapEntry(
      'Discrição',
      'Quem se encontra aqui não é visto lá fora, a não ser que alguém '
          'compre essa informação.',
    ),
  ];
}

/// Apostas de uma tábula (p. 36).
class ApostasDaTabula implements Ficha {
  final CategoriaDeTaverna categoria;

  const ApostasDaTabula(this.categoria);

  @override
  String get titulo => 'Apostas';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Aposta mínima',
      '${formatarPc(categoria.apostaPc)}'
          '${categoria == CategoriaDeTaverna.luxo ? ', e há mesas de 500 PO' : ''}',
    ),
    const MapEntry(
      'Corsário',
      'Tábua de casas 2 a 12; cada rodada joga 2d6. A casa 7 é do Rei e '
          'junta moedas; o 12 leva tudo e encerra o jogo.',
    ),
    const MapEntry(
      'Roda de Orcus',
      'Roleta de 1 a 12 (1d12). Par, ímpar, menor ou maior pagam 1,5 '
          'para 1; o vizinho, 3 para 1; o número exato, 12 para 1.',
    ),
    const MapEntry(
      'Rinha',
      'O último de pé vence. Favorito paga 1,5 para 1, azarão 3 para 1.',
    ),
    const MapEntry(
      'Habilidade',
      'Dardos, machadinhas, queda de braço e bebida, com a casa de árbitra '
          'por uma taxa.',
    ),
  ];
}

/// Lutador ou animal da Tabela 2.9 (p. 37).
class Lutador {
  final String nome;
  final String ficha;

  /// Animais da coluna 3 lutam contra vários lutadores armados.
  final int contra;

  const Lutador(this.nome, this.ficha, {this.contra = 1});
}

/// Tipo de rinha, a coluna da Tabela 2.9.
enum TipoDeRinha {
  desarmados('Luta desarmada entre lutadores'),
  armados('Luta com armas entre lutadores'),
  contraAnimal('Lutador armado contra animal'),
  animais('Luta entre animais');

  const TipoDeRinha(this.rotulo);
  final String rotulo;
}

const _meio = 'DV ½';

/// Tabela 2.9 Rinhas de Luta, uma lista por coluna. A MO do lobo não vem
/// impressa.
const lutadores = <TipoDeRinha, List<Lutador>>{
  TipoDeRinha.desarmados: [
    Lutador(
      'Elandor, elfo-sem-uma-orelha',
      '$_meio (2 PV), CA 10, JP 5, MO 7; nocauteia com 1 em 1d6',
    ),
    Lutador(
      'Yanka, a Fura-Olhos',
      '$_meio (3 PV), CA 11, JP 5, MO 7; nocauteia com 1–2 em 1d6',
    ),
    Lutador(
      'Bombom, o Jumento',
      '$_meio (4 PV), CA 11, JP 5, MO 7; nocauteia com 1–2 em 1d6',
    ),
    Lutador(
      'Rurik, Barba de Aço',
      '$_meio (3 PV), CA 12, JP 5, MO 7; nocauteia com 1–2 em 1d6',
    ),
    Lutador(
      'O Mascarado Escarlate',
      '$_meio (4 PV), CA 12, JP 5, MO 7; nocauteia com 1–2 em 1d6',
    ),
    Lutador(
      'Engol, o Gigante',
      '$_meio (4 PV), CA 11, JP 5, MO 7; nocauteia com 1–3 em 1d6',
    ),
  ],
  TipoDeRinha.armados: [
    Lutador(
      'Kaelthir, o Sem Dente',
      '$_meio (3 PV), CA 10, JP 6, MO 7; maça +0 (1d8)',
    ),
    Lutador(
      'Drogvar, Martelo Pesado',
      '$_meio (3 PV), CA 10, JP 6, MO 7; martelo +1 (1d8+1)',
    ),
    Lutador(
      'Orlan, o Fedido',
      '$_meio (3 PV), CA 10, JP 5, MO 7; espada curta +2 (1d8+1)',
    ),
    Lutador(
      'Godofredo, Ventre de Ferro',
      '$_meio (4 PV), CA 11, JP 5, MO 7; machado +2 (1d8)',
    ),
    Lutador(
      'Vectra, Gago Mortal',
      '$_meio (3 PV), CA 12, JP 5, MO 7; espada curta +2 (1d8+1)',
    ),
    Lutador(
      'Selena, Mão de Cotoco',
      '$_meio (4 PV), CA 12, JP 6, MO 7; espada curta +0 (1d6)',
    ),
  ],
  TipoDeRinha.contraAnimal: [
    Lutador('Cão', '$_meio (4 PV), CA 14, JP 18, MO 8; mordida +1 (1d4)'),
    Lutador('Carcaju', 'DV 1 (5 PV), CA 14, JP 18, MO 10; mordida +2 (1d4)'),
    Lutador('Coiote', 'DV 1+2 (7 PV), CA 13, JP 18, MO 7; mordida +1 (1d4+1)'),
    Lutador(
      'Lobo',
      'DV 2+2 (12 PV), CA 13, JP 18; mordida +2 (1d6)',
      contra: 2,
    ),
    Lutador(
      'Javali',
      'DV 3 (15 PV), CA 13, JP 17, MO 9; presa +4 (2d4)',
      contra: 3,
    ),
    Lutador(
      'Urso negro',
      'DV 4 (20 PV), CA 14, JP 17, MO 7; 2 garras +5 (1d3) e mordida +5 '
          '(1d6)',
      contra: 4,
    ),
  ],
  TipoDeRinha.animais: [
    Lutador('5 ratos', 'DV 1 (5 PV), CA 12, JP 18, MO 5; mordida +0 (1d4)'),
    Lutador('Cão', '$_meio (4 PV), CA 14, JP 18, MO 8; mordida +1 (1d4)'),
    Lutador('Raposa', 'DV 1 (5 PV), CA 14, JP 18, MO 7; mordida +1 (1d4)'),
    Lutador('Carcaju', 'DV 1 (5 PV), CA 14, JP 18, MO 10; mordida +2 (1d4)'),
    Lutador('2 cães', '$_meio (4 PV), CA 14, JP 18, MO 8; mordida +1 (1d4)'),
    Lutador(
      'Cobra constritora',
      'DV 3 (15 PV), CA 14, JP 17, MO 8; mordida +4 (1d4) que agarra e '
          'aperta por 2d4 a cada rodada, até um ataque certeiro soltar',
    ),
  ],
};

/// Um lado da rinha: quem luta e o d6 que o trouxe.
typedef LadoDaRinha = List<(Lutador, int)>;

/// A rinha da noite (Tabela 2.9, p. 37).
class Rinha implements Ficha {
  final TipoDeRinha tipo;
  final int dadoDoTipo;
  final LadoDaRinha um;
  final LadoDaRinha outro;

  const Rinha({
    required this.tipo,
    required this.dadoDoTipo,
    required this.um,
    required this.outro,
  });

  static int _maior(LadoDaRinha lado) =>
      lado.map((l) => l.$2).reduce((a, b) => a > b ? a : b);

  /// Favorito é o resultado mais alto (p. 36).
  LadoDaRinha get favorito => _maior(um) > _maior(outro) ? um : outro;
  LadoDaRinha get azarao => identical(favorito, um) ? outro : um;

  static String _nomes(LadoDaRinha lado) =>
      _juntar([for (final (l, _) in lado) l.nome]);

  @override
  String get titulo => '${_nomes(um)} contra ${_nomes(outro)}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Rinha, 1d4: $dadoDoTipo', tipo.rotulo),
    for (final (l, d) in [...um, ...outro])
      MapEntry('${l.nome}, 1d6: $d', l.ficha),
    MapEntry(
      'Apostas',
      'Em ${_nomes(favorito)}, o favorito, paga 1,5 para 1; em '
          '${_nomes(azarao)}, o azarão, 3 para 1.',
    ),
  ];
}

/// Sorteios das casas da cidade.
class GeradorDeTaverna {
  final DiceRoller _dados;

  GeradorDeTaverna([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// A casa aberta: o salão e, conforme o tipo, a hospedagem, a
  /// informação ou as apostas.
  List<Ficha> abrir({
    required TipoDeTaverna tipo,
    required CategoriaDeTaverna categoria,
  }) => [
    salao(tipo: tipo, categoria: categoria),
    if (tipo == TipoDeTaverna.estalagem) hospedagem(categoria),
    if (tipo == TipoDeTaverna.bordel)
      InformacaoDoBordel(categoria, _dados.rollDice(2, 12) + 2),
    if (tipo == TipoDeTaverna.tabula) ApostasDaTabula(categoria),
  ];

  SalaoDaTaverna salao({
    required TipoDeTaverna tipo,
    required CategoriaDeTaverna categoria,
  }) {
    final opcoes = cardapioDoDia(categoria);
    final luxo = categoria == CategoriaDeTaverna.luxo;
    // Luxo: até 1d3+1 pratos (p. 30); nas outras, o que houver no dia.
    final quantos = luxo ? _dados.rollDice(1, 3) + 1 : 1;
    final pratos = <(ItemDoCardapio, int)>[];
    while (pratos.length < quantos) {
      final d = _dados.rollDice(1, opcoes.length);
      final prato = opcoes[d - 1];
      if (pratos.any((p) => p.$1 == prato)) continue;
      pratos.add((prato, d));
    }
    return SalaoDaTaverna(
      tipo: tipo,
      categoria: categoria,
      pratos: pratos,
      quantosPratos: luxo ? quantos : null,
    );
  }

  HospedagemDaEstalagem hospedagem(CategoriaDeTaverna categoria) {
    final vagas = <VagaTestada>[];
    for (final h in hospedagens) {
      final oferta = h.ofertas[categoria.index];
      if (oferta == null) continue;
      final d = _dados.rollDice(1, 6);
      vagas.add(
        VagaTestada(
          h,
          oferta,
          d,
          d <= oferta.chance
              ? _dados.rollDice(oferta.vezes, oferta.lados)
              : null,
        ),
      );
    }
    return HospedagemDaEstalagem(categoria, vagas);
  }

  /// 1d4 para a coluna e 1d6 por lutador, sem repetir (p. 36). Contra
  /// animal, o animal sai da coluna 3 e os lutadores da coluna 2, tantos
  /// quantos o animal enfrenta.
  Rinha rinha() {
    final dadoDoTipo = _dados.rollDice(1, 4);
    final tipo = TipoDeRinha.values[dadoDoTipo - 1];
    if (tipo == TipoDeRinha.contraAnimal) {
      final d = _dados.rollDice(1, 6);
      final animal = lutadores[tipo]![d - 1];
      // Um empate com o animal não teria favorito: rola de novo.
      final lado = _sortear(TipoDeRinha.armados, animal.contra, evitar: {d});
      return Rinha(
        tipo: tipo,
        dadoDoTipo: dadoDoTipo,
        um: lado,
        outro: [(animal, d)],
      );
    }
    final lados = _sortear(tipo, 2);
    return Rinha(
      tipo: tipo,
      dadoDoTipo: dadoDoTipo,
      um: [lados.first],
      outro: [lados.last],
    );
  }

  LadoDaRinha _sortear(
    TipoDeRinha coluna,
    int quantos, {
    Set<int> evitar = const {},
  }) {
    final usados = {...evitar};
    final lado = <(Lutador, int)>[];
    while (lado.length < quantos) {
      final d = _dados.rollDice(1, 6);
      if (!usados.add(d)) continue;
      lado.add((lutadores[coluna]![d - 1], d));
    }
    return lado;
  }
}
