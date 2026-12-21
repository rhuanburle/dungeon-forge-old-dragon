import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/documento.dart';
import '../../../models/receita_mapa.dart';
import '../../../services/download/baixar.dart';
import '../../../services/exportacao.dart';
import '../../../services/mapa/mapa_masmorra.dart';
import '../../../services/mapa/mapa_vtt.dart';
import '../widgets/parchment.dart';
import 'mapa_pintor.dart';

/// Desenha a imagem do mapa; os testes trocam para segurar o download.
@visibleForTesting
Future<Uint8List> Function(MapaMasmorra mapa, {int? pixels, bool paraJogadores})
desenharMapaPng = mapaPng;

/// Entrega o arquivo ao navegador; os testes trocam para ler o que saiu.
@visibleForTesting
void Function(String nome, List<int> bytes, String tipo) entregarArquivo =
    baixarArquivo;

/// Planta da masmorra com zoom, toque nas salas e download.
class PainelMapa extends StatefulWidget {
  final ReceitaMapa receita;
  final String titulo;
  final int? salaAtual;
  final ValueChanged<int>? aoTocarSala;

  /// Sorteia outro traçado para as mesmas salas.
  final VoidCallback? aoRefazer;

  /// O Mestre mudou a iluminação da mesa virtual; nulo guarda só na tela.
  final ValueChanged<ReceitaMapa>? aoMudarReceita;

  /// Texto de cada sala pelo número, para o diário do Foundry. Só é lido
  /// na hora de baixar.
  final Map<int, Bloco> Function()? textoDasSalas;

  const PainelMapa({
    super.key,
    required this.receita,
    required this.titulo,
    this.salaAtual,
    this.aoTocarSala,
    this.aoRefazer,
    this.aoMudarReceita,
    this.textoDasSalas,
  });

  @override
  State<PainelMapa> createState() => _PainelMapaState();
}

class _PainelMapaState extends State<PainelMapa> {
  late MapaMasmorra _mapa = gerarMapaDe(widget.receita);
  final _zoom = TransformationController();
  bool _baixando = false;
  bool _ajudaAberta = false;
  late bool _escura = widget.receita.escura;
  late Set<int> _luzes = widget.receita.luzes.toSet();

  IluminacaoVtt get _iluminacao =>
      IluminacaoVtt(escura: _escura, salasComLuz: _luzes);

  void _mudarIluminacao({bool? escura, Set<int>? luzes}) {
    setState(() {
      _escura = escura ?? _escura;
      _luzes = luzes ?? _luzes;
    });
    widget.aoMudarReceita?.call(
      widget.receita.comIluminacao(
        escura: _escura,
        luzes: _luzes.toList()..sort(),
      ),
    );
  }

