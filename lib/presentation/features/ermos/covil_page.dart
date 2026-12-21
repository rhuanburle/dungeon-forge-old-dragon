import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../enums/exploration_enums.dart';
import '../../../models/documento.dart';
import '../../../models/receita_mapa.dart';
import '../../../services/mapa/mapa_vtt.dart';
import '../../../services/relogio_turnos.dart';
import '../../../services/sessao_service.dart';
import '../../../theme/app_colors.dart';
import '../../shared/mapa/painel_mapa.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/duas_colunas.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import '../../shared/widgets/relogio.dart';
import '../../../services/exploration/achados.dart';

/// Chance em 1d6, a cada turno, de o dono (ou a outra metade dos
/// monstros) voltar ao covil (Tabela 4.13, Guia Ermos p. 55). Nula quando
/// ninguém volta: covil abandonado ou ocupado por inteiro.
int? chanceDeVolta(LairOccupation? o) => switch (o) {
  LairOccupation.empty || LairOccupation.halfOccupied => 1,
  LairOccupation.halfOccupiedNests => 2,
  _ => null,
};

/// Um covil dos Ermos explorado como masmorra: a planta de cada nível, as
/// salas ou câmaras, o relógio de turnos e a volta de quem mora ali.
class CovilPage extends StatefulWidget {
  final Achado achado;
  final Random? sorteio;

  const CovilPage({super.key, required this.achado, this.sorteio});

  static const chaveSessao = 'covil';

  /// O covil da última sessão, para o endereço `/ermos/covil` abrir de
  /// novo depois de recarregar a página. Nulo se não há um que abra.
  static Achado? achadoGuardado() {
    final j = SessaoService.instance.ler(chaveSessao);
    if (j == null) return null;
    try {
      return Achado.fromJson(Map<String, dynamic>.from(j['achado'] as Map));
    } catch (erro) {
      debugPrint('Covil: $erro');
      return null;
    }
  }

  @override
  State<CovilPage> createState() => _CovilPageState();
}

class _CovilPageState extends State<CovilPage> {
  late final Random _sorteio = widget.sorteio ?? Random();
  late final List<ReceitaMapa> _plantas = List.of(widget.achado.plantas);
  int _nivel = 0;
  int _salaAtual = 1;

  RelogioTurnos _relogio = RelogioTurnos();
  final List<String> _registro = [];
  final _desfazer = PilhaDesfazer<(RelogioTurnos, List<String>, bool)>();

  /// O dono ou a outra metade já voltou: não se rola mais.
  bool _voltou = false;

  Achado get _a => widget.achado;

  /// O mesmo covil abre como estava (relógio, nível, sala, iluminação);
  /// outro covil começa do zero e toma o lugar na sessão.
  @override
  void initState() {
    super.initState();
    final guardada = SessaoService.instance.ler(CovilPage.chaveSessao);
    if (guardada != null &&
        jsonEncode(guardada['achado']) == jsonEncode(_a.toJson()) &&
        !_restaurar(guardada)) {
      SessaoService.instance.guardarAnterior(CovilPage.chaveSessao);
    }
    _gravarSessao();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _gravarSessao();
  }

  void _gravarSessao() =>
      SessaoService.instance.gravar(CovilPage.chaveSessao, {
        'achado': _a.toJson(),
        'plantas': [for (final p in _plantas) p.toJson()],
        'nivel': _nivel,
        'salaAtual': _salaAtual,
        'relogio': _relogio.toJson(),
        'registro': _registro,
        'voltou': _voltou,
      });

