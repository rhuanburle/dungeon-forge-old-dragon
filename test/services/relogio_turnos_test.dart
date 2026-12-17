import 'package:dungeon_forge/services/relogio_turnos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Relógio de turnos (LB1 p.72-73)', () {
    test('teste de encontro a cada 2 turnos, 10 minutos por turno', () {
      final r = RelogioTurnos();
      final testes = [
        for (var i = 0; i < 6; i++) (r..passar()).testeDeEncontro,
      ];
      expect(testes, [false, true, false, true, false, true]);
      expect(r.tempo, '1h');
      r.passar();
      expect(r.tempo, '1h10');
    });

    test('tocha dura 6 turnos e lanterna 24 (p.72)', () {
      final r = RelogioTurnos()
        ..acenderTocha()
        ..acenderLanterna();
      final avisos = [for (var i = 0; i < 24; i++) r.passar(descanso: true)];
      expect(avisos[4], isNot(contains('A tocha apaga.')));
      expect(avisos[5], contains('A tocha apaga.'));
      expect(r.tocha, isNull);
      expect(avisos[22], isNot(contains('A lanterna apaga.')));
      expect(avisos[23], contains('A lanterna apaga.'));
      expect(r.lanterna, isNull);
    });

    test('1 turno de descanso a cada 5; sem ele, exaustão (p.72-73)', () {
      final r = RelogioTurnos();
      for (var i = 0; i < 4; i++) {
        expect(r.passar(), isEmpty);
      }
      expect(r.situacao, contains('descanso depois de 1 turno'));
      expect(r.passar().single, startsWith('5 turnos sem descanso'));
      expect(r.situacao, 'hora de descansar');
      expect(r.exausto, isFalse);
      expect(r.passar().single, startsWith('O grupo está exausto'));
      expect(r.exausto, isTrue);
      expect(r.passar(descanso: true).single, contains('exaustão'));
      expect(r.exausto, isFalse);
      expect(r.situacao, contains('descanso depois de 5 turnos'));
    });

    test('o relógio volta igual do JSON', () {
      final r = RelogioTurnos()..acenderTocha();
      r
        ..passar()
        ..passar()
        ..passar();
      final volta = RelogioTurnos.fromJson(r.toJson());
      expect(volta.toJson(), r.toJson());
      expect(volta.tocha, 3);
    });
  });
}
