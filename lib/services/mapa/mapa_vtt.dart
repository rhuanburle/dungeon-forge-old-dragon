import 'dart:convert';
import 'dart:math' as math;

import 'mapa_masmorra.dart';

/// Arquivo Universal VTT (.dd2vtt): imagem, paredes e portas num JSON só.
///
/// O Foundry abre com o módulo Universal Battlemap Importer; outras mesas
/// virtuais também leem o formato. Coordenadas em quadrados.
///
/// Porta secreta vai como parede: quando o grupo a encontrar, o Mestre
/// troca a parede por porta na mesa virtual.
Map<String, dynamic> mapaUniversalVtt(
  MapaMasmorra m, {
  required List<int> png,
  required int pixelsPorQuadrado,
}) {
  Map<String, double> ponto(double x, double y) => {'x': x, 'y': y};
  return {
    'format': 0.3,
    'resolution': {
      'map_origin': ponto(0, 0),
      'map_size': ponto(m.largura.toDouble(), m.altura.toDouble()),
      'pixels_per_grid': pixelsPorQuadrado,
    },
    'line_of_sight': [
      for (final w in m.paredes) [ponto(w.x1, w.y1), ponto(w.x2, w.y2)],
    ],
    'objects_line_of_sight': <Object>[],
    'portals': [
      for (final p in m.portas.where((p) => p.tipo == TipoPorta.porta))
        {
          'position': p.vertical
              ? ponto(p.x.toDouble(), p.y + 0.5)
              : ponto(p.x + 0.5, p.y.toDouble()),
          'bounds': p.vertical
              ? [ponto(p.x.toDouble(), p.y.toDouble()), ponto(p.x.toDouble(), p.y + 1.0)]
              : [ponto(p.x.toDouble(), p.y.toDouble()), ponto(p.x + 1.0, p.y.toDouble())],
          'rotation': p.vertical ? math.pi / 2 : 0.0,
          'closed': true,
          'freestanding': false,
        },
    ],
    'environment': {'baked_lighting': true, 'ambient_light': 'ffffffff'},
    'lights': <Object>[],
    'image': base64Encode(png),
  };
}

String mapaUniversalVttTexto(
  MapaMasmorra m, {
  required List<int> png,
  required int pixelsPorQuadrado,
}) => jsonEncode(mapaUniversalVtt(m, png: png, pixelsPorQuadrado: pixelsPorQuadrado));
