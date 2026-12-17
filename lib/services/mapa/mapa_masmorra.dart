/// Planta de uma masmorra em quadrados: salas numeradas, corredores,
/// portas e o traço de hachura em volta da rocha.
///
/// O Livro I não traz regra de planta; o traçado é nosso. As portas
/// secretas saem das salas que tiraram "Porta Secreta" na Tabela 9.2
/// (Coluna 12, LB1 p. 145) e ficam na parede da própria sala.
library;

import 'dart:math' as math;

import '../../models/receita_mapa.dart';

/// Gerador pseudoaleatório xorshift32: dá o mesmo traçado para a mesma
/// semente na web e no Dart nativo.
class _Sorteio {
  int _x;
  _Sorteio(int semente) : _x = (semente & 0x7FFFFFFF) | 1 {
    for (var i = 0; i < 8; i++) {
      _proximo();
    }
  }

  int _proximo() {
    var x = _x;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _x = x & 0xFFFFFFFF;
    return _x;
  }

  /// Inteiro em [0, n).
  int ate(int n) => _proximo() % n;

  /// Inteiro em [min, max].
  int entre(int min, int max) => min + ate(max - min + 1);

  double real() => _proximo() / 4294967296.0;

  bool chance(double p) => real() < p;
}

enum TipoPorta { porta, secreta, aberta }

/// Porta numa aresta da grade. Aresta vertical: linha x, de y a y + 1.
/// Aresta horizontal: linha y, de x a x + 1.
class PortaMapa {
  final int x;
  final int y;
  final bool vertical;
  final TipoPorta tipo;

  const PortaMapa(this.x, this.y, this.vertical, this.tipo);
}

class SalaMapa {
  final int numero;
  final int x;
  final int y;
  final int largura;
  final int altura;

  /// Colunas nos cruzamentos da grade, em coordenadas de canto.
  final List<(int, int)> colunas;

  /// Onde vai o número: o centro de uma célula de chão. Nulo usa o centro
  /// do retângulo (salas retangulares).
  final (double, double)? rotulo;

  const SalaMapa(
    this.numero,
    this.x,
    this.y,
    this.largura,
    this.altura, [
    this.colunas = const [],
    this.rotulo,
  ]);

  double get centroX => rotulo?.$1 ?? x + largura / 2;
  double get centroY => rotulo?.$2 ?? y + altura / 2;
}

/// Segmento de parede em unidades de quadrado.
class Parede {
  final double x1;
  final double y1;
  final double x2;
  final double y2;

  const Parede(this.x1, this.y1, this.x2, this.y2);
}

class MapaMasmorra {
  final int semente;
  final int largura;
  final int altura;
  final List<SalaMapa> salas;

  /// Quadrados de chão, chave `y * largura + x`.
  final Set<int> piso;
  final List<PortaMapa> portas;
  final List<Parede> paredes;

  /// Quadrado da escada de entrada e o lado por onde ela sobe
  /// (0 norte, 1 leste, 2 sul, 3 oeste).
  final (int, int, int)? escada;

  /// Traços de hachura: x1, y1, x2, y2 em sequência.
  final List<double> hachura;

  /// Sala principal, onde o grupo pode achar o Líder (LB1 p.144): a mais
  /// longe da entrada pelos corredores, já que o livro pede um caminho
  /// longo entre as duas. Nula com uma sala só.
  final int? salaPrincipal;

  const MapaMasmorra({
    required this.semente,
    required this.largura,
    required this.altura,
    required this.salas,
    required this.piso,
    required this.portas,
    required this.paredes,
    required this.escada,
    required this.hachura,
    this.salaPrincipal,
  });

  bool temPiso(int x, int y) =>
      x >= 0 && y >= 0 && x < largura && y < altura &&
      piso.contains(y * largura + x);
}

class _Ret {
  final int x, y, w, h;
  const _Ret(this.x, this.y, this.w, this.h);
  bool contem(int cx, int cy) => cx >= x && cy >= y && cx < x + w && cy < y + h;
}

class _Ligacao {
  final int a;
  final int b;
  final List<(int, int)> celulas;

  /// Arestas das duas pontas: (x, y, vertical).
  final (int, int, bool) pontaA;
  final (int, int, bool) pontaB;
  final bool atalho;

  _Ligacao(this.a, this.b, this.celulas, this.pontaA, this.pontaB, this.atalho);
}

const _dx = [0, 1, 0, -1];
const _dy = [-1, 0, 1, 0];

/// Aresta entre a célula (x, y) e a vizinha na direção [d].
(int, int, bool) _aresta(int x, int y, int d) => switch (d) {
  0 => (x, y, false),
  1 => (x + 1, y, true),
  2 => (x, y + 1, false),
  _ => (x, y, true),
};

