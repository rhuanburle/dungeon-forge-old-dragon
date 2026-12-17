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
      // O Mestre vê o mapa; os jogadores, só o que a luz mostra.
      expect(cena['environment']['darknessLevel'], 0);
      expect(cena['environment']['globalLight'], {'enabled': false});
      final paredes = cena['walls'] as List;
      int portas(int tipo) => paredes.where((w) => w['door'] == tipo).length;
      expect(portas(1), m.portas.where((p) => p.tipo == TipoPorta.porta).length);
      expect(portas(2), m.portas.where((p) => p.tipo == TipoPorta.secreta).length);
      final luz = (cena['lights'] as List).single;
      expect(luz['config']['dim'], 9.0);
      expect(luz['config']['bright'], 9.0);
    });

    test('texto das salas: masmorra, covil por nível e caverna', () {
      final masmorra = salasDoDocumento(const [
        Bloco('A masmorra', campos: [Campo.bruto('Sala principal', 'Sala 2')]),
        Bloco('Sala 1: Vazia', campos: [Campo.bruto('Ar', 'Frio')]),
        Bloco('Sala 2, sala principal: Covil', campos: [Campo.bruto('Líder', 'Ogro')]),
      ]);
      expect(masmorra.keys, [1, 2]);
      expect(masmorra[2]!.titulo, 'Sala 2, sala principal: Covil');

      final covil = salasDoDocumento(const [
        Bloco('Salas', paragrafos: [
          'Nível 1, Sala 1: quarto; conteúdo: nada',
          'Nível 2, Sala 1: templo; conteúdo: ídolo',
          'Nível 2, Sala 2: cela; conteúdo: preso',
        ]),
      ], nivel: 2);
      expect(covil.keys, [1, 2]);
      expect(covil[1]!.titulo, 'Sala 1');
      expect(covil[1]!.paragrafos, ['Templo; conteúdo: ídolo']);

      final caverna = salasDoDocumento(const [
        Bloco('Câmaras', paragrafos: ['Câmara 1: Larga.', 'Ainda há 2 câmaras por explorar.']),
      ]);
      expect(caverna.keys, [1]);
      expect(caverna[1]!.paragrafos, ['Larga.']);
    });

    test('arquivo do Foundry: imagem, cena e uma página com alfinete por sala', () {
      final m = mapa();
      final salas = {
        1: const Bloco('Sala 1: Vazia', campos: [Campo.bruto('Ar', 'Frio <úmido> & "pesado"')]),
        3: const Bloco('Sala 3', paragrafos: ['Ossos.']),
      };
      final dados = jsonDecode(
        mapaFoundryTexto(
          m,
          titulo: 'Cripta do Rei',
          png: const [7, 8, 9],
          pixelsPorQuadrado: 70,
          iluminacao: const IluminacaoVtt(escura: true, salasComLuz: {2}),
          salas: salas,
        ),
      ) as Map<String, dynamic>;
      expect(dados['formato'], formatoFoundry);
      expect(dados['pasta'], pastaNoFoundry);
      expect(dados['imagem']['nome'], 'cripta-do-rei-${m.semente}.png');
      expect(base64Decode(dados['imagem']['png'] as String), [7, 8, 9]);
      expect(dados['cena']['name'], 'Cripta do Rei');
      expect(dados['cena']['walls'], isNotEmpty);
      expect(dados['cena']['lights'], hasLength(1));
      expect(dados['diario'], 'Cripta do Rei');

      final lista = dados['salas'] as List;
      expect([for (final s in lista) s['nome']], ['Sala 1: Vazia', 'Sala 3']);
      final sala3 = m.salas.firstWhere((s) => s.numero == 3);
      expect(lista[1]['x'], (sala3.centroX * 70).round());
      expect(lista[1]['y'], (sala3.centroY * 70).round());
      expect(
        lista[0]['html'],
        '<p><strong>Ar:</strong> Frio &lt;úmido&gt; &amp; &quot;pesado&quot;</p>',
      );
      // A macro lê a mesma marca que o arquivo leva.
      expect(macroImportarFoundry, contains('"$formatoFoundry"'));
      // No v14 a imagem vai no nível da cena.
      expect(macroImportarFoundry, contains('cena.levels = [{'));
      // A grade segue a medida do mundo.
      expect(macroImportarFoundry, contains('game.system?.grid'));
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
