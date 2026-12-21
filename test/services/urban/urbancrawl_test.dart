import 'package:dungeon_forge/models/ficha.dart';
import 'package:dungeon_forge/services/urban/urban_enums.dart';
import 'package:dungeon_forge/services/urban/urbancrawl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

Map<String, String> _campos(Ficha f) => Map.fromEntries(f.campos());

class _Evento implements Ficha {
  final StatusDistrito status;
  _Evento(this.status);
  @override
  String get titulo => 'Evento no Status ${status.valor}';
  @override
  List<MapEntry<String, String>> campos() => const [];
}

class _Galeria implements Ficha {
  @override
  String get titulo => 'Galeria';
  @override
  List<MapEntry<String, String>> campos() => const [];
}

Urbancrawl _crawl(List<int> dados) => Urbancrawl(
  dados: ScriptedDice(dados),
  evento: _Evento.new,
  galeria: _Galeria.new,
);

void main() {
  test('chance de evento pelo menor Status do trajeto (Urbana p. 101)', () {
    expect(chanceDeEventoNoTrajeto(5), 1);
    expect(chanceDeEventoNoTrajeto(3), 3);
    expect(chanceDeEventoNoTrajeto(1), 5);
  });

  test('o exemplo da p. 101: Status 3, 2 e 4, 1d6 3 dá evento', () {
    final c = _crawl([3]);
    final fs = c.trajeto(status: [3, 2, 4], hexagonos: 3);
    expect(fs, hasLength(2));
    expect(fs.last.titulo, 'Evento no Status 2');
    final t = _campos(fs.first);
    expect(t['Evento, 1–4 em 1d6: 3'], contains('Status 2'));
    expect(t['Tempo'], contains('3 turnos'));
    expect(c.turnos, 3);
  });

  test('atalho tira 1 turno, até o mínimo de 1 (p. 100–101)', () {
    final c = _crawl([6, 6]);
    c.trajeto(status: [5], hexagonos: 4, caminho: CaminhoUrbano.atalhoRuas);
    expect(c.turnos, 3);
    c.trajeto(status: [5], hexagonos: 1, caminho: CaminhoUrbano.atalhoRuas);
    expect(c.turnos, 4);
  });

  test('pelos telhados não há evento; não ladrões testam a queda', () {
    // 2 hexágonos, 1 não ladrão: 3 e 4, atravessa.
    final c = _crawl([3, 4]);
    final fs = c.trajeto(
      status: [1],
      hexagonos: 2,
      caminho: CaminhoUrbano.atalhoTelhados,
      naoLadroes: 1,
    );
    expect(fs.map((f) => f.titulo), [
      'Trajeto: atalho pelos telhados',
      'Pelos telhados: ninguém caiu',
    ]);
    expect(c.turnos, 1);
  });

  test('pelos esgotos vale a galeria, não o evento de rua', () {
    final c = _crawl([]);
    final fs = c.trajeto(
      status: [2],
      hexagonos: 3,
      caminho: CaminhoUrbano.atalhoEsgotos,
    );
    expect(fs.last.titulo, 'Galeria');
    expect(c.turnos, 2);
  });

  test('explorar gasta 1 turno e pode dar evento (p. 101)', () {
    final c = _crawl([5, 6]);
    final fs = c.explorar(StatusDistrito.status1);
    expect(fs.last.titulo, 'Evento no Status 1');
    expect(c.turnos, 1);
    final s = c.explorar(StatusDistrito.status1);
    expect(s, hasLength(1));
    expect(c.turnos, 2);
  });

  test('abrir atalho: 1–3, ladrão e bardo 1–4; depois 1 e 2 (p. 98)', () {
    final c = _crawl([3, 2]);
    final a = c.abrirAtalho(distritos: 2);
    expect(a.sucesso, isTrue);
    expect(c.turnos, 2);
    expect(c.ponto.abertos, 1);
    // Segunda tentativa: 1 em 1d6; 2 falha e esgota o ponto.
    final b = c.abrirAtalho(distritos: 1);
    expect(b.chance, 1);
    expect(b.sucesso, isFalse);
    expect(c.ponto.exaurido, isTrue);
    expect(() => c.abrirAtalho(distritos: 1), throwsStateError);
    expect(_campos(b).values.join(), contains('esgotos'));

    final l = _crawl([4, 2]);
    expect(l.abrirAtalho(distritos: 1, ladraoOuBardo: true).chance, 4);
    expect(l.abrirAtalho(distritos: 1, ladraoOuBardo: true).chance, 2);
    // Dois testes por ponto, mesmo com sucesso.
    expect(l.ponto.exaurido, isTrue);
    l.novoPonto();
    expect(l.ponto.tentativas, 0);
  });

  test('o relógio conta turnos e mostra as horas', () {
    expect(tempoDeTurnos(1), '10 min');
    expect(tempoDeTurnos(7), '1 h 10 min');
    expect(tempoDeTurnos(6), '1 h');
  });
}