/// Nicho de dois quadrados saindo de uma parede da sala, ou null se não
/// couber em lado nenhum. Devolve as células (a primeira encosta na sala)
/// e a direção em que o nicho sai.
(List<(int, int)>, int)? _nichoSecreto(
  _Ret s,
  int sala,
  _Sorteio r,
  bool Function(List<(int, int)>, int, _Ret?, int?) livre,
  Map<(int, int), int> ocupado,
) {
  final lados = [0, 1, 2, 3];
  for (var i = lados.length - 1; i > 0; i--) {
    final j = r.ate(i + 1);
    final t = lados[i];
    lados[i] = lados[j];
    lados[j] = t;
  }
  for (final d in lados) {
    final n = d == 0 || d == 2 ? s.w : s.h;
    for (var k = 0; k < n; k++) {
      final (int, int) c1, c2;
      switch (d) {
        case 0:
          c1 = (s.x + k, s.y - 1);
          c2 = (s.x + k, s.y - 2);
        case 1:
          c1 = (s.x + s.w, s.y + k);
          c2 = (s.x + s.w + 1, s.y + k);
        case 2:
          c1 = (s.x + k, s.y + s.h);
          c2 = (s.x + k, s.y + s.h + 1);
        default:
          c1 = (s.x - 1, s.y + k);
          c2 = (s.x - 2, s.y + k);
      }
      if (livre([c1, c2], sala, null, null)) return ([c1, c2], d);
    }
  }
  // Sem espaço para dois: um quadrado só, que pode encostar na quina de
  // outro corredor, mas nunca de lado.
  for (final d in lados) {
    final n = d == 0 || d == 2 ? s.w : s.h;
    for (var k = 0; k < n; k++) {
      final c = switch (d) {
        0 => (s.x + k, s.y - 1),
        1 => (s.x + s.w, s.y + k),
        2 => (s.x + k, s.y + s.h),
        _ => (s.x - 1, s.y + k),
      };
      if (ocupado.containsKey(c)) continue;
      final lados4 = [
        (c.$1 + 1, c.$2),
        (c.$1 - 1, c.$2),
        (c.$1, c.$2 + 1),
        (c.$1, c.$2 - 1),
      ];
      if (lados4.every((v) => !ocupado.containsKey(v) || ocupado[v] == sala)) {
        return ([c], d);
      }
    }
  }
  return null;
}

MapaMasmorra gerarMapaDe(ReceitaMapa r) => r.caverna
    ? gerarCaverna(r.camaras, semente: r.semente)
    : gerarMapa(
        salas: r.salas,
        porte: r.porte,
        salasComPortaSecreta: r.secretas.toSet(),
        semente: r.semente,
        tamanhos: r.tamanhos.isEmpty ? null : r.tamanhos,
      );

