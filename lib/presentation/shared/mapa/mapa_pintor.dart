import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../services/mapa/mapa_masmorra.dart';
import '../../../theme/app_theme.dart';

/// Desenha a planta no traço de nanquim: hachura na rocha, chão claro com
/// grade pontilhada, paredes grossas, portas e os números das salas.
class MapaPintor extends CustomPainter {
  final MapaMasmorra mapa;

  /// Sala em destaque, com o número em vermelho.
  final int? salaAtual;

  /// Pinta o fundo de papel; desligado, a rocha fica transparente.
  final bool fundo;

  /// Marca a porta secreta com um "S". Desligado na imagem dos jogadores,
  /// onde ela fica só como parede até alguém encontrá-la (LB1 p. 148).
  final bool revelarSecretas;

  /// Pontilha a grade no chão. Desligado na imagem da mesa virtual, que
  /// desenha a própria grade.
  final bool grade;

  MapaPintor(
    this.mapa, {
    this.salaAtual,
    this.fundo = true,
    this.revelarSecretas = true,
    this.grade = true,
  });

  static const papel = Color(0xFFE9DFCC);
  static const chao = Color(0xFFF8F3E8);
  static const halo = Color(0xFFCFC5B3);
  static const tinta = Color(0xFF2B2420);
  static const corDaGrade = Color(0xFF9A8C7A);
  static const rubrica = Color(0xFF9E1F1A);

  late final Float32List _hachura = Float32List.fromList(mapa.hachura);

