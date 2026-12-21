import 'package:dungeon_forge/services/urban/taverna.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(Object f) =>
    Map.fromEntries((f as dynamic).campos() as List<MapEntry<String, String>>);

void main() {
  test('pratos do dia: 6 na rústica, 8 na padrão, 6 na de luxo', () {
    expect(cardapioDoDia(CategoriaDeTaverna.rustica), hasLength(6));
    expect(cardapioDoDia(CategoriaDeTaverna.padrao), hasLength(8));
    expect(cardapioDoDia(CategoriaDeTaverna.luxo), hasLength(6));
  });

  test('rústica: um prato do dia, as bebidas e o tabaco', () {
    final dados = ScriptedDice([4]);
    final salao = GeradorDeTaverna(
      dados,
    ).salao(tipo: TipoDeTaverna.taverna, categoria: CategoriaDeTaverna.rustica);
    expect(dados.calls, ['1d6']);
    expect(salao.titulo, 'Taverna rústica');
    final c = _campos(salao);
    expect(c['Prato do dia, 1d6: 4'], 'ensopado de vegetais 8 PC');
    expect(c['Bebida'], 'aguardente 1 PC e cerveja 5 PC');
    expect(c['Tabaco'], 'fumo para mascar 1 PC e fumo para cachimbo 2 PC');
  });

  test('luxo: 1d3+1 pratos sem repetir e a sobremesa', () {
    // 1d3 = 2 → 3 pratos; o segundo 5 repete e é rolado de novo.
    final dados = ScriptedDice([2, 5, 5, 1, 6]);
    final salao = GeradorDeTaverna(
      dados,
    ).salao(tipo: TipoDeTaverna.taverna, categoria: CategoriaDeTaverna.luxo);
    expect(dados.remaining, 0);
    expect(
      _campos(salao)['Cardápio, 1d3+1: 3; 1d6: 5, 1 e 6'],
      'ensopado de carne 10 PO, pão, queijo e frutas frescas 1 PO, '
      'carne ou ave assada 10 PO e de sobremesa frutas, geleias e mel 3 PO',
    );
  });

  test('bordel cobra o dobro', () {
    final salao = GeradorDeTaverna(
      ScriptedDice([1]),
    ).salao(tipo: TipoDeTaverna.bordel, categoria: CategoriaDeTaverna.padrao);
    final c = _campos(salao);
    expect(c['Bebida'], startsWith('aguardente 4 PC, cerveja 2 PP'));
    expect(
      c['Prato do dia, 1d8: 1'],
      'pão, queijo e frutas frescas 1 PP e 6 PC',
    );
    expect(c.containsKey('Funciona'), isTrue);
  });

  test('hospedagem: chance em 1d6 e as vagas', () {
    // Baia 3 em 1d6: 2 → 1d4 = 3; chão: 5, lotado; compartilhado: 1 → 1d4
    // = 1; privado 2 em 1d6: 3, lotado.
    final dados = ScriptedDice([2, 3, 5, 1, 1, 3]);
    final h = GeradorDeTaverna(dados).hospedagem(CategoriaDeTaverna.padrao);
    expect(dados.calls, ['1d6', '1d4', '1d6', '1d6', '1d4', '1d6']);
    final c = _campos(h);
    expect(c['Baia no estábulo, 5 PC'], '3 em 1d6: 2, 3 vagas (1d4)');
    expect(c['Chão do salão principal, 1 PP'], '3 em 1d6: 5, lotado');
    expect(c['Quarto compartilhado, 1 PO'], '3 em 1d6: 1, 1 vaga (1d4)');
    expect(c['Quarto privado, 5 PO'], '2 em 1d6: 3, lotado');
    expect(c['Amenidades'], 'banho coletivo 1 PO e banho privativo 2 PO');
  });

  test('estalagem de luxo só tem quarto privado', () {
    final h = GeradorDeTaverna(
      ScriptedDice([4, 7]),
    ).hospedagem(CategoriaDeTaverna.luxo);
    expect(h.vagas, hasLength(1));
    expect(_campos(h)['Quarto privado, 15 PO'], '4 em 1d6: 4, 7 vagas (2d6)');
  });

  test('abrir junta o que o tipo de casa oferece', () {
    final g = GeradorDeTaverna(DiceRoller.withSeed(3));
    List<String> titulos(TipoDeTaverna t) => g
        .abrir(tipo: t, categoria: CategoriaDeTaverna.padrao)
        .map((f) => f.titulo)
        .toList();
    expect(titulos(TipoDeTaverna.taverna), ['Taverna padrão']);
    expect(titulos(TipoDeTaverna.estalagem), [
      'Estalagem padrão',
      'Hospedagem',
    ]);
    expect(titulos(TipoDeTaverna.bordel), ['Bordel padrão', 'Informação']);
    expect(titulos(TipoDeTaverna.tabula), ['Tábula padrão', 'Apostas']);
  });

  test('bordel: preços da Tabela 2.8 e 2d12+2 horas', () {
    final info = GeradorDeTaverna(ScriptedDice([1, 13])).abrir(
      tipo: TipoDeTaverna.bordel,
      categoria: CategoriaDeTaverna.rustica,
    )[1];
    final c = _campos(info);
    expect(c['Rumor'], '350 PO');
    expect(c['Pista para sussurro'], 'não se vende nesta categoria');
    expect(c.keys, contains('Espalhar, 2d12+2: 15'));
  });

  test('rinha entre dois: o d6 mais alto é o favorito', () {
    // Coluna 2; 4 e de novo 4 (repete), depois 6.
    final r = GeradorDeTaverna(ScriptedDice([2, 4, 4, 6])).rinha();
    expect(r.tipo, TipoDeRinha.armados);
    expect(r.titulo, 'Godofredo, Ventre de Ferro contra Selena, Mão de Cotoco');
    expect(
      _campos(r)['Apostas'],
      'Em Selena, Mão de Cotoco, o favorito, paga 1,5 para 1; em '
      'Godofredo, Ventre de Ferro, o azarão, 3 para 1.',
    );
  });

  test('lutador contra animal: quantos o animal enfrenta, sem empatar', () {
    // Coluna 3; javali (5) contra três; o 5 dos lutadores é rolado de novo.
    final dados = ScriptedDice([3, 5, 1, 5, 2, 6]);
    final r = GeradorDeTaverna(dados).rinha();
    expect(dados.remaining, 0);
    expect(r.um.map((l) => l.$2), [1, 2, 6]);
    expect(r.outro.single.$1.nome, 'Javali');
    expect(r.titulo, startsWith('Kaelthir, o Sem Dente, Drogvar'));
    // O 6 de Selena passa o 5 do javali: os lutadores são os favoritos.
    expect(identical(r.favorito, r.um), isTrue);
  });

  test('rinhas sorteadas nunca repetem lutador', () {
    final g = GeradorDeTaverna(DiceRoller.withSeed(11));
    for (var i = 0; i < 200; i++) {
      final r = g.rinha();
      final nomes = [...r.um, ...r.outro].map((l) => l.$1).toList();
      expect(nomes.toSet(), hasLength(nomes.length));
    }
  });
}
