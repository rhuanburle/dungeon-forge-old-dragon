// services/urban/comercio.dart
//
// Comércio por grupo urbano: Tabelas 2.2 a 2.4, disponibilidade,
// indisponibilidade e desabastecimento (Guia de Campanha Urbana pp. 22–26).

import 'dart:math';

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import '../../utils/money_format.dart';

/// Escala urbana, do menor ao maior (p. 26).
enum GrupoUrbano {
  assentamento('Assentamento'),
  povoado('Povoado'),
  aldeia('Aldeia'),
  vila('Vila'),
  cidade('Cidade'),
  metropole('Metrópole');

  const GrupoUrbano(this.rotulo);
  final String rotulo;

  /// Grupo do tipo de uma localidade gerada. "Cidade ou Metrópole" fica
  /// Cidade, o teto menor; o Mestre sobe se quiser.
  static GrupoUrbano? doTipo(String tipo) {
    for (final g in values) {
      if (tipo.startsWith(g.rotulo)) return g;
    }
    return null;
  }
}

/// Partes das Tabelas 2.2 a 2.4.
enum CategoriaDeMercado {
  armas('Armas', 'Tabela 2.2', 23),
  armaduras('Armaduras', 'Tabela 2.2', 23),
  itensGerais('Itens gerais', 'Tabela 2.3', 24),
  recipientes('Recipientes e vasilhames', 'Tabela 2.4', 25),
  montarias('Montarias, transporte e carga', 'Tabela 2.4', 25);

  const CategoriaDeMercado(this.rotulo, this.tabela, this.pagina);
  final String rotulo;
  final String tabela;
  final int pagina;
}

/// Uma linha das tabelas: o item aparece a partir de [desde] e custa o
/// mesmo em todos os grupos em que aparece.
class ItemDeMercado {
  final String nome;
  final CategoriaDeMercado categoria;
  final GrupoUrbano desde;

  /// Preço de tabela em peças de cobre.
  final int pc;

  const ItemDeMercado(this.nome, this.categoria, this.desde, this.pc);
}

const _a = CategoriaDeMercado.armas;
const _d = CategoriaDeMercado.armaduras;
const _g = CategoriaDeMercado.itensGerais;
const _r = CategoriaDeMercado.recipientes;
const _m = CategoriaDeMercado.montarias;
const _as = GrupoUrbano.assentamento;
const _po = GrupoUrbano.povoado;
const _al = GrupoUrbano.aldeia;
const _vi = GrupoUrbano.vila;
const _ci = GrupoUrbano.cidade;
const _me = GrupoUrbano.metropole;