  @override
  void paint(Canvas canvas, Size size) {
    final m = mapa;
    final c = size.width / m.largura;

    if (fundo) canvas.drawRect(Offset.zero & size, Paint()..color = papel);

    // Sombra clara em volta do chão, embaixo da hachura.
    final pHalo = Paint()..color = halo;
    final pChao = Paint()..color = chao;
    for (final k in m.piso) {
      final x = k % m.largura, y = k ~/ m.largura;
      canvas.drawRect(
        Rect.fromLTWH(x * c, y * c, c, c).inflate(c * 0.42),
        pHalo,
      );
    }

    // Hachura.
    canvas.save();
    canvas.scale(c);
    canvas.drawRawPoints(
      ui.PointMode.lines,
      _hachura,
      Paint()
        ..color = tinta
        ..strokeWidth = (c * 0.022).clamp(0.6, 3.0) / c
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Chão.
    for (final k in m.piso) {
      final x = k % m.largura, y = k ~/ m.largura;
      canvas.drawRect(Rect.fromLTWH(x * c, y * c, c, c).inflate(0.6), pChao);
    }

    // Grade pontilhada entre quadrados de chão.
    if (grade) _pontilhar(canvas, m, c);

    // Escada de entrada: degraus atravessando o nicho.
    final esc = m.escada;
    final pTraco = Paint()
      ..color = tinta
      ..strokeWidth = (c * 0.045).clamp(1.0, 4.0)
      ..style = PaintingStyle.stroke;
    if (esc != null) {
      final (ex, ey, d) = esc;
      for (var i = 0; i < 4; i++) {
        final t = 0.2 + i * 0.2; // de perto da sala para fora
        final meia = 0.42 - i * 0.07;
        final (a, b) = switch (d) {
          0 => (Offset(ex + 0.5 - meia, ey + 1 - t), Offset(ex + 0.5 + meia, ey + 1 - t)),
          2 => (Offset(ex + 0.5 - meia, ey + t), Offset(ex + 0.5 + meia, ey + t)),
          1 => (Offset(ex + t, ey + 0.5 - meia), Offset(ex + t, ey + 0.5 + meia)),
          _ => (Offset(ex + 1 - t, ey + 0.5 - meia), Offset(ex + 1 - t, ey + 0.5 + meia)),
        };
        canvas.drawLine(a * c, b * c, pTraco);
      }
    }

    // Colunas.
    for (final s in m.salas) {
      for (final (px, py) in s.colunas) {
        final centro = Offset(px * c, py * c);
        canvas.drawCircle(centro, c * 0.17, Paint()..color = chao);
        canvas.drawCircle(centro, c * 0.17, pTraco);
        canvas.drawLine(
          centro + Offset(-c * 0.1, c * 0.1),
          centro + Offset(c * 0.1, -c * 0.1),
          pTraco,
        );
      }
    }

    // Paredes.
    final pParede = Paint()
      ..color = tinta
      ..strokeWidth = (c * 0.09).clamp(1.6, 9.0)
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;
    final caminho = Path();
    for (final w in m.paredes) {
      caminho
        ..moveTo(w.x1 * c, w.y1 * c)
        ..lineTo(w.x2 * c, w.y2 * c);
    }
    canvas.drawPath(caminho, pParede);

    // Portas.
    for (final p in m.portas) {
      switch (p.tipo) {
        case TipoPorta.aberta:
          break;
        case TipoPorta.porta:
          _porta(canvas, p, c, pParede, pTraco);
        case TipoPorta.secreta:
          if (!revelarSecretas) break;
          final centro = p.vertical
              ? Offset(p.x * c, (p.y + 0.5) * c)
              : Offset((p.x + 0.5) * c, p.y * c);
          _texto(canvas, 'S', centro, c * 0.62, tinta, contorno: chao);
      }
    }

    // Números das salas; a sala principal (LB1 p.144) ganha um anel.
    for (final s in m.salas) {
      final lado = s.largura < s.altura ? s.largura : s.altura;
      final tam = c * (lado >= 3 ? 1.0 : 0.85);
      if (s.numero == m.salaPrincipal) {
        canvas.drawCircle(
          Offset(s.centroX * c, s.centroY * c),
          tam * 0.92,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = c * 0.09
            ..color = s.numero == salaAtual ? rubrica : tinta,
        );
      }
      _texto(
        canvas,
        '${s.numero}',
        Offset(s.centroX * c, s.centroY * c),
        tam,
        s.numero == salaAtual ? rubrica : tinta,
      );
    }
  }

  void _porta(Canvas canvas, PortaMapa p, double c, Paint parede, Paint traco) {
    // Batentes de parede nas pontas e a folha da porta no meio.
    const batente = 0.2;
    if (p.vertical) {
      final x = p.x * c, y = p.y * c;
      canvas.drawLine(Offset(x, y), Offset(x, y + c * batente), parede);
      canvas.drawLine(Offset(x, y + c * (1 - batente)), Offset(x, y + c), parede);
      final r = Rect.fromCenter(center: Offset(x, y + c / 2), width: c * 0.24, height: c * 0.56);
      canvas.drawRect(r, Paint()..color = chao);
      canvas.drawRect(r, traco);
    } else {
      final x = p.x * c, y = p.y * c;
      canvas.drawLine(Offset(x, y), Offset(x + c * batente, y), parede);
      canvas.drawLine(Offset(x + c * (1 - batente), y), Offset(x + c, y), parede);
      final r = Rect.fromCenter(center: Offset(x + c / 2, y), width: c * 0.56, height: c * 0.24);
      canvas.drawRect(r, Paint()..color = chao);
      canvas.drawRect(r, traco);
    }
  }

  void _texto(Canvas canvas, String t, Offset centro, double tam, Color cor, {Color? contorno}) {
    TextPainter montar(Paint? fundoTraco) => TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontFamily: AppFonts.display,
          fontSize: tam,
          fontWeight: FontWeight.w700,
          height: 1,
          color: fundoTraco == null ? cor : null,
          foreground: fundoTraco,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    if (contorno != null) {
      final tp = montar(Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tam * 0.28
        ..color = contorno);
      tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
    }
    final tp = montar(null);
    tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
  }

  void _pontilhar(Canvas canvas, MapaMasmorra m, double c) {
    final pontos = <double>[];
    const passos = 6;
    for (final k in m.piso) {
      final x = k % m.largura, y = k ~/ m.largura;
      if (m.temPiso(x + 1, y)) {
        for (var i = 1; i < passos; i++) {
          pontos.addAll([(x + 1) * c, (y + i / passos) * c]);
        }
      }
      if (m.temPiso(x, y + 1)) {
        for (var i = 1; i < passos; i++) {
          pontos.addAll([(x + i / passos) * c, (y + 1) * c]);
        }
      }
    }
    canvas.drawRawPoints(
      ui.PointMode.points,
      Float32List.fromList(pontos),
      Paint()
        ..color = corDaGrade
        ..strokeWidth = (c * 0.04).clamp(1.0, 4.0)
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(MapaPintor old) =>
      old.mapa != mapa ||
      old.salaAtual != salaAtual ||
      old.fundo != fundo ||
      old.revelarSecretas != revelarSecretas ||
      old.grade != grade;
}

/// Pixels por quadrado na imagem exportada: 70, menos em mapas grandes
/// para a imagem não passar de 4096 pixels de lado (limite de textura de
/// muitos celulares).
int pixelsPorQuadrado(MapaMasmorra m) {
  final maior = m.largura > m.altura ? m.largura : m.altura;
  final p = 4096 ~/ maior;
  return p < 70 ? p : 70;
}

/// A planta em PNG, com fundo de papel. [paraJogadores] esconde a porta
/// secreta e tira a grade pontilhada: é a imagem que vai para a mesa
/// virtual, que tem grade própria.
Future<Uint8List> mapaPng(
  MapaMasmorra m, {
  int? pixels,
  bool paraJogadores = false,
  bool? grade,
}) async {
  final ppq = pixels ?? pixelsPorQuadrado(m);
  final largura = m.largura * ppq, altura = m.altura * ppq;
  final gravador = ui.PictureRecorder();
  final canvas = Canvas(gravador);
  MapaPintor(
    m,
    revelarSecretas: !paraJogadores,
    grade: grade ?? !paraJogadores,
  ).paint(canvas, Size(largura.toDouble(), altura.toDouble()));
  final imagem = await gravador.endRecording().toImage(largura, altura);
  final dados = await imagem.toByteData(format: ui.ImageByteFormat.png);
  imagem.dispose();
  return dados!.buffer.asUint8List();
}
