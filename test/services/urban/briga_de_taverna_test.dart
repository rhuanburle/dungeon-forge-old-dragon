import 'package:dungeon_forge/services/urban/briga_de_taverna.dart';
import 'package:dungeon_forge/services/urban/urban_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';
import 'dados_fixos.dart';

Map<String, String> _campos(dynamic f) =>
    Map.fromEntries(f.campos() as List<MapEntry<String, String>>);

void main() {
  test('alguns brigões: CA e chance de nocaute (Urbana p. 76)', () {
    expect(Brigao.arruaceiros.ca, 10);
    expect(Brigao.estudantes.ca, 11);
    expect(Brigao.marinheiros.nocaute, 2);
    expect(Brigao.corpulentos.ca, 11);
    expect(Brigao.exAventureiros.ca, 12);
    expect(Brigao.poderoso.ca, 14);
    expect(Brigao.poderoso.nocaute, 3);
  });

  test('a multidão é um inimigo só, com a média dos brigões (p. 74)', () {
    // 2 arruaceiros (CA 10, 1) + 1 aventureiro poderoso (CA 14, 3):
    // CA 34/3 = 11,3 → 11; nocaute 5/3 = 1,7 → 2. Guarda: 1d3 2 → 3
    // soldados em 2d6 5 +1 = 6 rodadas (p. 76).
    final dados = ScriptedDice([2, 5]);
    final m = GeradorDeBriga(
      dados,
    ).comecar({Brigao.arruaceiros: 2, Brigao.poderoso: 1});
    expect(dados.calls, ['1d3', '2d6']);
    expect(m.brigoes, 3);
    expect(m.ca, 11);
    expect(m.nocaute, 2);
    expect(m.titulo, 'A briga começa: 3 brigões');
    final c = _campos(m);
    expect(c['Multidão'], contains('CA 11'));
    expect(c['Multidão'], contains('nocaute 1–2 em 1d6'));
    expect(c['A guarda, 1d3+1 e 2d6+1'], contains('3 soldados'));
    expect(c['A guarda, 1d3+1 e 2d6+1'], contains('6 rodadas'));
  });

  test('sem brigões escolhidos, a multidão é de arruaceiros', () {
    final m = GeradorDeBriga(ScriptedDice([1, 2])).comecar({});
    expect(m.ca, 10);
    expect(m.nocaute, 1);
  });

  test('nocaute: 1 em 1d6, ou o modificador de Força se for maior (p. 75)', () {
    expect(chanceDeNocaute(), 1);
    expect(chanceDeNocaute(forca: -1), 1);
    expect(chanceDeNocaute(forca: 2), 2);
    expect(chanceDeNocaute(forca: 2, armaImprovisada: true), 3);
    expect(
      chanceDeNocaute(forca: 1, armaImprovisada: true, improvisouAntes: true),
      3,
    );
    final caiu = GeradorDeBriga(ScriptedDice([2])).golpe(forca: 2);
    expect(caiu.nocaute, isTrue);
    expect(caiu.titulo, 'Nocaute! A briga acabou');
    expect(_campos(caiu).keys, contains('Nocaute, 1–2 em 1d6: 2'));
    final pe = GeradorDeBriga(ScriptedDice([3])).golpe(forca: 2);
    expect(pe.nocaute, isFalse);
  });

  test('fim da briga: olho roxo 1d4+1 dias e um rumor confirmado', () {
    final dados = DadosFixos([3]);
    final rumor = UrbanService(roller: DadosFixos([3])).gerarRumorConfirmado();
    final f = GeradorDeBriga(dados).terminar(rumor);
    expect(f.diasDeOlhoRoxo, 4);
    final c = _campos(f);
    expect(c['Olho roxo, 1d4+1'], contains('4 dias'));
    expect(c['Vencedores'], contains('30 dias'));
    expect(c['Perdedores'], contains('pagam'));
    expect(rumor.dadoVeracidade, isNull);
    expect(_campos(rumor)['Verdadeiro ou falso'], contains('Verdadeiro'));
  });

  test('arma sacada: 2d4+1 guardas em até 2d6 rodadas (p. 76)', () {
    final dados = ScriptedDice([5, 8]);
    final a = GeradorDeBriga(dados).armasSacadas();
    expect(dados.calls, ['2d4', '2d6']);
    expect(a.guardas, 6);
    expect(a.rodadas, 8);
    expect(_campos(a).values.first, contains('6 guardas'));
  });
}