/// Monta a planta de uma masmorra com [salas] salas.
///
/// [porte] segue a Coluna 9 da Tabela 9.1 ("Pequena", "Média", "Grande")
/// e muda o tamanho das salas e dos corredores. [salasComPortaSecreta]
/// são os números das salas com porta secreta.
MapaMasmorra gerarMapa({
  required int salas,
  String porte = 'Média',
  Set<int> salasComPortaSecreta = const {},
  required int semente,
  List<(int, int)>? tamanhos,
}) {
  final r = _Sorteio(semente);
  // Tamanho fixo de uma sala, deitado ou em pé ao acaso.
  (int, int)? fixo(int i) {
    if (tamanhos == null || i >= tamanhos.length) return null;
    final (w, h) = tamanhos[i];
    return r.chance(0.5) ? (w, h) : (h, w);
  }

  final total = salas.clamp(1, 200);
  final (minLado, maxLado, maxCorredor) = switch (porte.toLowerCase()) {
    'pequena' => (2, 4, 3),
    'grande' => (3, 7, 6),
    _ => (2, 5, 4),
  };

  final ocupado = <(int, int), int>{}; // célula -> dono (sala >= 0, corredor < 0)
  final rets = <_Ret>[];
  final ligacoes = <_Ligacao>[];
  final filhos = <int, List<int>>{};

  void marcarSala(_Ret s, int i) {
    for (var yy = s.y; yy < s.y + s.h; yy++) {
      for (var xx = s.x; xx < s.x + s.w; xx++) {
        ocupado[(xx, yy)] = i;
      }
    }
  }

  bool salaLivre(_Ret s) {
    for (var yy = s.y - 1; yy <= s.y + s.h; yy++) {
      for (var xx = s.x - 1; xx <= s.x + s.w; xx++) {
        if (ocupado.containsKey((xx, yy))) return false;
      }
    }
    return true;
  }

  /// Cada célula do corredor precisa de rocha em volta, menos onde ela
  /// encosta nas salas das pontas.
  bool corredorLivre(List<(int, int)> cel, int deSala, _Ret? paraSala, int? paraIndice) {
    final proprio = cel.toSet();
    for (var i = 0; i < cel.length; i++) {
      final (cx, cy) = cel[i];
      if (ocupado.containsKey((cx, cy))) return false;
      if (paraSala != null && paraSala.contem(cx, cy)) return false;
      for (var oy = -1; oy <= 1; oy++) {
        for (var ox = -1; ox <= 1; ox++) {
          final v = (cx + ox, cy + oy);
          if (proprio.contains(v)) continue;
          final dono = ocupado[v];
          final naNova = paraSala != null && paraSala.contem(v.$1, v.$2);
          if (dono == null && !naNova) continue;
          if (i == 0 && dono == deSala) continue;
          if (i == cel.length - 1 &&
              (naNova || (paraIndice != null && dono == paraIndice))) {
            continue;
          }
          return false;
        }
      }
    }
    return true;
  }

  // Primeira sala.
  final t0 = fixo(0);
  rets.add(_Ret(0, 0, t0?.$1 ?? r.entre(minLado + 1, maxLado), t0?.$2 ?? r.entre(minLado + 1, maxLado)));
  marcarSala(rets[0], 0);

  for (var n = 1; n < total; n++) {
    var colocada = false;
    for (var tentativa = 0; tentativa < 400 && !colocada; tentativa++) {
      final folga = tentativa ~/ 100; // corredores mais longos se apertar
      final pai = (r.chance(0.6) && n > 1)
          ? (n - 1 - r.ate(n < 3 ? n : 3))
          : r.ate(n);
      final p = rets[pai];
      final d = r.ate(4);

      // Ponto de saída na parede do pai.
      int sx, sy;
      if (d == 0 || d == 2) {
        sx = p.x + r.ate(p.w);
        sy = d == 0 ? p.y - 1 : p.y + p.h;
      } else {
        sy = p.y + r.ate(p.h);
        sx = d == 1 ? p.x + p.w : p.x - 1;
      }

      final cel = <(int, int)>[];
      final dobra = r.chance(0.35);
      final l1 = r.entre(dobra ? 2 : 1, maxCorredor + folga * 2);
      var cx = sx, cy = sy;
      for (var i = 0; i < l1; i++) {
        cel.add((cx, cy));
        cx += _dx[d];
        cy += _dy[d];
      }
      var dirFinal = d;
      if (dobra) {
        dirFinal = (d + (r.chance(0.5) ? 1 : 3)) % 4;
        final l2 = r.entre(2, maxCorredor + folga);
        cx -= _dx[d];
        cy -= _dy[d];
        for (var i = 0; i < l2; i++) {
          cx += _dx[dirFinal];
          cy += _dy[dirFinal];
          cel.add((cx, cy));
        }
        cx += _dx[dirFinal];
        cy += _dy[dirFinal];
      }
      // (cx, cy) é a primeira célula da sala nova.
      final tn = fixo(n);
      final w = tn?.$1 ?? r.entre(minLado, maxLado);
      final h = tn?.$2 ?? r.entre(minLado, maxLado);
      int nx, ny;
      switch (dirFinal) {
        case 0:
          nx = cx - r.ate(w);
          ny = cy - h + 1;
        case 1:
          nx = cx;
          ny = cy - r.ate(h);
        case 2:
          nx = cx - r.ate(w);
          ny = cy;
        default:
          nx = cx - w + 1;
          ny = cy - r.ate(h);
      }
      final nova = _Ret(nx, ny, w, h);
      if (!salaLivre(nova)) continue;
      if (!corredorLivre(cel, pai, nova, null)) continue;

      rets.add(nova);
      marcarSala(nova, n);
      for (final c in cel) {
        ocupado[c] = -1 - ligacoes.length;
      }
      final (ux, uy) = cel.last;
      ligacoes.add(_Ligacao(
        pai,
        n,
        cel,
        _aresta(sx, sy, (d + 2) % 4),
        _aresta(ux, uy, dirFinal),
        false,
      ));
      filhos.putIfAbsent(pai, () => []).add(n);
      colocada = true;
    }
    if (!colocada) {
      // Sem espaço perto: encosta uma sala ao lado de tudo, com um
      // corredor reto a partir da sala mais a leste.
      final p = rets.reduce((a, b) => a.x + a.w >= b.x + b.w ? a : b);
      final pai = rets.indexOf(p);
      final sy = p.y + r.ate(p.h);
      final maisLeste = ocupado.keys.map((k) => k.$1).reduce((a, b) => a > b ? a : b);
      final cel = [for (var x = p.x + p.w; x <= maisLeste + 1; x++) (x, sy)];
      final nova = _Ret(maisLeste + 2, sy - r.ate(minLado), minLado, minLado);
      rets.add(nova);
      marcarSala(nova, n);
      for (final c in cel) {
        ocupado[c] = -1 - ligacoes.length;
      }
      ligacoes.add(_Ligacao(pai, n, cel, _aresta(p.x + p.w, sy, 3),
          _aresta(cel.last.$1, sy, 1), false));
      filhos.putIfAbsent(pai, () => []).add(n);
    }
  }

  // Atalhos: corredores retos entre salas próximas que ainda não se ligam.
  final ligadas = {for (final l in ligacoes) (l.a < l.b ? (l.a, l.b) : (l.b, l.a))};
  final maxAtalhos = (total / 5).ceil();
  var atalhos = 0;
  final ordem = [for (var i = 0; i < total; i++) i];
  for (var i = ordem.length - 1; i > 0; i--) {
    final j = r.ate(i + 1);
    final t = ordem[i];
    ordem[i] = ordem[j];
    ordem[j] = t;
  }
  bool salaTemSecreta(int i) => salasComPortaSecreta.contains(i + 1);
  for (final a in ordem) {
    if (atalhos >= maxAtalhos && !salaTemSecreta(a)) continue;
    for (var b = 0; b < total; b++) {
      if (a == b || ligadas.contains(a < b ? (a, b) : (b, a))) continue;
      final ra = rets[a], rb = rets[b];
      List<(int, int)>? cel;
      int? dA;
      // Lado a lado na horizontal.
      final y0 = ra.y > rb.y ? ra.y : rb.y;
      final y1 = (ra.y + ra.h < rb.y + rb.h ? ra.y + ra.h : rb.y + rb.h) - 1;
      if (y1 >= y0 && rb.x > ra.x + ra.w && rb.x - (ra.x + ra.w) <= maxCorredor + 3) {
        final y = y0 + r.ate(y1 - y0 + 1);
        cel = [for (var x = ra.x + ra.w; x < rb.x; x++) (x, y)];
        dA = 1;
      }
      final x0 = ra.x > rb.x ? ra.x : rb.x;
      final x1 = (ra.x + ra.w < rb.x + rb.w ? ra.x + ra.w : rb.x + rb.w) - 1;
      if (cel == null && x1 >= x0 && rb.y > ra.y + ra.h &&
          rb.y - (ra.y + ra.h) <= maxCorredor + 3) {
        final x = x0 + r.ate(x1 - x0 + 1);
        cel = [for (var y = ra.y + ra.h; y < rb.y; y++) (x, y)];
        dA = 2;
      }
      if (cel == null || cel.isEmpty) continue;
      if (!corredorLivre(cel, a, null, b)) continue;
      if (atalhos >= maxAtalhos && !salaTemSecreta(a) && !salaTemSecreta(b)) {
        continue;
      }
      if (!r.chance(salaTemSecreta(a) || salaTemSecreta(b) ? 0.9 : 0.5)) continue;
      for (final c in cel) {
        ocupado[c] = -1 - ligacoes.length;
      }
      final (fx, fy) = cel.first;
      final (lx, ly) = cel.last;
      ligacoes.add(_Ligacao(a, b, cel, _aresta(fx, fy, (dA! + 2) % 4),
          _aresta(lx, ly, dA), true));
      ligadas.add(a < b ? (a, b) : (b, a));
      atalhos++;
      break;
    }
  }

  // Escada de entrada: um nicho de um quadrado saindo da sala 1.
  (int, int, int)? escada;
  {
    final s = rets[0];
    for (final d in [0, 3, 1, 2]) {
      final cel = d == 0 || d == 2
          ? (s.x + s.w ~/ 2, d == 0 ? s.y - 1 : s.y + s.h)
          : (d == 1 ? s.x + s.w : s.x - 1, s.y + s.h ~/ 2);
      if (corredorLivre([cel], 0, null, null)) {
        ocupado[cel] = -1000;
        escada = (cel.$1, cel.$2, d);
        break;
      }
    }
  }

  // Portas. Cada ponta de corredor tem porta ou passagem aberta.
  final portasBrutas = <(int, int, bool, TipoPorta, int)>[]; // + sala da ponta
  for (final l in ligacoes) {
    for (final (ponta, sala) in [(l.pontaA, l.a), (l.pontaB, l.b)]) {
      final tipo = r.chance(0.7) ? TipoPorta.porta : TipoPorta.aberta;
      portasBrutas.add((ponta.$1, ponta.$2, ponta.$3, tipo, sala));
    }
  }
  // Porta secreta: num atalho da sala (que nunca é o único caminho) ou num
  // nicho escondido aberto na parede. Assim ela é achada de dentro da sala,
  // como no LB1 p. 148, e não tranca o resto da masmorra.
  for (final numero in salasComPortaSecreta) {
    final i = numero - 1;
    if (i < 0 || i >= total) continue;
    int? escolhida;
    for (var k = 0; k < ligacoes.length * 2 && escolhida == null; k++) {
      final l = ligacoes[k ~/ 2];
      if (portasBrutas[k].$5 == i && l.atalho) escolhida = k;
    }
    if (escolhida == null) {
      final nicho = _nichoSecreto(rets[i], i, r, corredorLivre, ocupado);
      if (nicho != null) {
        final (celulas, d) = nicho;
        for (final c in celulas) {
          ocupado[c] = -2000 - i;
        }
        final (fx, fy) = celulas.first;
        final a = _aresta(fx, fy, (d + 2) % 4);
        portasBrutas.add((a.$1, a.$2, a.$3, TipoPorta.secreta, i));
        continue;
      }
    }
    // Último recurso (sala cercada, sem atalho nem espaço para nicho): a
    // saída para a sala seguinte que esconde menos salas atrás dela.
    int tamanho(int sala) =>
        1 + (filhos[sala] ?? const <int>[]).fold(0, (t, f) => t + tamanho(f));
    if (escolhida == null) {
      var menor = 1 << 30;
      for (var k = 0; k < ligacoes.length * 2; k++) {
        final l = ligacoes[k ~/ 2];
        if (portasBrutas[k].$5 == i && !l.atalho && l.a == i) {
          final t = tamanho(l.b);
          if (t < menor) {
            menor = t;
            escolhida = k;
          }
        }
      }
    }
    for (var k = 0; k < ligacoes.length * 2 && escolhida == null; k++) {
      if (portasBrutas[k].$5 == i) escolhida = k;
    }
    if (escolhida != null) {
      final p = portasBrutas[escolhida];
      portasBrutas[escolhida] = (p.$1, p.$2, p.$3, TipoPorta.secreta, p.$5);
    }
  }

  // Colunas nas salas grandes.
  final colunasPorSala = <int, List<(int, int)>>{};
  for (var i = 0; i < total; i++) {
    final s = rets[i];
    if (s.w >= 5 && s.h >= 4 && r.chance(0.3)) {
      final lista = <(int, int)>[];
      if (s.w >= s.h) {
        for (var x = s.x + 1; x <= s.x + s.w - 1; x += 2) {
          lista.add((x, s.y + 1));
          lista.add((x, s.y + s.h - 1));
        }
      } else {
        for (var y = s.y + 1; y <= s.y + s.h - 1; y += 2) {
          lista.add((s.x + 1, y));
          lista.add((s.x + s.w - 1, y));
        }
      }
      colunasPorSala[i] = lista;
    }
  }

  // Normaliza para começar em (margem, margem).
  const margem = 2;
  final xs = ocupado.keys.map((k) => k.$1);
  final ys = ocupado.keys.map((k) => k.$2);
  final minX = xs.reduce((a, b) => a < b ? a : b);
  final minY = ys.reduce((a, b) => a < b ? a : b);
  final maxX = xs.reduce((a, b) => a > b ? a : b);
  final maxY = ys.reduce((a, b) => a > b ? a : b);
  final ox = margem - minX, oy = margem - minY;
  final largura = maxX - minX + 1 + margem * 2;
  final altura = maxY - minY + 1 + margem * 2;

  final piso = {for (final k in ocupado.keys) (k.$2 + oy) * largura + k.$1 + ox};
  final salasMapa = [
    for (var i = 0; i < total; i++)
      SalaMapa(
        i + 1,
        rets[i].x + ox,
        rets[i].y + oy,
        rets[i].w,
        rets[i].h,
        [for (final (cx, cy) in colunasPorSala[i] ?? const <(int, int)>[]) (cx + ox, cy + oy)],
      ),
  ];
  final portas = [
    for (final p in portasBrutas)
      PortaMapa(p.$1 + ox, p.$2 + oy, p.$3, p.$4),
  ];
  final esc = escada == null ? null : (escada.$1 + ox, escada.$2 + oy, escada.$3);

  final paredes = _paredes(piso, largura, altura, portas);
  final hachura = _hachura(r, piso, largura, altura);

  return MapaMasmorra(
    salaPrincipal: _maisLonge(total, ligacoes),
    semente: semente,
    largura: largura,
    altura: altura,
    salas: salasMapa,
    piso: piso,
    portas: portas,
    paredes: paredes,
    escada: esc,
    hachura: hachura,
  );
}

