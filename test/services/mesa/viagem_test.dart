// Pano de fundo de viagem (LB2 Tabela 9.16, p.142) e fuga e perseguição
// (LB2 Tabela 6.16, p.85-86).

import 'package:dungeon_forge/services/mesa/viagem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

void main() {
  test('9.16: faixas 1-4, 5-7, 8-9 e 10 do 1d10', () {
    const o = OcasiaoDaViagem.rios;
    expect(o.doDado(4), 'Muitas carcaças de peixes');
    expect(o.doDado(5), 'Restos de madeira flutuando');
    expect(o.doDado(9), 'Uma ilha que não está no mapa');
    expect(o.doDado(10), 'Navio à deriva sem tripulação');
    expect(
      const PanoDeFundo(OcasiaoDaViagem.guerra, 10).titulo,
      'Patrulha bloqueando a estrada',
    );
  });

  group('Tabela 6.16', () {
    test('linhas do perseguidor e colunas do fugitivo', () {
      expect(chanceDeFuga(perseguidor: 3, fugitivo: 3), 3);
      expect(chanceDeFuga(perseguidor: 3, fugitivo: 20), 4);
      expect(chanceDeFuga(perseguidor: 9, fugitivo: 6), 3);
      expect(chanceDeFuga(perseguidor: 9, fugitivo: 12), 4);
      expect(chanceDeFuga(perseguidor: 12, fugitivo: 9), 2);
      expect(chanceDeFuga(perseguidor: 20, fugitivo: 20), 3);
      expect(chanceDeFuga(perseguidor: 20, fugitivo: 9), 2);
    });

    test('exemplo do livro: 1-4 entre as árvores vira 1-5', () {
      expect(chanceDeFuga(perseguidor: 9, fugitivo: 12, modificadores: 1), 5);
    });
  });

  group('Perseguição rodada a rodada', () {
    test('teste de fuga bem-sucedido acaba em fuga', () {
      final p = Perseguicao(dados: ScriptedDice([3]));
      final r = p.rodada();
      expect(r.desfecho, DesfechoDaRodada.fuga);
      expect(p.acabou, isTrue);
      expect(p.depois, contains('1 rodada'));
    });

    test('mais rápidos alcançam com 1-3 em 1d6', () {
      final p = Perseguicao(
        dados: ScriptedDice([6, 2]),
        perseguidor: 12,
        fugitivo: 9,
      );
      expect(p.rodada().desfecho, DesfechoDaRodada.alcancados);
      expect(p.depois, isNull);
    });

    test('moral falho faz os perseguidores desistirem', () {
      final p = Perseguicao(dados: ScriptedDice([6, 9]), moral: 8);
      final r = p.rodada();
      expect(r.desfecho, DesfechoDaRodada.fuga);
      expect(r.dadoDoMoral, 9);
    });

    test('sem moral nem mais rápidos, continua; a seguinte numera 2', () {
      final p = Perseguicao(dados: ScriptedDice([5, 1]));
      expect(p.rodada().desfecho, DesfechoDaRodada.continua);
      expect(p.acabou, isFalse);
      final r = p.rodada();
      expect(r.numero, 2);
      expect(p.depois, contains('2 rodadas'));
    });

    test('distração com 1-3 em 1d6 encerra antes do teste', () {
      final d = ScriptedDice([2]);
      final p = Perseguicao(dados: d);
      final r = p.rodada(distracao: true);
      expect(r.desfecho, DesfechoDaRodada.fuga);
      expect(r.dadoDaFuga, isNull);
      expect(d.remaining, 0);
    });

    test('chance 6 é fuga certa, sem dado', () {
      final d = ScriptedDice([]);
      final p = Perseguicao(
        dados: d,
        perseguidor: 3,
        fugitivo: 20,
        modificadores: 2,
      );
      expect(p.chance, 6);
      expect(p.rodada().desfecho, DesfechoDaRodada.fuga);
      expect(p.rodadas.single.campos().first.key, contains('fuga certa'));
    });

    test('depois de acabar, a rodada seguinte recomeça', () {
      final p = Perseguicao(dados: ScriptedDice([1, 1]));
      p.rodada();
      final r = p.rodada();
      expect(r.numero, 1);
      expect(p.rodadas, hasLength(1));
    });
  });

  test('na calmaria a trirreme anda só pelos remos, o MV menor', () {
    const dia = DiaNaAgua(
      numero: 1,
      embarcacao: Embarcacao.trirreme,
      mv: 54,
      aguas: Aguas.mar,
      dadoDoVento: 2,
    );
    expect(dia.vento, Vento.calmaria);
    expect(dia.hex, 27);
  });
}