  bool _restaurar(Map<String, dynamic> j) {
    try {
      final plantas = [
        for (final p in j['plantas'] as List)
          ReceitaMapa.fromJson(Map<String, dynamic>.from(p as Map)),
      ];
      final nivel = j['nivel'] as int;
      final sala = j['salaAtual'] as int;
      if (plantas.length != _plantas.length ||
          nivel < 0 ||
          nivel >= plantas.length ||
          sala < 1) {
        return false;
      }
      final relogio = RelogioTurnos.fromJson(
        Map<String, dynamic>.from(j['relogio'] as Map),
      );
      final registro = [for (final r in j['registro'] as List) r as String];
      final voltou = j['voltou'] as bool;
      _plantas
        ..clear()
        ..addAll(plantas);
      _nivel = nivel;
      _salaAtual = sala;
      _relogio = relogio;
      _registro
        ..clear()
        ..addAll(registro);
      _voltou = voltou;
      return true;
    } catch (erro) {
      debugPrint('Sessão do covil: $erro');
      return false;
    }
  }
  bool get _caverna => _plantas.isNotEmpty && _plantas.first.caverna;
  int? get _chance => chanceDeVolta(_a.ocupacao);

  String get _quemVolta => _a.ocupacao == LairOccupation.empty
      ? 'o dono'
      : 'a outra metade dos monstros';

  void _guardar() =>
      _desfazer.guardar((_relogio.copia(), List.of(_registro), _voltou));

  void _desfazerTurno() {
    final antes = _desfazer.voltar();
    if (antes == null) return;
    setState(() {
      _relogio = antes.$1;
      _registro
        ..clear()
        ..addAll(antes.$2);
      _voltou = antes.$3;
    });
  }

  void _anotar(String t) {
    _registro.insert(0, t);
    if (_registro.length > 8) _registro.removeLast();
  }

  /// Um turno: o teste de errante a cada 2 (LB1 p.72) e, a cada turno, a
  /// chance de quem mora no covil voltar (Tabela 4.13).
  void _passar({bool descanso = false}) {
    _guardar();
    setState(() {
      final t = _relogio.passar(descanso: descanso);
      final partes = <String>[];
      if (t.teste) {
        final d = _sorteio.nextInt(6) + 1;
        partes.add(
          t.errante(d)
              ? '${t.chance}, saiu $d: monstro errante!'
              : '${t.chance}, saiu $d: nada se move.',
        );
      }
      final chance = _chance;
      if (chance != null && !_voltou) {
        final d = _sorteio.nextInt(6) + 1;
        final rotulo = chance == 1 ? '1 em 1d6' : '1-$chance em 1d6';
        if (d <= chance) {
          _voltou = true;
          partes.add('Volta ao covil, $rotulo, saiu $d: $_quemVolta chega!');
        } else {
          partes.add('Volta ao covil, $rotulo, saiu $d: ninguém chega.');
        }
      }
      partes.addAll(t.avisos);
      _anotar(
        partes.isEmpty
            ? '${t.rotulo}: nada se move.'
            : '${t.rotulo}: ${partes.join(' ')}',
      );
    });
  }

  void _acender(FonteDeLuz f) {
    _guardar();
    setState(() {
      _relogio.acender(f);
      _anotar('${f.nome} acesa: ${f.turnos} turnos de luz.');
    });
  }

  void _apagar(int i) {
    _guardar();
    setState(() {
      final luz = _relogio.luzes[i];
      _relogio.apagar(i);
      _anotar('${luz.fonte.comArtigo} foi apagada antes da hora.');
    });
  }

  /// Linhas das salas (masmorra, por nível) ou das câmaras (caverna).
  List<String> get _linhas {
    final bloco = _a.blocos
        .where((b) => b.titulo == 'Salas' || b.titulo == 'Câmaras')
        .firstOrNull;
    if (bloco == null) return const [];
    if (_caverna) {
      return [
        for (final p in bloco.paragrafos)
          if (!p.contains('por explorar')) p,
      ];
    }
    final prefixo = 'Nível ${_nivel + 1}, ';
    return [
      for (final p in bloco.paragrafos)
        if (p.startsWith(prefixo)) p.substring(prefixo.length),
    ];
  }

  Documento _documento() => Documento(
    titulo: _a.titulo,
    subtitulo: '${_a.resumo} Covil dos Ermos.',
    blocos: _a.blocos,
    mapa: _plantas.first,
  );

