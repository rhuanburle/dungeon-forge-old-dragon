import 'dart:convert';

import 'package:flutter/material.dart';

import '../../../models/receita_mapa.dart';
import '../../../services/download/baixar.dart';
import '../../../services/exportacao.dart';
import '../../../services/mapa/mapa_masmorra.dart';
import '../../../services/mapa/mapa_vtt.dart';
import '../widgets/parchment.dart';
import 'mapa_pintor.dart';

/// Planta da masmorra com zoom, toque nas salas e download.
class PainelMapa extends StatefulWidget {
  final ReceitaMapa receita;
  final String titulo;
  final int? salaAtual;
  final ValueChanged<int>? aoTocarSala;

  /// Sorteia outro traçado para as mesmas salas.
  final VoidCallback? aoRefazer;

  const PainelMapa({
    super.key,
    required this.receita,
    required this.titulo,
    this.salaAtual,
    this.aoTocarSala,
    this.aoRefazer,
  });

  @override
  State<PainelMapa> createState() => _PainelMapaState();
}

class _PainelMapaState extends State<PainelMapa> {
  late MapaMasmorra _mapa = gerarMapaDe(widget.receita);
  final _zoom = TransformationController();
  bool _baixando = false;

  @override
  void didUpdateWidget(PainelMapa old) {
    super.didUpdateWidget(old);
    final a = old.receita, b = widget.receita;
    if (a.semente != b.semente || a.salas != b.salas || a.porte != b.porte ||
        a.secretas.join(',') != b.secretas.join(',')) {
      _mapa = gerarMapaDe(b);
      _zoom.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _baixar({required bool vtt}) async {
    setState(() => _baixando = true);
    try {
      final ppq = pixelsPorQuadrado(_mapa);
      final png = await mapaPng(_mapa, pixels: ppq, paraJogadores: vtt);
      if (vtt) {
        final texto = mapaUniversalVttTexto(_mapa, png: png, pixelsPorQuadrado: ppq);
        baixarArquivo(
          Exportacao.nomeArquivo(widget.titulo, 'dd2vtt'),
          utf8.encode(texto),
          'application/json',
        );
      } else {
        baixarArquivo(Exportacao.nomeArquivo(widget.titulo, 'png'), png, 'image/png');
      }
    } catch (erro) {
      debugPrint('Mapa: $erro');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não deu para baixar o mapa.')),
        );
      }
    } finally {
      if (mounted) setState(() => _baixando = false);
    }
  }

  void _toque(Offset local, double c) {
    final x = local.dx / c, y = local.dy / c;
    for (final s in _mapa.salas) {
      if (x >= s.x && x < s.x + s.largura && y >= s.y && y < s.y + s.altura) {
        widget.aoTocarSala?.call(s.numero);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final m = _mapa;
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(
            'Mapa',
            subtitulo: widget.aoTocarSala == null
                ? 'Arraste e use a roda do mouse ou dois dedos para ampliar.'
                : 'Toque numa sala para marcar onde o grupo está.',
          ),
          LayoutBuilder(
            builder: (context, box) {
              final alturaMax = box.maxWidth < 600 ? 420.0 : 560.0;
              final c = [box.maxWidth / m.largura, alturaMax / m.altura]
                  .reduce((a, b) => a < b ? a : b);
              final tamanho = Size(m.largura * c, m.altura * c);
              return ClipRect(
                child: Container(
                  color: MapaPintor.papel,
                  width: box.maxWidth,
                  height: tamanho.height,
                  child: InteractiveViewer(
                    transformationController: _zoom,
                    maxScale: 8,
                    child: Center(
                      child: GestureDetector(
                        onTapUp: widget.aoTocarSala == null
                            ? null
                            : (d) => _toque(d.localPosition, c),
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: tamanho,
                            painter: MapaPintor(m, salaAtual: widget.salaAtual),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (widget.aoRefazer != null)
                OutlinedButton(
                  onPressed: widget.aoRefazer,
                  child: const Text('Outro traçado'),
                ),
              OutlinedButton(
                onPressed: _baixando ? null : () => _baixar(vtt: false),
                child: const Text('Baixar imagem'),
              ),
              OutlinedButton(
                onPressed: _baixando ? null : () => _baixar(vtt: true),
                child: const Text('Baixar para mesa virtual'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_mapa.salaPrincipal == null ? '' : 'O anel marca a sala '
                'principal, onde o grupo pode achar o Líder. '}'
            'O arquivo .dd2vtt leva a imagem, as paredes e as portas. No '
            'Foundry, importe com o módulo Universal Battlemap Importer. '
            'A porta secreta vem como parede, até o grupo encontrá-la.',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