/// Tabelas 2.2 a 2.4 na ordem do livro. Munições vêm com a arma que as usa
/// ("itens casados", p. 22).
const itensDoMercado = <ItemDeMercado>[
  ItemDeMercado('Adaga', _a, _po, 200),
  ItemDeMercado('Alabarda', _a, _al, 800),
  ItemDeMercado('Arco curto', _a, _ci, 2500),
  ItemDeMercado('Arco longo', _a, _ci, 6000),
  ItemDeMercado('Flecha de caça (arco)', _a, _ci, 10),
  ItemDeMercado('Flecha de guerra (arco)', _a, _ci, 100),
  ItemDeMercado('Azagaia', _a, _ci, 100),
  ItemDeMercado('Besta de mão', _a, _ci, 3000),
  ItemDeMercado('Virote pequeno (besta de mão)', _a, _ci, 20),
  ItemDeMercado('Besta', _a, _ci, 5000),
  ItemDeMercado('Virote (besta)', _a, _ci, 40),
  ItemDeMercado('Bordão ou cajado', _a, _as, 10),
  ItemDeMercado('Cimitarra', _a, _vi, 1500),
  ItemDeMercado('Espada bastarda', _a, _vi, 1500),
  ItemDeMercado('Espada curta', _a, _al, 600),
  ItemDeMercado('Espada longa', _a, _al, 1000),
  ItemDeMercado('Funda', _a, _as, 50),
  ItemDeMercado('Lança', _a, _po, 400),
  ItemDeMercado('Lança montada', _a, _po, 500),
  ItemDeMercado('Maça', _a, _po, 600),
  ItemDeMercado('Machado', _a, _po, 600),
  ItemDeMercado('Machado de batalha', _a, _vi, 1600),
  ItemDeMercado('Mangual', _a, _al, 1000),
  ItemDeMercado('Martelo', _a, _al, 600),
  ItemDeMercado('Martelo de batalha', _a, _vi, 1200),
  ItemDeMercado('Montante', _a, _ci, 1600),
  ItemDeMercado('Pique', _a, _al, 800),
  ItemDeMercado('Porrete ou clava', _a, _as, 50),
  ItemDeMercado('Armadura acolchoada', _d, _po, 500),
  ItemDeMercado('Armadura de couro', _d, _vi, 2000),
  ItemDeMercado('Armadura de couro batido', _d, _ci, 3000),
  ItemDeMercado('Cota de malha', _d, _ci, 6000),
  ItemDeMercado('Armadura de placas', _d, _ci, 30000),
  ItemDeMercado('Armadura completa', _d, _me, 200000),
  ItemDeMercado('Escudo', _d, _al, 800),
  ItemDeMercado('Algema', _g, _vi, 1200),
  ItemDeMercado('Água benta', _g, _ci, 2500),
  ItemDeMercado('Apito', _g, _as, 100),
  ItemDeMercado('Arpéu', _g, _po, 200),
  ItemDeMercado('Cadeado', _g, _vi, 1200),
  ItemDeMercado('Coberta de inverno', _g, _as, 100),
  ItemDeMercado('Corda de cânhamo', _g, _as, 100),
  ItemDeMercado('Corrente', _g, _po, 500),
  ItemDeMercado('Escada', _g, _as, 100),
  ItemDeMercado('Espelho', _g, _al, 700),
  ItemDeMercado('Ferramentas de ladrão', _g, _ci, 2500),
  ItemDeMercado('Cravos ou ganchos', _g, _as, 100),
  ItemDeMercado('Giz', _g, _po, 200),
  ItemDeMercado('Grimório', _g, _ci, 2500),
  ItemDeMercado('Lamparina', _g, _as, 100),
  ItemDeMercado('Lanterna furta-fogo', _g, _po, 200),
  ItemDeMercado('Martelo', _g, _as, 50),
  ItemDeMercado('Manto', _g, _as, 50),
  ItemDeMercado('Óleo', _g, _as, 50),
  ItemDeMercado('Pá ou picareta', _g, _as, 50),
  ItemDeMercado('Pé de cabra', _g, _as, 100),
  ItemDeMercado('Pederneira', _g, _as, 5),
  ItemDeMercado('Pena e tinta', _g, _al, 800),
  ItemDeMercado('Pergaminho', _g, _as, 50),
  ItemDeMercado('Ração de viagem', _g, _as, 100),
  ItemDeMercado('Rede', _g, _po, 200),
  ItemDeMercado('Saco de dormir', _g, _as, 50),
  ItemDeMercado('Símbolo divino', _g, _as, 100),
  ItemDeMercado('Tenda pequena', _g, _al, 1000),
  ItemDeMercado('Tocha', _g, _as, 100),
  ItemDeMercado('Traje de exploração', _g, _po, 300),
  ItemDeMercado('Traje nobre', _g, _vi, 2000),
  ItemDeMercado('Traje de inverno', _g, _po, 500),
  ItemDeMercado('Vara de exploração', _g, _as, 10),
  ItemDeMercado('Vela', _g, _as, 10),
  ItemDeMercado('Algibeira', _r, _as, 1),
  ItemDeMercado('Aljava', _r, _as, 100),
  ItemDeMercado('Barril ou caixa pequena', _r, _po, 200),
  ItemDeMercado('Barril ou caixa grande', _r, _po, 500),
  ItemDeMercado('Mochila', _r, _po, 200),
  ItemDeMercado('Odre', _r, _as, 50),
  ItemDeMercado('Porta-mapas', _r, _as, 100),
  ItemDeMercado('Saco de estopa', _r, _as, 5),
  ItemDeMercado('Cavalo de guerra', _m, _ci, 25000),
  ItemDeMercado('Cavalo de montaria', _m, _ci, 7500),
  ItemDeMercado('Cavalo de tração', _m, _ci, 12000),
  ItemDeMercado('Jumento ou mula', _m, _ci, 3000),
  ItemDeMercado('Pônei', _m, _ci, 4000),
  ItemDeMercado('Pônei de guerra', _m, _ci, 8000),
  ItemDeMercado('Alforje', _m, _as, 100),
  ItemDeMercado('Armadura leve de montaria', _m, _ci, 15000),
  ItemDeMercado('Armadura pesada de montaria', _m, _ci, 50000),
  ItemDeMercado('Carroça', _m, _ci, 40000),
  ItemDeMercado('Carruagem', _m, _me, 150000),
  ItemDeMercado('Selas e arreios', _m, _ci, 1000),
];

