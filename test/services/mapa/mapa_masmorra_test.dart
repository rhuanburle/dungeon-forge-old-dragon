import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool conectado(MapaMasmorra m) {
    final inicio = m.piso.first;
    final visto = {inicio};
    final fila = [inicio];
    while (fila.isNotEmpty) {
      final c = fila.removeLast();
      final x = c % m.largura, y = c ~/ m.largura;
      for (final (vx, vy) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
        if (m.temPiso(vx, vy) && visto.add(vy * m.largura + vx)) {
          fila.add(vy * m.largura + vx);
        }
      }
    }
    return visto.length == m.piso.length;
  }

  test('todas as salas entram, sem encostar uma na outra, e o chão é um só', () {
    for (final porte in ['Pequena', 'Média', 'Grande']) {
      for (final salas in [1, 2, 7, 20, 60, 100]) {
        for (var semente = 1; semente <= 12; semente++) {
          final m = gerarMapa(salas: salas, porte: porte, semente: semente * 7919);
          expect(m.salas.length, salas);
          expect(conectado(m), isTrue, reason: '$porte $salas $semente');
          for (var i = 0; i < m.salas.length; i++) {
            for (var j = i + 1; j < m.salas.length; j++) {
              final a = m.salas[i], b = m.salas[j];
              final separadas = a.x + a.largura < b.x ||
                  b.x + b.largura < a.x ||
                  a.y + a.altura < b.y ||
                  b.y + b.altura < a.y;
              expect(separadas, isTrue, reason: '$porte $salas $semente: ${i + 1} e ${j + 1}');
            }
          }
        }
      }
    }
  });

  test('a mesma semente dá o mesmo traçado', () {
    final a = gerarMapa(salas: 30, semente: 42);
    final b = gerarMapa(salas: 30, semente: 42);
    expect(a.piso, b.piso);
    expect(a.paredes.length, b.paredes.length);
    expect(a.hachura, b.hachura);
    final c = gerarMapa(salas: 30, semente: 43);
    expect(c.piso == a.piso, isFalse);
  });

  test('porta secreta na parede da sala que tirou Porta Secreta (LB1 p. 145)', () {
    for (var semente = 1; semente <= 40; semente++) {
      final m = gerarMapa(salas: 12, salasComPortaSecreta: {3, 8}, semente: semente);
      final secretas = m.portas.where((p) => p.tipo == TipoPorta.secreta).toList();
      expect(secretas.length, 2);
      for (final numero in [3, 8]) {
        final s = m.salas[numero - 1];
        final naSala = secretas.any((p) => p.vertical
            ? (p.x == s.x || p.x == s.x + s.largura) &&
                p.y >= s.y && p.y < s.y + s.altura
            : (p.y == s.y || p.y == s.y + s.altura) &&
                p.x >= s.x && p.x < s.x + s.largura);
        expect(naSala, isTrue, reason: 'semente $semente, sala $numero');
      }
      // Porta secreta é parede até ser achada.
      for (final p in secretas) {
        final coberta = m.paredes.any((w) => p.vertical
            ? w.x1 == p.x && w.x2 == p.x && w.y1 <= p.y && w.y2 >= p.y + 1
            : w.y1 == p.y && w.y2 == p.y && w.x1 <= p.x && w.x2 >= p.x + 1);
        expect(coberta, isTrue);
      }
    }
  });

  test('a porta secreta é achada de dentro da sala e quase nunca esconde salas (LB1 p. 148)', () {
    var mapas = 0, comSalaEscondida = 0;
    for (final porte in ['Pequena', 'Média', 'Grande']) {
      for (var semente = 1; semente <= 60; semente++) {
        for (final salas in [4, 9, 16]) {
          final secretas = {1, salas ~/ 2, salas};
          final m = gerarMapa(
            salas: salas,
            porte: porte,
            salasComPortaSecreta: secretas,
            semente: semente,
          );
          final fechadas = {
            for (final p in m.portas.where((p) => p.tipo == TipoPorta.secreta))
              (p.x, p.y, p.vertical),
          };
          final s1 = m.salas.first;
          final inicio = s1.y * m.largura + s1.x;
          final visto = {inicio};
          final fila = [inicio];
          while (fila.isNotEmpty) {
            final c = fila.removeLast();
            final x = c % m.largura, y = c ~/ m.largura;
            for (final (vx, vy, aresta) in [
              (x + 1, y, (x + 1, y, true)),
              (x - 1, y, (x, y, true)),
              (x, y + 1, (x, y + 1, false)),
              (x, y - 1, (x, y, false)),
            ]) {
              if (fechadas.contains(aresta)) continue;
              if (m.temPiso(vx, vy) && visto.add(vy * m.largura + vx)) {
                fila.add(vy * m.largura + vx);
              }
            }
          }
          mapas++;
          final alcanca = [
            for (final s in m.salas) visto.contains(s.y * m.largura + s.x),
          ];
          if (alcanca.contains(false)) comSalaEscondida++;
          // A sala que tirou Porta Secreta nunca fica atrás dela.
          for (final n in secretas) {
            expect(alcanca[n - 1], isTrue,
                reason: '$porte, semente $semente, $salas salas, sala $n');
          }
          expect(fechadas.length, secretas.length,
              reason: '$porte, semente $semente, $salas salas');
        }
      }
    }
    // Só a sala cercada, sem atalho nem espaço para nicho, esconde a seguinte.
    expect(comSalaEscondida / mapas, lessThan(0.02));
  });

  test('portas comuns ficam em vãos, sem parede por cima', () {
    final m = gerarMapa(salas: 25, semente: 5);
    for (final p in m.portas.where((p) => p.tipo == TipoPorta.porta)) {
      final lados = p.vertical
          ? [m.temPiso(p.x - 1, p.y), m.temPiso(p.x, p.y)]
          : [m.temPiso(p.x, p.y - 1), m.temPiso(p.x, p.y)];
      expect(lados, [true, true]);
    }
  });

  test('a sala 1 tem a escada de entrada', () {
    for (var semente = 1; semente <= 30; semente++) {
      final m = gerarMapa(salas: 10, semente: semente);
      expect(m.escada, isNotNull);
      final (x, y, _) = m.escada!;
      expect(m.temPiso(x, y), isTrue);
    }
  });

  test('a sala principal fica longe da entrada (LB1 p.144)', () {
    expect(gerarMapa(salas: 1, semente: 3).salaPrincipal, isNull);
    expect(gerarMapa(salas: 2, semente: 3).salaPrincipal, 2);
    for (var semente = 1; semente <= 40; semente++) {
      final m = gerarMapa(salas: 12, semente: semente * 31);
      final principal = m.salaPrincipal!;
      expect(principal, inInclusiveRange(2, 12));
      // Passos pelo chão desde o centro da sala 1.
      int centro(SalaMapa s) =>
          s.centroY.floor() * m.largura + s.centroX.floor();
      final passos = {centro(m.salas.first): 0};
      final fila = [centro(m.salas.first)];
      for (var i = 0; i < fila.length; i++) {
        final c = fila[i];
        final x = c % m.largura, y = c ~/ m.largura;
        for (final (vx, vy) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
          final v = vy * m.largura + vx;
          if (m.temPiso(vx, vy) && !passos.containsKey(v)) {
            passos[v] = passos[c]! + 1;
            fila.add(v);
          }
        }
      }
      final distancias = [for (final s in m.salas.skip(1)) passos[centro(s)]!]..sort();
      final daPrincipal = passos[centro(m.salas[principal - 1])]!;
      expect(daPrincipal, greaterThanOrEqualTo(distancias[distancias.length ~/ 2]),
          reason: 'semente $semente');
    }
  });
}
