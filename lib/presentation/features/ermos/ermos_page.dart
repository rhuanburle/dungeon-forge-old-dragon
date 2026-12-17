import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/exploration_enums.dart';
import '../../../models/documento.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'ermos_achados.dart';
import 'ermos_documento.dart';
import 'widgets/diario_hex.dart';
import 'widgets/ficha_achado.dart';
import 'widgets/painel_hex.dart';

class ErmosPage extends StatefulWidget {
  const ErmosPage({super.key});

  @override
  State<ErmosPage> createState() => _ErmosPageState();
}

class _ErmosPageState extends State<ErmosPage> {
  static const _limiteDiario = 12;

  final _gerador = GeradorDeAchados();

  HexTerrain _terreno = HexTerrain.forest;
  bool _selvagem = true;
  bool _comRio = false;

  /// Último Hex explorado, mesmo quando não revelou nada.
  HexExplorado? _hexAtual;

  /// O que está na ficha: vem de uma exploração ou de um atalho.
  Achado? _achado;

  final List<HexExplorado> _diario = [];
  int _contador = 0;

  void _explorar() {
    final hex = _gerador.explorar(
      numero: ++_contador,
      terreno: _terreno,
      selvagem: _selvagem,
      comRio: _comRio,
    );
    setState(() {
      _hexAtual = hex;
      _achado = hex.achado;
      _diario.insert(0, hex);
      if (_diario.length > _limiteDiario) _diario.removeLast();
    });
  }

  void _gerarDireto(DiscoveryType tipo) {
    setState(() {
      _hexAtual = null;
      _achado = _gerador.gerar(tipo, _terreno, comRio: _comRio);
    });
  }

  void _seguir() => setState(() => _gerador.seguir(_achado!));

  void _abrir(HexExplorado h) => setState(() {
    _hexAtual = h;
    _achado = h.achado;
  });

  Documento _documento() =>
      ermosParaDocumento(_achado, _diario, explorados: _contador);

  @override
  Widget build(BuildContext context) {
    final temAlgo = _achado != null || _diario.isNotEmpty;
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaErmos,
        titulo: 'Ermos',
        abertura:
            'O grupo entra no Hex e procura. Uma chance em 1d6 de achar '
            'algo, e as tabelas do Guia de Campanha Ermos dizem o quê.',
        acoes: [
          FilledButton(
            onPressed: _explorar,
            child: const Text('Explorar o hexágono'),
          ),
          if (temAlgo)
            AcoesDocumento(secao: Secao.ermos, documento: _documento),
        ],
      ),
      corpo: LayoutBuilder(
        builder: (context, c) {
          final controles = Column(
            children: [
              PainelHex(
                terreno: _terreno,
                selvagem: _selvagem,
                comRio: _comRio,
                aoMudarTerreno: (t) => setState(() => _terreno = t),
                aoMudarSelvagem: (v) => setState(() => _selvagem = v),
                aoMudarRio: (v) => setState(() => _comRio = v),
                aoExplorar: _explorar,
              ),
              const SizedBox(height: 16),
              GeradoresDiretos(aoGerar: _gerarDireto),
            ],
          );
          final resultado = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _resultado(),
              if (_diario.isNotEmpty) ...[
                const SizedBox(height: 24),
                DiarioHex(
                  hexes: _diario,
                  limite: _limiteDiario,
                  aoAbrir: _abrir,
                ),
              ],
            ],
          );
          if (c.maxWidth < 900) {
            return Column(
              children: [controles, const SizedBox(height: 24), resultado],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 340, child: controles),
              const SizedBox(width: 24),
              Expanded(child: resultado),
            ],
          );
        },
      ),
    );
  }

  Widget _resultado() {
    final achado = _achado;
    if (achado != null) {
      return FichaAchado(
        achado: achado,
        hex: identical(_hexAtual?.achado, achado) ? _hexAtual : null,
        aoSeguir: achado.curso == null || achado.encerrado ? null : _seguir,
      );
    }
    final hex = _hexAtual;
    if (hex != null) {
      return Painel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hex ${hex.numero}, ${noTerreno(hex.terreno)}',
              style: AppTheme.display(15, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text('Nada à vista', style: AppTheme.display(30)),
            const SizedBox(height: 6),
            const Fio(largura: 72),
            const SizedBox(height: 10),
            Text(
              '${hex.teste.tabela} ${hex.teste.texto}. O grupo vasculha o '
              'Hex e segue viagem sem achar nada.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }
    return Painel(
      child: Vazio(
        imagem: Ilustracoes.dados,
        texto: 'Escolha o terreno do Hex e explore.',
        acao: FilledButton(
          onPressed: _explorar,
          child: const Text('Explorar o hexágono'),
        ),
      ),
    );
  }
}