/// Número da sala com mais corredores até a entrada (sala 1); no empate, a
/// de número maior.
int? _maisLonge(int total, List<_Ligacao> ligacoes) {
  if (total < 2) return null;
  final vizinhos = <int, List<int>>{};
  for (final l in ligacoes) {
    vizinhos.putIfAbsent(l.a, () => []).add(l.b);
    vizinhos.putIfAbsent(l.b, () => []).add(l.a);
  }
  final passos = <int, int>{0: 0};
  final fila = [0];
  for (var i = 0; i < fila.length; i++) {
    final a = fila[i];
    for (final b in vizinhos[a] ?? const <int>[]) {
      if (passos.containsKey(b)) continue;
      passos[b] = passos[a]! + 1;
      fila.add(b);
    }
  }
  var melhor = 0;
  passos.forEach((sala, n) {
    final m = passos[melhor]!;
    if (n > m || (n == m && sala > melhor)) melhor = sala;
  });
  return melhor == 0 ? null : melhor + 1;
}

/// Paredes nas bordas do chão, juntando arestas em linha. Porta secreta
/// conta como parede: só vira porta quando alguém a encontra.
List<Parede> _paredes(Set<int> piso, int largura, int altura, List<PortaMapa> portas) {
  bool chao(int x, int y) =>
      x >= 0 && y >= 0 && x < largura && y < altura && piso.contains(y * largura + x);

  final horizontais = <int, List<int>>{}; // y -> xs
  final verticais = <int, List<int>>{}; // x -> ys
  for (var y = 0; y <= altura; y++) {
    for (var x = 0; x < largura; x++) {
      if (chao(x, y) != chao(x, y - 1)) horizontais.putIfAbsent(y, () => []).add(x);
    }
  }
  for (var x = 0; x <= largura; x++) {
    for (var y = 0; y < altura; y++) {
      if (chao(x, y) != chao(x - 1, y)) verticais.putIfAbsent(x, () => []).add(y);
    }
  }
  for (final p in portas.where((p) => p.tipo == TipoPorta.secreta)) {
    if (p.vertical) {
      verticais.putIfAbsent(p.x, () => []).add(p.y);
    } else {
      horizontais.putIfAbsent(p.y, () => []).add(p.x);
    }
  }

  final saida = <Parede>[];
  void juntar(Map<int, List<int>> mapa, bool vertical) {
    for (final e in mapa.entries) {
      final v = e.value.toSet().toList()..sort();
      var ini = v.first, ant = v.first;
      for (final c in [...v.skip(1), null]) {
        if (c != null && c == ant + 1) {
          ant = c;
          continue;
        }
        final k = e.key.toDouble();
        saida.add(vertical
            ? Parede(k, ini.toDouble(), k, ant + 1.0)
            : Parede(ini.toDouble(), k, ant + 1.0, k));
        if (c != null) ini = ant = c;
      }
    }
  }

  juntar(horizontais, false);
  juntar(verticais, true);
  return saida;
}