/// Disponibilidade de um item, de uma categoria ou da economia (p. 25).
enum Disponibilidade {
  normal('Normal', 'preço de tabela', 1, 1),
  escasso('Escasso', 'o dobro da tabela', 2, 1),
  abundante('Abundante', '¾ da tabela', 3, 4);

  const Disponibilidade(this.rotulo, this.efeito, this._vezes, this._por);
  final String rotulo;
  final String efeito;
  final int _vezes;
  final int _por;

  /// Preço em PC, arredondado para a moeda de cobre mais próxima.
  int aplicar(int pc) => max(1, (pc * _vezes * 2 + _por) ~/ (2 * _por));
}

/// Dias de ida e volta por salto na escala urbana (p. 26).
const diasPorSalto = 8;

/// O mercado de um grupo urbano.
class Mercado {
  final GrupoUrbano grupo;
  final Disponibilidade disponibilidade;
  final bool desabastecido;

  /// Dias desde que o desabastecimento começou (só vale se [desabastecido]).
  final int diasSemAbastecimento;

  const Mercado({
    required this.grupo,
    this.disponibilidade = Disponibilidade.normal,
    this.desabastecido = false,
    this.diasSemAbastecimento = 0,
  });

  /// Degrau do Teto de Preços na escala, de 0 (Assentamento) a 5
  /// (Metrópole); -1 quando o desabastecimento o põe abaixo de um
  /// Assentamento (p. 26).
  int get teto {
    if (!desabastecido) return grupo.index;
    final menor = grupo.index - 1;
    // Mais de 7 dias: o teto cai ao de um Assentamento.
    return diasSemAbastecimento > 7 ? min(menor, 0) : menor;
  }

  String get rotuloDoTeto =>
      teto < 0 ? 'abaixo de um Assentamento' : GrupoUrbano.values[teto].rotulo;

  /// Desabastecido, tudo é escasso (p. 26).
  Disponibilidade get efetiva =>
      desabastecido ? Disponibilidade.escasso : disponibilidade;

  /// Chance de motim em 1d6: 1, mais um por semana, até 4 (p. 26). Nula
  /// quando o teto não caiu abaixo de um Assentamento.
  int? get chanceDeMotim =>
      teto < 0 ? min(1 + diasSemAbastecimento ~/ 7, 4) : null;

  bool temALaVenda(ItemDeMercado item) => item.desde.index <= teto;

  /// Saltos na escala até o grupo que vende o item; 0 se há aqui.
  int saltos(ItemDeMercado item) => max(0, item.desde.index - teto);

  /// Preço e prazo do item neste mercado.
  String precoDe(ItemDeMercado item) {
    if (temALaVenda(item)) return formatarPc(efetiva.aplicar(item.pc));
    final s = saltos(item);
    return 'encomenda, ${formatarPc(item.pc * 2)} e '
        '${s * diasPorSalto} dias ($s ${s == 1 ? 'salto' : 'saltos'})';
  }

  ListaDePrecos lista([CategoriaDeMercado? categoria]) => ListaDePrecos(
    this,
    categoria == null ? CategoriaDeMercado.values : [categoria],
  );
}