  @override
  Widget build(BuildContext context) {
    final desfazer = _desfazer.vazia ? null : _desfazerTurno;
    return Scaffold(
      appBar: AppBar(title: Text(_a.titulo)),
      body: AtalhosDoRelogio(
        aoPassar: _passar,
        aoDescansar: () => _passar(descanso: true),
        aoDesfazer: desfazer,
        child: Pagina(
          rodape: BarraDoRelogio(
            relogio: _relogio,
            aoPassar: _passar,
            aoDesfazer: desfazer,
          ),
          capa: CapaPagina(
            imagem: _a.imagem,
            titulo: _caverna ? 'Caverna' : 'Masmorra',
            abertura:
                '${_a.resumo}'
                '${_a.ocupacao == null ? '' : ' ${_a.ocupacao!.description}.'}'
                ' A planta segue as medidas e as ligações sorteadas no Guia '
                'de Campanha Ermos; o traçado é do Dungeon Forge.',
            acoes: [AcoesDocumento(secao: Secao.ermos, documento: _documento)],
          ),
          corpo: Builder(
            builder: (context) {
              final lateral = Column(
                children: [
                  _painelRelogio(desfazer),
                  const SizedBox(height: 16),
                  _painelSalas(),
                ],
              );
              final mapa = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_plantas.length > 1) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _plantas.length; i++)
                          ChoiceChip(
                            label: Text('Nível ${i + 1}'),
                            selected: _nivel == i,
                            onSelected: (_) => setState(() {
                              _nivel = i;
                              _salaAtual = 1;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  PainelMapa(
                    key: ValueKey(_nivel),
                    receita: _plantas[_nivel],
                    titulo: _plantas.length > 1
                        ? '${_a.titulo} nível ${_nivel + 1}'
                        : _a.titulo,
                    salaAtual: _salaAtual,
                    aoTocarSala: (n) => setState(() => _salaAtual = n),
                    aoMudarReceita: (r) => setState(() => _plantas[_nivel] = r),
                    textoDasSalas: () =>
                        salasDoDocumento(_a.blocos, nivel: _nivel + 1),
                  ),
                  if (!_caverna) ...[
                    const SizedBox(height: 8),
                    Text(
                      'A Tabela 4.15 não dá medidas: as salas têm tamanhos '
                      'nossos, e os corredores em curva aparecem retos.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              );
              return DuasColunas(
                larguraLateral: 360,
                lateralADireita: true,
                lateral: lateral,
                principal: mapa,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _painelRelogio(VoidCallback? desfazer) {
    final tema = Theme.of(context);
    final chance = _chance;
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('Relógio de turnos'),
          ControlesRelogio(
            relogio: _relogio,
            aoMudarBarulho: (v) {
              _guardar();
              setState(() => _relogio.barulho = v);
            },
            aoPassar: _passar,
            aoDescansar: () => _passar(descanso: true),
            aoAcender: _acender,
            aoApagar: _apagar,
            aoDesfazer: desfazer,
            origemDoErrante: 'à escolha do Mestre',
            regrasExtras: [
              if (chance != null)
                _voltou
                    ? '${_quemVolta[0].toUpperCase()}${_quemVolta.substring(1)} '
                          'já voltou ao covil.'
                    : 'A cada turno, com ${chance == 1 ? '1' : '1-$chance'} '
                          'em 1d6, $_quemVolta volta ao covil (Guia Ermos, '
                          'Tabela 4.13).',
            ],
          ),
          if (_registro.isNotEmpty) ...[
            const Divider(),
            for (final t in _registro)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(t, style: tema.textTheme.bodyMedium),
              ),
          ],
        ],
      ),
    );
  }

  Widget _painelSalas() {
    final tema = Theme.of(context);
    final linhas = _linhas;
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(
            _caverna ? 'Câmaras' : 'Salas do nível ${_nivel + 1}',
            subtitulo:
                'Toque numa delas, ou no mapa, para marcar onde o '
                'grupo está.',
          ),
          for (var i = 0; i < linhas.length; i++)
            InkWell(
              onTap: () => setState(() => _salaAtual = i + 1),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
                color: _salaAtual == i + 1 ? AppColors.surfaceLight : null,
                child: Text(
                  linhas[i],
                  style: tema.textTheme.bodyMedium?.copyWith(
                    color: _salaAtual == i + 1 ? AppColors.primary : null,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
