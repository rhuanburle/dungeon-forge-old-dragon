// Nenhum chão de sala encosta num corredor fora das portas: o corredor
// que passa rente a uma sala vazaria para dentro dela no desenho.

import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lados de sala com chão dos dois lados e sem porta.
List<String> vazamentos(MapaMasmorra m) {
  final portas = {for (final p in m.portas) (p.x, p.y, p.vertical)};
  bool piso(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < m.largura &&
      y < m.altura &&
      m.piso.contains(y * m.largura + x);
  final achados = <String>[];
  for (final s in m.salas) {
    bool dentro(int x, int y) =>
        x >= s.x && x < s.x + s.largura && y >= s.y && y < s.y + s.altura;
    for (var y = s.y; y < s.y + s.altura; y++) {
      for (var x = s.x; x < s.x + s.largura; x++) {
        // (vizinho, aresta entre os dois)
        for (final (vx, vy, aresta) in [
          (x - 1, y, (x, y, true)),
          (x + 1, y, (x + 1, y, true)),
          (x, y - 1, (x, y, false)),
          (x, y + 1, (x, y + 1, false)),
        ]) {
          if (dentro(vx, vy) || !piso(vx, vy)) continue;
          // A escada de entrada é um nicho aberto da sala 1.
          if (m.escada case (final ex, final ey, _) when ex == vx && ey == vy) {
            continue;
          }
          if (!portas.contains(aresta)) {
            achados.add('sala ${s.numero} em ($x, $y) com ($vx, $vy)');
          }
        }
      }
    }
  }
  return achados;
}

void main() {
  for (final porte in ['Pequena', 'Média', 'Grande']) {
    test('$porte: 100 salas, 60 sementes, corredores só pelas portas', () {
      for (var semente = 1; semente <= 60; semente++) {
        final m = gerarMapa(salas: 100, porte: porte, semente: semente);
        expect(vazamentos(m), isEmpty, reason: '$porte, semente $semente');
      }
    });
  }
}