/// Preços de um mercado, com uma ficha de cabeçalho e uma por categoria.
class ListaDePrecos {
  final Mercado mercado;
  final List<CategoriaDeMercado> categorias;

  const ListaDePrecos(this.mercado, this.categorias);

  List<Ficha> get fichas => [
    _CabecalhoDoMercado(mercado),
    for (final c in categorias) _PrecosDaCategoria(mercado, c),
  ];
}

class _CabecalhoDoMercado implements Ficha {
  final Mercado m;
  const _CabecalhoDoMercado(this.m);

  @override
  String get titulo => 'Mercado de ${m.grupo.rotulo.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      'Teto de preços',
      m.desabastecido
          ? '${m.rotuloDoTeto}, pelo desabastecimento'
                '${m.diasSemAbastecimento > 7 ? ' de mais de 7 dias' : ''}'
          : m.rotuloDoTeto,
    ),
    MapEntry(
      'Disponibilidade',
      m.desabastecido
          ? 'Escasso, tudo custa o dobro'
          : '${m.efetiva.rotulo}, ${m.efetiva.efeito}',
    ),
    if (m.chanceDeMotim case final c?)
      MapEntry('Motim', '$c em 1d6 (${c == 1 ? '1' : '1–$c'})'),
    const MapEntry(
      'Sem o item aqui',
      'Encomende pelo dobro e espere $diasPorSalto dias por salto na escala, '
          'ida e volta. Se alguém no lugar puder vender, a compra forçada '
          'custa o mesmo dobro e sai na hora.',
    ),
  ];
}

class _PrecosDaCategoria implements Ficha {
  final Mercado m;
  final CategoriaDeMercado c;
  const _PrecosDaCategoria(this.m, this.c);

  @override
  String get titulo => '${c.rotulo}, ${c.tabela}';

  /// O que há aqui, um por linha; o que só vem por encomenda, numa linha
  /// por prazo, para a lista não ficar comprida.
  @override
  List<MapEntry<String, String>> campos() {
    final daCategoria = itensDoMercado.where((i) => i.categoria == c);
    final porSaltos = <int, List<ItemDeMercado>>{};
    for (final i in daCategoria) {
      if (!m.temALaVenda(i)) (porSaltos[m.saltos(i)] ??= []).add(i);
    }
    final saltos = porSaltos.keys.toList()..sort();
    return [
      for (final i in daCategoria)
        if (m.temALaVenda(i)) MapEntry(i.nome, m.precoDe(i)),
      for (final s in saltos)
        MapEntry(
          'Encomenda, ${s * diasPorSalto} dias '
          '($s ${s == 1 ? 'salto' : 'saltos'})',
          _juntar([
            for (final i in porSaltos[s]!)
              '${i.nome.toLowerCase()} ${formatarPc(i.pc * 2)}',
          ]),
        ),
    ];
  }
}

String _juntar(List<String> partes) => partes.length <= 1
    ? partes.join()
    : '${partes.sublist(0, partes.length - 1).join(', ')} e ${partes.last}';

/// Teste de motim de um mercado desabastecido (p. 26).
class TesteDeMotim implements Ficha {
  final int chance;
  final int dado;

  const TesteDeMotim(this.chance, this.dado);

  bool get houveMotim => dado <= chance;

  @override
  String get titulo => houveMotim ? 'Motim!' : 'Sem motim, por ora';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Chance, 1d6', '$dado contra ${chance == 1 ? '1' : '1–$chance'}'),
    MapEntry(
      'O que fazer',
      houveMotim
          ? 'O povo se revolta pela falta de comida e de mercadorias.'
          : 'Teste de novo na semana que vem; a chance sobe um ponto.',
    ),
  ];
}

TesteDeMotim testarMotim(Mercado m, DiceRoller dados) {
  final chance = m.chanceDeMotim;
  if (chance == null) {
    throw StateError('Só há motim com o teto abaixo de um Assentamento.');
  }
  return TesteDeMotim(chance, dados.rollDice(1, 6));
}
