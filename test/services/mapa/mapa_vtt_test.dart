import 'dart:convert';

import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:dungeon_forge/services/mapa/mapa_vtt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dd2vtt traz paredes, portas comuns e a imagem', () {
    final m = gerarMapa(salas: 15, salasComPortaSecreta: {4}, semente: 9);
    final json = jsonDecode(mapaUniversalVttTexto(m, png: [1, 2, 3], pixelsPorQuadrado: 70))
        as Map<String, dynamic>;
    expect(json['format'], 0.3);
    expect(json['resolution']['pixels_per_grid'], 70);
    expect(json['resolution']['map_size'], {'x': m.largura, 'y': m.altura});
    expect((json['line_of_sight'] as List).length, m.paredes.length);
    final comuns = m.portas.where((p) => p.tipo == TipoPorta.porta).length;
    expect((json['portals'] as List).length, comuns);
    for (final p in json['portals'] as List) {
      final b = p['bounds'] as List;
      final dx = (b[1]['x'] - b[0]['x']).abs(), dy = (b[1]['y'] - b[0]['y']).abs();
      expect(dx + dy, 1.0);
    }
    expect(base64Decode(json['image'] as String), [1, 2, 3]);
  });

  test('o documento salvo guarda a receita da planta', () {
    const receita = ReceitaMapa(salas: 9, porte: 'Grande', secretas: [2, 7], semente: 123);
    final doc = Documento(titulo: 'Cripta', blocos: const [], mapa: receita);
    final volta = Documento.fromJson(jsonDecode(jsonEncode(doc.toJson())) as Map<String, dynamic>);
    expect(volta.mapa!.toJson(), receita.toJson());
    expect(gerarMapaDe(volta.mapa!).piso, gerarMapaDe(receita).piso);
    expect(Documento.fromJson({'titulo': 'x', 'blocos': []}).mapa, isNull);
  });
}
