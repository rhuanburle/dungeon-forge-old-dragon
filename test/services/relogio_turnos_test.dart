import 'package:dungeon_forge/services/relogio_turnos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Relógio de turnos (LB1 p.70-73)', () {
    test('teste de encontro a cada 2 turnos, 10 minutos por turno', () {
      final r = RelogioTurnos();
      final testes = [for (var i = 0; i < 6; i++) r.passar().teste];
      expect(testes, [false, true, false, true, false, true]);
      expect(r.tempo, '1h');
      expect(r.proximoTeste, 8);
      r.passar();
      expect(r.tempo, '1h10');
      expect(r.proximoTeste, 8);
    });

    test('tocha dura 1 hora, lamparina e lanterna furta-fogo 4 (p.70)', () {
      final r = RelogioTurnos()
        ..acender(FonteDeLuz.tocha)
        ..acender(FonteDeLuz.tocha)
        ..acender(FonteDeLuz.lamparina)
        ..acender(FonteDeLuz.lanternaFurtaFogo);
      final avisos = [
        for (var i = 0; i < 24; i++) r.passar(descanso: true).avisos,
      ];
      expect(avisos[4], isEmpty);
      expect(avisos[5], ['A tocha apaga.', 'A tocha apaga.']);
      expect(r.luzes, hasLength(0));
      expect(avisos[22], isEmpty);
      expect(avisos[23], [
        'A lamparina apaga.',
        'A lanterna furta-fogo apaga.',
      ]);
    });

    test('luz acesa ou barulho alto: 1-2 em 1d6 em vez de 1 (p.72)', () {
      final r = RelogioTurnos();
      expect(r.chance, '1 em 1d6');
      r.passar();
      var t = r.passar();
      expect(t.chanceMaior, isFalse);
      expect(
        [for (var d = 1; d <= 6; d++) t.errante(d)],
        [true, false, false, false, false, false],
      );

      r.acender(FonteDeLuz.tocha);
      expect(r.chance, '1-2 em 1d6');
      r.passar();
      t = r.passar();
      expect(t.chance, '1-2 em 1d6');
      expect(t.errante(2), isTrue);
      expect(t.errante(3), isFalse);

      r.apagar(0);
      expect(r.chanceMaior, isFalse);
      r.barulho = true;
      expect(r.chance, '1-2 em 1d6');
    });

    test('a luz que apaga no fim do turno ainda conta no teste dele', () {
      final r = RelogioTurnos()..acender(FonteDeLuz.tocha);
      final turnos = [for (var i = 0; i < 6; i++) r.passar()];
      expect(turnos[5].teste, isTrue);
      expect(turnos[5].avisos, contains('A tocha apaga.'));
      expect(turnos[5].chanceMaior, isTrue);
      expect(r.chanceMaior, isFalse);
    });

    test('1 turno de descanso a cada 5; sem ele, exaustão (p.73)', () {
      final r = RelogioTurnos();
      expect(r.turnoDoDescanso, 6);
      for (var i = 0; i < 4; i++) {
        expect(r.passar().avisos, isEmpty);
      }
      expect(r.situacao, contains('descanso depois de 1 turno'));
      expect(r.passar().avisos.single, startsWith('5 turnos sem descanso'));
      expect(r.situacao, 'hora de descansar');
      expect(r.turnoDoDescanso, 6);
      expect(r.exausto, isFalse);
      expect(r.passar().avisos.single, startsWith('O grupo está exausto'));
      expect(r.exausto, isTrue);
      expect(r.turnoDoDescanso, isNull);
      final descanso = r.passar(descanso: true);
      expect(descanso.avisos.single, contains('exaustão'));
      expect(descanso.rotulo, 'Turno 7, descanso');
      expect(r.exausto, isFalse);
      expect(r.turnoDoDescanso, 13);
      expect(r.situacao, contains('descanso depois de 5 turnos'));
    });

    test('o relógio volta igual do JSON', () {
      final r = RelogioTurnos()
        ..acender(FonteDeLuz.tocha)
        ..acender(FonteDeLuz.lamparina)
        ..barulho = true;
      r
        ..passar()
        ..passar()
        ..passar();
      final volta = RelogioTurnos.fromJson(r.toJson());
      expect(volta.toJson(), r.toJson());
      expect([for (final l in volta.luzes) l.restam], [3, 21]);
      expect(volta.barulho, isTrue);
    });

    test('relógio gravado antes das várias luzes e do "Barulho alto"', () {
      final antigo = {'turno': 4, 'semDescanso': 4, 'tocha': 2, 'lanterna': 20};
      final r = RelogioTurnos.daSessao(antigo, luzOuBarulho: true);
      expect(
        [for (final l in r.luzes) l.fonte],
        [FonteDeLuz.tocha, FonteDeLuz.lanternaFurtaFogo],
      );
      expect([for (final l in r.luzes) l.restam], [2, 20]);
      // A caixa antiga marcada mantém a chance de 1-2.
      expect(r.barulho, isTrue);
      expect(RelogioTurnos.daSessao(null).turno, 0);
      // Com o barulho já no relógio, a caixa antiga não manda mais.
      final novo = (RelogioTurnos()..barulho = false).toJson();
      expect(RelogioTurnos.daSessao(novo, luzOuBarulho: true).barulho, isFalse);
    });

    test('desfazer volta o relógio ao estado anterior', () {
      final r = RelogioTurnos()..acender(FonteDeLuz.tocha);
      final pilha = PilhaDesfazer<RelogioTurnos>()..guardar(r.copia());
      r.passar();
      expect(r.turno, 1);
      final antes = pilha.voltar()!;
      expect(antes.turno, 0);
      expect(antes.luzes.single.restam, 6);
      expect(pilha.vazia, isTrue);
      for (var i = 0; i < 40; i++) {
        pilha.guardar(RelogioTurnos()..turno = i);
      }
      var n = 0;
      while (pilha.voltar() != null) {
        n++;
      }
      expect(n, PilhaDesfazer.limite);
    });
  });
}