/// Feixes de traços curtos na rocha junto do chão, no jeito dos mapas de
/// masmorra desenhados à mão.
List<double> _hachura(_Sorteio r, Set<int> piso, int largura, int altura) {
  bool chao(int x, int y) =>
      x >= 0 && y >= 0 && x < largura && y < altura && piso.contains(y * largura + x);

  int distancia(int x, int y) {
    for (var raio = 1; raio <= 1; raio++) {
      for (var oy = -raio; oy <= raio; oy++) {
        for (var ox = -raio; ox <= raio; ox++) {
          if (chao(x + ox, y + oy)) return raio;
        }
      }
    }
    return 99;
  }

  final tracos = <double>[];
  for (var y = 0; y < altura; y++) {
    for (var x = 0; x < largura; x++) {
      if (chao(x, y) || distancia(x, y) != 1) continue;
      for (var f = 0; f < 4; f++) {
        final cx = x + 0.5 + (r.real() - 0.5) * 0.9;
        final cy = y + 0.5 + (r.real() - 0.5) * 0.9;
        final ang = r.real() * math.pi;
        final ux = math.cos(ang), uy = math.sin(ang);
        final px = -uy, py = ux;
        final n = r.entre(4, 6);
        final comp = 0.24 + r.real() * 0.1;
        for (var i = 0; i < n; i++) {
          final o = (i - (n - 1) / 2) * 0.085;
          final l = comp * (0.8 + r.real() * 0.2);
          final mx = cx + px * o, my = cy + py * o;
          tracos.addAll([mx - ux * l, my - uy * l, mx + ux * l, my + uy * l]);
        }
      }
    }
  }
  return tracos;
}

