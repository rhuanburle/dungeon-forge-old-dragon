import 'package:dungeon_forge/services/urban/comercio.dart';
import 'package:dungeon_forge/utils/money_format.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

ItemDeMercado _item(String nome) =>
    itensDoMercado.firstWhere((i) => i.nome == nome);

void main() {
  test('moedas da maior para a menor', () {
    expect(formatarPc(0), '0 PC');
    expect(formatarPc(5), '5 PC');
    expect(formatarPc(10), '1 PP');
    expect(formatarPc(750), '7 PO e 5 PP');
    expect(formatarPc(123), '1 PO, 2 PP e 3 PC');
    expect(formatarPc(200000), '2.000 PO');
  });

  test('grupo da localidade gerada', () {
    expect(GrupoUrbano.doTipo('Aldeia'), GrupoUrbano.aldeia);
    expect(GrupoUrbano.doTipo('Cidade ou Metrópole'), GrupoUrbano.cidade);
    expect(GrupoUrbano.doTipo('Metrópole'), GrupoUrbano.metropole);
    expect(GrupoUrbano.doTipo('Ruína'), isNull);
  });

  test('cada tabela tem o número de linhas do livro', () {
    int conta(CategoriaDeMercado c) =>
        itensDoMercado.where((i) => i.categoria == c).length;
    expect(conta(CategoriaDeMercado.armas), 28);
    expect(conta(CategoriaDeMercado.armaduras), 7);
    expect(conta(CategoriaDeMercado.itensGerais), 35);
    expect(conta(CategoriaDeMercado.recipientes), 8);
    expect(conta(CategoriaDeMercado.montarias), 12);
  });

  test('disponibilidade muda o preço', () {
    expect(Disponibilidade.normal.aplicar(1000), 1000);
    expect(Disponibilidade.escasso.aplicar(1000), 2000);
    expect(Disponibilidade.abundante.aplicar(1000), 750);
    // ¾ de 5 PC é 3,75: arredonda para 4.
    expect(Disponibilidade.abundante.aplicar(5), 4);
    expect(Disponibilidade.abundante.aplicar(1), 1);
  });

  test('encomenda: dobro e 8 dias por salto, como nos exemplos', () {
    const assentamento = Mercado(grupo: GrupoUrbano.assentamento);
    expect(
      assentamento.precoDe(_item('Lanterna furta-fogo')),
      'encomenda, 4 PO e 8 dias (1 salto)',
    );
    const povoado = Mercado(grupo: GrupoUrbano.povoado);
    expect(
      povoado.precoDe(_item('Ferramentas de ladrão')),
      'encomenda, 50 PO e 24 dias (3 saltos)',
    );
    expect(povoado.precoDe(_item('Adaga')), '2 PO');
  });

  test('desabastecimento: tudo em dobro e teto um degrau abaixo', () {
    const m = Mercado(grupo: GrupoUrbano.vila, desabastecido: true);
    expect(m.rotuloDoTeto, 'Aldeia');
    expect(m.precoDe(_item('Adaga')), '4 PO');
    // Cimitarra é de vila: com o teto de aldeia, só por encomenda.
    expect(m.precoDe(_item('Cimitarra')), startsWith('encomenda, 30 PO'));
    expect(m.chanceDeMotim, isNull);
  });

  test('mais de 7 dias: o teto cai ao de um assentamento', () {
    const m = Mercado(
      grupo: GrupoUrbano.metropole,
      desabastecido: true,
      diasSemAbastecimento: 8,
    );
    expect(m.rotuloDoTeto, 'Assentamento');
    expect(m.chanceDeMotim, isNull);
  });

  test('motim só abaixo de um assentamento, de 1 a 4 em 1d6', () {
    Mercado assentamento(int dias) => Mercado(
      grupo: GrupoUrbano.assentamento,
      desabastecido: true,
      diasSemAbastecimento: dias,
    );
    expect(assentamento(0).rotuloDoTeto, 'abaixo de um Assentamento');
    expect(assentamento(0).chanceDeMotim, 1);
    expect(assentamento(7).chanceDeMotim, 2);
    expect(assentamento(20).chanceDeMotim, 3);
    expect(assentamento(31).chanceDeMotim, 4);
    // Abaixo do assentamento nada é vendido: até a vela é encomenda.
    expect(assentamento(0).precoDe(_item('Vela')), startsWith('encomenda'));

    final motim = testarMotim(assentamento(14), ScriptedDice([3]));
    expect(motim.houveMotim, isTrue);
    expect(motim.campos().first.value, '3 contra 1–3');
    final calmo = testarMotim(assentamento(0), ScriptedDice([2]));
    expect(calmo.houveMotim, isFalse);
    expect(
      () =>
          testarMotim(const Mercado(grupo: GrupoUrbano.vila), ScriptedDice([])),
      throwsStateError,
    );
  });

  test('lista: cabeçalho e uma ficha por categoria', () {
    const m = Mercado(
      grupo: GrupoUrbano.cidade,
      disponibilidade: Disponibilidade.abundante,
    );
    final todas = m.lista().fichas;
    expect(todas, hasLength(1 + CategoriaDeMercado.values.length));
    expect(todas.first.titulo, 'Mercado de cidade');
    final armaduras = m.lista(CategoriaDeMercado.armaduras).fichas.last;
    expect(armaduras.titulo, 'Armaduras, Tabela 2.2');
    final precos = Map.fromEntries(armaduras.campos());
    expect(precos['Cota de malha'], '45 PO');
    expect(precos.containsKey('Armadura completa'), isFalse);
    expect(precos['Encomenda, 8 dias (1 salto)'], 'armadura completa 4.000 PO');
    // Num assentamento as armas de vila vêm todas numa linha só.
    final armas = const Mercado(
      grupo: GrupoUrbano.assentamento,
    ).lista(CategoriaDeMercado.armas).fichas.last;
    final linhas = Map.fromEntries(armas.campos());
    expect(linhas.keys.first, 'Bordão ou cajado');
    expect(
      linhas['Encomenda, 24 dias (3 saltos)'],
      'cimitarra 30 PO, espada bastarda 30 PO, machado de batalha 32 PO e '
      'martelo de batalha 24 PO',
    );
  });
}
