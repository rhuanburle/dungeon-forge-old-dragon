import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/urban_enums.dart';
import '../../../services/urban/urbancrawl.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

/// Status escritos como "3, 2, 4"; só valem de 1 a 5.
List<int> lerStatus(String texto) => [
  for (final m in RegExp(r'\d+').allMatches(texto))
    if (int.parse(m.group(0)!) case final n when n >= 1 && n <= 5) n,
];

/// Trajetos, exploração e atalhos pela cidade (pp. 96–101).
class CartaoUrbancrawl extends StatefulWidget {
  /// Evento de rua no distrito, do gerador que já existe.
  final Ficha Function(StatusDistrito, PeriodoDoDia) evento;

  /// Um reconhecimento de galeria, para o atalho pelos esgotos.
  final Ficha Function() galeria;
  final DiceRoller? dados;

  const CartaoUrbancrawl({
    super.key,
    required this.evento,
    required this.galeria,
    this.dados,
  });

  @override
  State<CartaoUrbancrawl> createState() => _CartaoUrbancrawlState();
}

class _CartaoUrbancrawlState extends State<CartaoUrbancrawl> {
  late final _crawl = Urbancrawl(
    dados: widget.dados,
    evento: (s) => widget.evento(s, _periodo),
    galeria: widget.galeria,
  );
  final _campoStatus = TextEditingController(text: '3, 2, 4');
  PeriodoDoDia _periodo = PeriodoDoDia.dia;
  CaminhoUrbano _caminho = CaminhoUrbano.ruas;
  int _hexagonos = 3;
  int _naoLadroes = 0;
  StatusDistrito _explorado = StatusDistrito.status3;
  bool _ladraoOuBardo = false;
  List<Ficha>? _fichas;

  @override
  void dispose() {
    _campoStatus.dispose();
    super.dispose();
  }

  List<int> get _status {
    final s = lerStatus(_campoStatus.text);
    return s.isEmpty ? [3] : s;
  }

  @override
  Widget build(BuildContext context) {
    final c = _crawl;
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Urbancrawl',
      fonte: 'Pontos, rotas, atalhos e tempo, p. 96 a 101',
      controles: [
        Text(
          'Relógio: ${c.turnos} ${c.turnos == 1 ? 'turno' : 'turnos'} '
          '(${tempoDeTurnos(c.turnos)}).',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        Seletor<PeriodoDoDia>(
          rotulo: 'Período',
          valor: _periodo,
          opcoes: PeriodoDoDia.values,
          nome: (p) => p.rotulo,
          aoMudar: (v) => setState(() => _periodo = v),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _campoStatus,
          decoration: const InputDecoration(
            labelText: 'Status dos distritos do trajeto',
            helperText: 'De 1 a 5, como 3, 2, 4',
          ),
        ),
        const SizedBox(height: 10),
        Seletor<CaminhoUrbano>(
          rotulo: 'Caminho',
          valor: _caminho,
          opcoes: CaminhoUrbano.values,
          nome: (c) => c.rotulo,
          aoMudar: (v) => setState(() => _caminho = v),
        ),
        Contador(
          texto: 'Hexágonos do trajeto: $_hexagonos',
          valor: _hexagonos,
          minimo: 1,
          maximo: 30,
          oQue: 'hexágonos do trajeto',
          aoMudar: (v) => setState(() => _hexagonos = v),
        ),
        if (_caminho == CaminhoUrbano.atalhoTelhados)
          Contador(
            texto: 'Não ladrões no grupo: $_naoLadroes',
            valor: _naoLadroes,
            maximo: 20,
            oQue: 'não ladrões no grupo',
            aoMudar: (v) => setState(() => _naoLadroes = v),
          ),
        const Divider(height: 24),
        Seletor<StatusDistrito>(
          rotulo: 'Distrito explorado',
          valor: _explorado,
          opcoes: StatusDistrito.values,
          nome: (s) => s.rotulo,
          aoMudar: (v) => setState(() => _explorado = v),
        ),
        ChaveRotulada(
          'Ladrão ou bardo procura o atalho',
          _ladraoOuBardo,
          (v) => setState(() => _ladraoOuBardo = v),
        ),
      ],
      botoes: {
        'Percorrer trajeto': () => setState(
          () => _fichas = c.trajeto(
            status: _status,
            hexagonos: _hexagonos,
            caminho: _caminho,
            naoLadroes: _naoLadroes,
          ),
        ),
        'Explorar um turno': () =>
            setState(() => _fichas = c.explorar(_explorado)),
        if (!c.ponto.exaurido)
          'Abrir atalho': () => setState(
            () => _fichas = [
              c.abrirAtalho(
                distritos: _status.length,
                ladraoOuBardo: _ladraoOuBardo,
              ),
            ],
          ),
        'Outro ponto': () => setState(() {
          c.novoPonto();
          _fichas = null;
        }),
        'Zerar o relógio': () => setState(c.zerarRelogio),
      },
      resultados: _fichas,
      documento: (rs) => documentoDeFichas(
        nome: 'Urbancrawl',
        subtitulo: 'Urbancrawl, Guia de Campanha Urbana',
        fichas: rs,
      ),
    );
  }
}
