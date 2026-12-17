import 'dart:convert';

import 'package:archive/archive.dart';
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

  group('Iluminação, colunas e Foundry', () {
    // Masmorra com colunas, portas comuns e secretas.
    MapaMasmorra mapa() {
      for (var semente = 1; semente < 200; semente++) {
        final m = gerarMapa(salas: 14, salasComPortaSecreta: {3, 6}, semente: semente);
        final colunas = m.salas.fold<int>(0, (n, s) => n + s.colunas.length);
        if (colunas > 0 && m.portas.any((p) => p.tipo == TipoPorta.secreta)) return m;
      }
      fail('nenhuma semente com colunas e porta secreta');
    }

    test('colunas tapam a visão no .dd2vtt', () {
      final m = mapa();
      final json = mapaUniversalVtt(m, png: const [0], pixelsPorQuadrado: 70);
      final colunas = m.salas.fold<int>(0, (n, s) => n + s.colunas.length);
      final objetos = json['objects_line_of_sight'] as List;
      expect(objetos, hasLength(colunas));
      for (final o in objetos) {
        final pontos = o as List;
        expect(pontos, hasLength(5));
        expect(pontos.first, pontos.last);
      }
    });

    test('masmorra escura: luz de tocha de 9 m nas salas marcadas (LB1 p.70)', () {
      final m = mapa();
      final clara = mapaUniversalVtt(m, png: const [0], pixelsPorQuadrado: 70);
      expect(clara['lights'], isEmpty);
      expect(clara['environment']['baked_lighting'], isTrue);

      final escura = mapaUniversalVtt(
        m,
        png: const [0],
        pixelsPorQuadrado: 70,
        iluminacao: const IluminacaoVtt(escura: true, salasComLuz: {1, 4}),
      );
      expect(escura['environment']['baked_lighting'], isFalse);
      final luzes = escura['lights'] as List;
      expect(luzes, hasLength(2));
      // 9 m em quadrados de 1,5 m.
      expect(luzes.first['range'], 6.0);
      final sala1 = m.salas.firstWhere((s) => s.numero == 1);
      expect(luzes.first['position'], {'x': sala1.centroX, 'y': sala1.centroY});
    });

    test('paredes do Foundry abrem espaço para a porta secreta', () {
      final m = mapa();
      double comprimento(Iterable<Parede> ps) =>
          ps.fold(0.0, (t, w) => t + (w.x2 - w.x1).abs() + (w.y2 - w.y1).abs());
      final secretas = m.portas.where((p) => p.tipo == TipoPorta.secreta).toList();
      final sem = paredesSemSecretas(m);
      expect(comprimento(sem), comprimento(m.paredes) - secretas.length);
      for (final p in secretas) {
        for (final w in sem) {
          final cobre = p.vertical
              ? w.x1 == p.x && w.x2 == p.x && w.y1 <= p.y && w.y2 >= p.y + 1
              : w.y1 == p.y && w.y2 == p.y && w.x1 <= p.x && w.x2 >= p.x + 1;
          expect(cobre, isFalse, reason: 'parede sobre a porta secreta');
        }
      }
    });

    test('cena do Foundry: grade de 1,5 m, portas comuns e secretas, luzes', () {
      final m = mapa();
      final cena = cenaFoundry(
        m,
        nome: 'Cripta',
        imagem: 'dungeon-forge/cripta.png',
        pixelsPorQuadrado: 70,
        iluminacao: const IluminacaoVtt(escura: true, salasComLuz: {2}),
      );
      expect(cena['grid'], {'type': 1, 'size': 70, 'distance': 1.5, 'units': 'm'});
      expect(cena['width'], m.largura * 70);
      expect(cena['background'], {'src': 'dungeon-forge/cripta.png'});
      expect(cena['environment']['darknessLevel'], 1);
      expect(cena['environment']['globalLight'], {'enabled': false});
      final paredes = cena['walls'] as List;
      int portas(int tipo) => paredes.where((w) => w['door'] == tipo).length;
      expect(portas(1), m.portas.where((p) => p.tipo == TipoPorta.porta).length);
      expect(portas(2), m.portas.where((p) => p.tipo == TipoPorta.secreta).length);
      final luz = (cena['lights'] as List).single;
      expect(luz['config']['dim'], 9.0);
      expect(luz['config']['bright'], 9.0);
    });

    test('o zip do Foundry leva a imagem e a cena que aponta para ela', () {
      final m = mapa();
      final zip = ZipDecoder().decodeBytes(
        pacoteFoundry(m, titulo: 'Cripta do Rei', png: const [7, 8, 9], pixelsPorQuadrado: 70),
      );
      final nomes = [for (final f in zip.files) f.name];
      expect(nomes, ['cripta-do-rei.png', 'cripta-do-rei-cena-foundry.json']);
      expect(zip.files.first.content, [7, 8, 9]);
      final cena = jsonDecode(utf8.decode(zip.files.last.content)) as Map<String, dynamic>;
      expect(cena['background']['src'], 'dungeon-forge/cripta-do-rei.png');
      expect(cena['name'], 'Cripta do Rei');
    });

    test('a receita guarda a iluminação e lê a de antes dela', () {
      const r = ReceitaMapa(salas: 9, porte: 'Média', secretas: [], semente: 1);
      final escura = r.comIluminacao(escura: true, luzes: [2, 5]);
      final volta = ReceitaMapa.fromJson(escura.toJson());
      expect(volta.escura, isTrue);
      expect(volta.luzes, [2, 5]);
      expect(volta.comSecretas([3]).luzes, [2, 5]);
      expect(r.toJson().containsKey('escura'), isFalse);
      expect(ReceitaMapa.fromJson(r.toJson()).luzes, isEmpty);
    });
  });
}