  @override
  void didUpdateWidget(PainelMapa old) {
    super.didUpdateWidget(old);
    final a = old.receita, b = widget.receita;
    if (a.semente != b.semente ||
        a.salas != b.salas ||
        a.porte != b.porte ||
        a.secretas.join(',') != b.secretas.join(',')) {
      _mapa = gerarMapaDe(b);
      _zoom.value = Matrix4.identity();
    }
    if (a.escura != b.escura || a.luzes.join(',') != b.luzes.join(',')) {
      _escura = b.escura;
      _luzes = b.luzes.toSet();
    }
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  Future<void> _baixar({required bool vtt, bool foundry = false}) async {
    // Tudo o que vai no arquivo é lido antes de desenhar a imagem: se o
    // Mestre gerar outra masmorra enquanto isso, o arquivo continua sendo
    // o da masmorra em que ele clicou.
    final mapa = _mapa;
    final titulo = widget.titulo;
    final iluminacao = _iluminacao;
    setState(() => _baixando = true);
    try {
      // Ainda antes do await, mas dentro do try: um erro aqui também vira
      // o aviso na tela.
      final salas = foundry
          ? widget.textoDasSalas?.call() ?? const <int, Bloco>{}
          : const <int, Bloco>{};
      final ppq = pixelsPorQuadrado(mapa);
      final png = await desenharMapaPng(
        mapa,
        pixels: ppq,
        paraJogadores: vtt || foundry,
      );
      if (foundry) {
        final texto = mapaFoundryTexto(
          mapa,
          titulo: titulo,
          png: png,
          pixelsPorQuadrado: ppq,
          iluminacao: iluminacao,
          salas: salas,
        );
        entregarArquivo(
          Exportacao.nomeArquivo('$titulo foundry', 'json'),
          utf8.encode(texto),
          'application/json',
        );
      } else if (vtt) {
        final texto = mapaUniversalVttTexto(
          mapa,
          png: png,
          pixelsPorQuadrado: ppq,
          iluminacao: iluminacao,
        );
        entregarArquivo(
          Exportacao.nomeArquivo(titulo, 'dd2vtt'),
          utf8.encode(texto),
          'application/json',
        );
      } else {
        entregarArquivo(
          Exportacao.nomeArquivo(titulo, 'png'),
          png,
          'image/png',
        );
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

  Future<void> _copiarMacro() async {
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      await Clipboard.setData(const ClipboardData(text: macroImportarFoundry));
    } catch (erro) {
      // O navegador pode negar a área de transferência (página sem foco,
      // permissão negada).
      debugPrint('Macro: $erro');
      mensageiro.showSnackBar(
        const SnackBar(
          content: Text(
            'O navegador não deixou copiar. Tente de novo com a página em '
            'foco.',
          ),
        ),
      );
      return;
    }
    mensageiro.showSnackBar(
      const SnackBar(
        content: Text(
          'Macro copiada. No Foundry, crie uma macro do tipo Script e cole.',
        ),
      ),
    );
  }

  /// Quanto, em pixels da tela, o toque pode cair fora da parede e ainda
  /// valer pela sala: no celular um quadrado tem poucos pixels, e a sala
  /// pequena some debaixo do dedo.
  static const _folgaDoToque = 24.0;

  void _toque(Offset local, double c) {
    final x = local.dx / c, y = local.dy / c;
    // Na caverna os retângulos das câmaras se cruzam: vale a de número
    // mais perto do toque.
    SalaMapa? melhor;
    var menor = double.infinity;
    for (final s in _mapa.salas) {
      if (x >= s.x && x < s.x + s.largura && y >= s.y && y < s.y + s.altura) {
        final d = (s.centroX - x).abs() + (s.centroY - y).abs();
        if (d < menor) {
          menor = d;
          melhor = s;
        }
      }
    }
    // Fora de todas: a sala com a parede mais perto, se estiver ao alcance
    // do dedo (a folga diminui quando o Mestre amplia o mapa).
    if (melhor == null) {
      final escala = _zoom.value.getMaxScaleOnAxis();
      final alcance = _folgaDoToque / (c * escala);
      menor = alcance;
      for (final s in _mapa.salas) {
        final dx = x < s.x
            ? s.x - x
            : (x > s.x + s.largura ? x - s.x - s.largura : 0.0);
        final dy = y < s.y
            ? s.y - y
            : (y > s.y + s.altura ? y - s.y - s.altura : 0.0);
        final d = dx > dy ? dx : dy;
        if (d <= menor) {
          menor = d;
          melhor = s;
        }
      }
    }
    if (melhor != null) widget.aoTocarSala?.call(melhor.numero);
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
              final c = [
                box.maxWidth / m.largura,
                alturaMax / m.altura,
              ].reduce((a, b) => a < b ? a : b);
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
                  onPressed: _baixando ? null : widget.aoRefazer,
                  child: const Text('Outro traçado'),
                ),
              _MenuBaixar(
                baixando: _baixando,
                aoBaixarImagem: () => _baixar(vtt: false),
                aoBaixarVtt: () => _baixar(vtt: true),
                aoBaixarFoundry: () => _baixar(vtt: true, foundry: true),
                aoCopiarMacro: _copiarMacro,
              ),
            ],
          ),
          if (_baixando) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  'Desenhando o mapa para baixar…',
                  style: tema.textTheme.bodyMedium,
                ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          SwitchListTile(
            value: _escura,
            onChanged: (v) => _mudarIluminacao(escura: v),
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Masmorra escura na mesa virtual'),
            subtitle: const Text(
              'Sem luz ambiente: iluminam as tochas dos personagens e as salas '
              'marcadas abaixo.',
            ),
          ),
          if (_escura) ...[
            Text(
              'Salas com uma tocha acesa (${raioDaTochaEmMetros.toStringAsFixed(0)} m '
              'de luz, LB1 p.70):',
              style: tema.textTheme.bodyMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in _mapa.salas)
                  FilterChip(
                    label: Text('${s.numero}'),
                    selected: _luzes.contains(s.numero),
                    tooltip: 'Luz na sala ${s.numero}',
                    onSelected: (v) => _mudarIluminacao(
                      luzes: v
                          ? {..._luzes, s.numero}
                          : ({..._luzes}..remove(s.numero)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text(
            '${_mapa.salaPrincipal == null ? '' : 'O anel marca a sala '
                      'principal, onde o grupo pode achar o Líder. '}'
            'Cada quadrado vale ${_metros(metrosPorQuadrado)} m.',
            style: tema.textTheme.bodySmall,
          ),
          // Um botão simples no lugar do ExpansionTile: abre o passo a
          // passo sem trazer outro widget para o pacote do site.
          TextButton.icon(
            onPressed: () => setState(() => _ajudaAberta = !_ajudaAberta),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: Icon(
              _ajudaAberta ? Icons.expand_less : Icons.expand_more,
              size: 20,
            ),
            label: const Text('Como levar para a mesa virtual'),
          ),
          if (_ajudaAberta)
            Text(
              'O arquivo .dd2vtt leva a imagem, as paredes, as portas, as '
              'colunas e as luzes; no Foundry, importe com o módulo Universal '
              'Battlemap Importer, e a porta secreta vem como parede até o '
              'grupo encontrá-la. Para o Foundry (v12 a v14) sem módulo: na '
              'primeira vez, escolha "Copiar macro do Foundry" no menu Baixar '
              'e cole numa macro nova do tipo Script. A cada mapa, execute a '
              'macro e escolha o arquivo de "Para o Foundry": ela cria a cena '
              'na medida de quadrado do seu mundo, com a porta secreta já como '
              'porta secreta, e um diário com o texto de cada sala, ligado a um '
              'alfinete no mapa. Diário e alfinetes ficam só para o Mestre.',
              style: tema.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

enum _Saida { imagem, vtt, foundry, macro }

/// Os quatro jeitos de levar o mapa embora, num botão só (o mesmo menu do
/// "Acender luz" no relógio).
class _MenuBaixar extends StatelessWidget {
  final bool baixando;
  final VoidCallback aoBaixarImagem;
  final VoidCallback aoBaixarVtt;
  final VoidCallback aoBaixarFoundry;
  final VoidCallback aoCopiarMacro;

  const _MenuBaixar({
    required this.baixando,
    required this.aoBaixarImagem,
    required this.aoBaixarVtt,
    required this.aoBaixarFoundry,
    required this.aoCopiarMacro,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_Saida>(
      enabled: !baixando,
      tooltip: 'Baixar o mapa',
      onSelected: (s) => switch (s) {
        _Saida.imagem => aoBaixarImagem(),
        _Saida.vtt => aoBaixarVtt(),
        _Saida.foundry => aoBaixarFoundry(),
        _Saida.macro => aoCopiarMacro(),
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _Saida.imagem,
          child: Text('Imagem do mapa (PNG)'),
        ),
        PopupMenuItem(
          value: _Saida.vtt,
          child: Text('Para mesa virtual (.dd2vtt)'),
        ),
        PopupMenuItem(
          value: _Saida.foundry,
          child: Text('Para o Foundry (.json)'),
        ),
        PopupMenuDivider(),
        PopupMenuItem(
          value: _Saida.macro,
          child: Text('Copiar macro do Foundry'),
        ),
      ],
      // O botão é só a aparência: toque, Tab, Enter e leitor de tela vão
      // para o PopupMenuButton, que abre o menu.
      child: Semantics(
        label: 'Baixar',
        child: IgnorePointer(
          child: ExcludeFocus(
            child: ExcludeSemantics(
              child: OutlinedButton.icon(
                onPressed: baixando ? null : () {},
                icon: const Icon(Icons.download, size: 18),
                label: const Text('Baixar'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "1,5" em vez de "1.5".
String _metros(double m) => m == m.roundToDouble()
    ? m.toStringAsFixed(0)
    : m.toString().replaceAll('.', ',');