// ---------------------------------------------------------------------------
// Cavernas (Tabelas 4.16 e 4.17, Guia Ermos p. 57-58)
// ---------------------------------------------------------------------------

/// Quadrados de 1,5 m para uma medida em metros (pelo menos 1).
int quadradosDe(double metros) {
  final q = (metros / 1.5).round();
  return q < 1 ? 1 : q;
}

/// Planta de uma caverna: cada câmara da Tabela 4.17 no tamanho sorteado,
/// em quadrados de 1,5 m, ligada à câmara de onde se chega a ela. Câmaras
/// têm contorno irregular; corredores em curva e túneis são passagens de
/// um quadrado. O traçado é nosso; as medidas e as ramificações são do
/// livro.
MapaMasmorra gerarCaverna(List<CamaraPlanta> camaras, {required int semente}) {
  final r = _Sorteio(semente);
  final ocupado = <(int, int), int>{};
  final celulas = <List<(int, int)>>[];
  // Ponta de cada passagem e o rumo dela, para os filhos seguirem dali.
  final pontas = <((int, int), int)?>[];

  /// Células de uma câmara aberta, com origem em (0, 0).
  List<(int, int)> bolha(int w, int h) {
    if (w <= 2 || h <= 2) {
      return [for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) (x, y)];
    }
    final cx = w / 2, cy = h / 2;
    return [
      for (var y = 0; y < h; y++)
        for (var x = 0; x < w; x++)
          if (_dentro(x, y, cx, cy) <= 1 + r.real() * 0.3 || (y == h ~/ 2) || (x == w ~/ 2)) (x, y),
    ];
  }

  /// Passagem a partir de (sx, sy) no rumo [d]: reta, ou dobrando para a
  /// esquerda ou a direita no meio.
  (List<(int, int)>, (int, int), int) passagem(FormaCamara f, int sx, int sy, int d) {
    final cel = <(int, int)>[];
    var x = sx, y = sy, rumo = d;
    final dobra = switch (f) {
      FormaCamara.curvaEsquerda => (d + 3) % 4,
      FormaCamara.curvaDireita => (d + 1) % 4,
      _ => null,
    };
    final total = dobra == null ? 4 : 6;
    for (var i = 0; i < total; i++) {
      if (dobra != null && i == 3) rumo = dobra;
      if (i > 0) {
        x += _dx[rumo];
        y += _dy[rumo];
      }
      cel.add((x, y));
    }
    return (cel, (x, y), rumo);
  }

  bool livre(List<(int, int)> novas, int pai) {
    final proprio = novas.toSet();
    for (final (x, y) in novas) {
      if (ocupado.containsKey((x, y))) return false;
      for (var oy = -1; oy <= 1; oy++) {
        for (var ox = -1; ox <= 1; ox++) {
          final v = (x + ox, y + oy);
          if (proprio.contains(v)) continue;
          final dono = ocupado[v];
          if (dono != null && dono != pai) return false;
        }
      }
    }
    return true;
  }

  for (var i = 0; i < camaras.length; i++) {
    final c = camaras[i];
    final w = c.forma.passagem ? 1 : quadradosDe(c.largura);
    final h = c.forma.passagem ? 1 : quadradosDe(c.comprimento);
    List<(int, int)>? escolhidas;
    ((int, int), int)? ponta;
    if (i == 0 || c.pai == null) {
      if (c.forma.passagem) {
        final (cel, fim, rumo) = passagem(c.forma, 0, 0, 1);
        escolhidas = cel;
        ponta = (fim, rumo);
      } else {
        escolhidas = bolha(w, h);
      }
    } else {
      final pai = c.pai!;
      for (var tentativa = 0; tentativa < 400 && escolhidas == null; tentativa++) {
        final folga = tentativa ~/ 80;
        // Saída: a ponta da passagem do pai, ou uma borda dele ao acaso.
        final pp = pontas[pai];
        int sx, sy, d;
        if (pp != null && tentativa < 40) {
          d = tentativa < 20 ? pp.$2 : (pp.$2 + (r.chance(0.5) ? 1 : 3)) % 4;
          sx = pp.$1.$1 + _dx[d];
          sy = pp.$1.$2 + _dy[d];
        } else {
          final base = celulas[pai][r.ate(celulas[pai].length)];
          d = r.ate(4);
          sx = base.$1 + _dx[d];
          sy = base.$2 + _dy[d];
          if (ocupado[(sx, sy)] == pai) continue;
        }
        // Túnel curto até a câmara (as passagens já são o túnel).
        final tunel = <(int, int)>[];
        var tx = sx, ty = sy;
        final comprimento = c.forma.passagem ? 0 : r.entre(1, 3) + folga;
        for (var k = 0; k < comprimento; k++) {
          tunel.add((tx, ty));
          tx += _dx[d];
          ty += _dy[d];
        }
        List<(int, int)> novas;
        ((int, int), int)? novaPonta;
        if (c.forma.passagem) {
          final (cel, fim, rumo) = passagem(c.forma, tx, ty, d);
          novas = cel;
          novaPonta = (fim, rumo);
        } else {
          // A câmara encosta no fim do túnel pelo lado de onde ele vem.
          final forma = bolha(w, h);
          final int x0, y0;
          switch (d) {
            case 0:
              x0 = tx - w ~/ 2;
              y0 = ty - h + 1;
            case 1:
              x0 = tx;
              y0 = ty - h ~/ 2;
            case 2:
              x0 = tx - w ~/ 2;
              y0 = ty;
            default:
              x0 = tx - w + 1;
              y0 = ty - h ~/ 2;
          }
          novas = [for (final (x, y) in forma) (x + x0, y + y0)];
          if (!novas.contains((tx, ty))) novas.add((tx, ty));
        }
        final todas = [...tunel, ...novas];
        if (livre(todas, pai)) {
          escolhidas = novas;
          ponta = novaPonta;
          for (final t in tunel) {
            ocupado[t] = i;
          }
        }
      }
      // Sem lugar perto: segue por um túnel comprido para longe de tudo.
      if (escolhidas == null) {
        final xs = ocupado.keys.map((k) => k.$1);
        final x0 = xs.reduce((a, b) => a > b ? a : b) + 3;
        final base = celulas[pai].reduce((a, b) => a.$1 >= b.$1 ? a : b);
        for (var x = base.$1 + 1; x < x0; x++) {
          if (!ocupado.containsKey((x, base.$2))) ocupado[(x, base.$2)] = i;
        }
        escolhidas = c.forma.passagem
            ? [for (var k = 0; k < 4; k++) (x0 + k, base.$2)]
            : [for (final (x, y) in bolha(w, h)) (x + x0, y + base.$2 - h ~/ 2)];
        if (!escolhidas.contains((x0, base.$2))) escolhidas.add((x0, base.$2));
        ponta = c.forma.passagem ? ((x0 + 3, base.$2), 1) : null;
      }
    }
    for (final k in escolhidas) {
      ocupado[k] = i;
    }
    celulas.add(escolhidas);
    pontas.add(ponta);
  }

  // Entrada: um nicho a oeste da primeira câmara.
  final primeira = celulas.isEmpty ? [(0, 0)] : celulas.first;
  final entrada = primeira.reduce((a, b) => a.$1 < b.$1 || (a.$1 == b.$1 && a.$2 < b.$2) ? a : b);
  final nicho = (entrada.$1 - 1, entrada.$2);
  ocupado[nicho] = -1;

  const margem = 2;
  final xs = ocupado.keys.map((k) => k.$1);
  final ys = ocupado.keys.map((k) => k.$2);
  final minX = xs.reduce((a, b) => a < b ? a : b);
  final minY = ys.reduce((a, b) => a < b ? a : b);
  final maxX = xs.reduce((a, b) => a > b ? a : b);
  final maxY = ys.reduce((a, b) => a > b ? a : b);
  final ox = margem - minX, oy = margem - minY;
  final largura = maxX - minX + 1 + margem * 2;
  final altura = maxY - minY + 1 + margem * 2;
  final piso = {for (final k in ocupado.keys) (k.$2 + oy) * largura + k.$1 + ox};

  final salas = <SalaMapa>[];
  for (var i = 0; i < celulas.length; i++) {
    final cel = celulas[i];
    final x0 = cel.map((k) => k.$1).reduce((a, b) => a < b ? a : b);
    final y0 = cel.map((k) => k.$2).reduce((a, b) => a < b ? a : b);
    final x1 = cel.map((k) => k.$1).reduce((a, b) => a > b ? a : b);
    final y1 = cel.map((k) => k.$2).reduce((a, b) => a > b ? a : b);
    // Número na célula de chão mais perto do meio da câmara.
    final mx = (x0 + x1) / 2, my = (y0 + y1) / 2;
    final meio = cel.reduce((a, b) {
      final da = (a.$1 - mx).abs() + (a.$2 - my).abs();
      final db = (b.$1 - mx).abs() + (b.$2 - my).abs();
      return db < da ? b : a;
    });
    salas.add(SalaMapa(i + 1, x0 + ox, y0 + oy, x1 - x0 + 1, y1 - y0 + 1, const [],
        (meio.$1 + ox + 0.5, meio.$2 + oy + 0.5)));
  }

  return MapaMasmorra(
    semente: semente,
    largura: largura,
    altura: altura,
    salas: salas,
    piso: piso,
    portas: const [],
    paredes: _paredes(piso, largura, altura, const []),
    escada: (nicho.$1 + ox, nicho.$2 + oy, 3),
    hachura: _hachura(r, piso, largura, altura),
  );
}

double _dentro(int x, int y, double cx, double cy) {
  final dx = (x + 0.5 - cx) / cx, dy = (y + 0.5 - cy) / cy;
  return dx * dx + dy * dy;
}

