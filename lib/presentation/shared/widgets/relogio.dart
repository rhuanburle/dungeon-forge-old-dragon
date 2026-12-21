import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../services/relogio_turnos.dart';
import '../../../theme/app_colors.dart';
import 'parchment.dart';
import 'secao_ativa.dart';

/// Relógio de turnos na tela (LB1 p.70-73): turno, tempo na masmorra, a
/// faixa de 24 turnos, luzes, descanso e os botões para passar o tempo.
class ControlesRelogio extends StatelessWidget {
  final RelogioTurnos relogio;

  /// Marcadores que vêm antes dos do relógio, como o de cômodos do Solo.
  final List<Widget> marcadores;

  final ValueChanged<bool> aoMudarBarulho;

  /// Nulo desliga os botões (aventura encerrada, nenhum cômodo ainda).
  final VoidCallback? aoPassar;
  final VoidCallback? aoDescansar;
  final ValueChanged<FonteDeLuz>? aoAcender;
  final ValueChanged<int>? aoApagar;

  /// Nulo quando não há o que desfazer.
  final VoidCallback? aoDesfazer;

  /// De onde sai o monstro errante, ex.: "tirado da coluna Encontros".
  final String origemDoErrante;

  /// Regras a mais da masmorra, ex.: a volta do dono de um covil.
  final List<String> regrasExtras;

  const ControlesRelogio({
    super.key,
    required this.relogio,
    required this.aoMudarBarulho,
    required this.aoPassar,
    required this.aoDescansar,
    required this.aoAcender,
    required this.aoApagar,
    required this.aoDesfazer,
    required this.origemDoErrante,
    this.marcadores = const [],
    this.regrasExtras = const [],
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final motivo = [
      if (relogio.luzes.isNotEmpty) 'luz acesa',
      if (relogio.barulho) 'barulho',
    ].join(' e ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final m in marcadores) Expanded(child: m),
            Expanded(child: Marcador('${relogio.turno}', 'turnos')),
            Expanded(child: Marcador(relogio.tempo, 'na masmorra')),
          ],
        ),
        const SizedBox(height: 8),
        FaixaDeTurnos(relogio: relogio),
        const SizedBox(height: 8),
        Text(relogio.situacao, style: tema.textTheme.bodyMedium),
        Text(
          'Próximo teste de errante no turno ${relogio.proximoTeste}: '
          '${relogio.chance}${motivo.isEmpty ? '' : ' ($motivo)'}.',
          style: tema.textTheme.bodyMedium,
        ),
        if (relogio.luzes.isNotEmpty) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < relogio.luzes.length; i++)
                InputChip(
                  label: Text(
                    '${relogio.luzes[i].fonte.nome}: '
                    '${relogio.luzes[i].restam} '
                    '${relogio.luzes[i].restam == 1 ? 'turno' : 'turnos'}',
                  ),
                  onDeleted: aoApagar == null ? null : () => aoApagar!(i),
                  deleteButtonTooltipMessage: 'Apagar',
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: aoPassar,
              icon: const Icon(Icons.hourglass_bottom, size: 18),
              label: const Text('Passar um turno'),
            ),
            OutlinedButton(
              onPressed: aoDescansar,
              child: const Text('Descansar um turno'),
            ),
            PopupMenuButton<FonteDeLuz>(
              enabled: aoAcender != null,
              tooltip: 'Acender uma luz',
              onSelected: (f) => aoAcender?.call(f),
              itemBuilder: (_) => [
                for (final f in FonteDeLuz.values)
                  PopupMenuItem(
                    value: f,
                    child: Text('${f.nome} (${f.turnos} turnos)'),
                  ),
              ],
              // Só a aparência: Tab, Enter e leitor de tela vão para o menu.
              child: Semantics(
                label: 'Acender luz',
                child: IgnorePointer(
                  child: ExcludeFocus(
                    child: ExcludeSemantics(
                      child: OutlinedButton.icon(
                        onPressed: aoAcender == null ? null : () {},
                        icon: const Icon(Icons.local_fire_department, size: 18),
                        label: const Text('Acender luz'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            TextButton.icon(
              onPressed: aoDesfazer,
              icon: const Icon(Icons.undo, size: 18),
              label: const Text('Desfazer'),
            ),
          ],
        ),
        CheckboxListTile(
          value: relogio.barulho,
          onChanged: (v) => aoMudarBarulho(v ?? false),
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Barulho alto'),
        ),
        for (final r in regrasExtras) ...[
          Text(r, style: tema.textTheme.bodyMedium),
          const SizedBox(height: 4),
        ],
        Text(
          'A cada 2 turnos, 1 em 1d6 de um monstro errante, ou 1-2 com luz '
          'acesa ou barulho alto, $origemDoErrante. Tocha dura 1 hora (6 '
          'turnos), lamparina e lanterna furta-fogo 4 horas (24); 1 turno de '
          'descanso a cada 5, ou o grupo fica exausto (LB1 p.70-73). '
          'Atalhos: T passa o turno, D descansa, Ctrl+Z desfaz.',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// As 24 divisões do relógio de turnos que o LB1 recomenda (p.72): os
/// turnos já passados, os de teste de errante, o fim de cada luz e o turno
/// em que o grupo deve descansar.
class FaixaDeTurnos extends StatelessWidget {
  final RelogioTurnos relogio;
  const FaixaDeTurnos({super.key, required this.relogio});

  static const _n = RelogioTurnos.divisoes;

  /// Primeiro turno da volta do relógio em que o grupo está.
  int get _inicio =>
      relogio.turno == 0 ? 1 : ((relogio.turno - 1) ~/ _n) * _n + 1;

  List<String> _notas(int t) {
    final r = relogio;
    return [
      if (t == r.turno) 'agora',
      if (t <= r.turno) 'passou',
      if (t > r.turno && t % RelogioTurnos.turnosEntreTestes == 0)
        'teste de errante',
      for (final l in r.luzes)
        if (t == r.turno + l.restam) '${l.fonte.minusculo} apaga',
      if (t == r.turnoDoDescanso) 'descansar',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final porLinha = c.maxWidth < 420 ? 12 : _n;
        const espaco = 3.0;
        final lado = ((c.maxWidth - espaco * (porLinha - 1)) / porLinha).clamp(
          8.0,
          30.0,
        );
        final inicio = _inicio;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: espaco,
              runSpacing: espaco,
              children: [
                for (var t = inicio; t < inicio + _n; t++)
                  _celula(t, lado, tema),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Turnos $inicio a ${inicio + _n - 1}. Ponto: teste de errante; '
              'traço laranja: uma luz apaga; borda verde: hora de descansar.',
              style: tema.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }

  Widget _celula(int t, double lado, ThemeData tema) {
    final notas = _notas(t);
    final passou = t <= relogio.turno;
    final agora = t == relogio.turno;
    final apaga = notas.any((n) => n.endsWith('apaga'));
    final descansar = t == relogio.turnoDoDescanso;
    final teste = t % RelogioTurnos.turnosEntreTestes == 0;
    final texto = 'Turno $t${notas.isEmpty ? '' : ': ${notas.join(', ')}'}';
    return Tooltip(
      message: texto,
      child: Semantics(
        label: texto,
        child: Container(
          width: lado,
          height: lado,
          decoration: BoxDecoration(
            color: agora
                ? AppColors.primary
                : passou
                ? AppColors.surfaceDark
                : AppColors.surface,
            border: Border.all(
              color: descansar ? AppColors.success : AppColors.border,
              width: descansar ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (lado >= 18)
                Text(
                  '$t',
                  style: tema.textTheme.bodySmall?.copyWith(
                    fontSize: 9,
                    height: 1,
                    color: agora ? AppColors.surface : AppColors.textTertiary,
                  ),
                ),
              if (teste)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: agora ? AppColors.surface : AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              if (apaga)
                Positioned(
                  left: 1,
                  right: 1,
                  bottom: 1,
                  child: Container(height: 3, color: AppColors.warning),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha fina com o relógio, presa ao pé da página para passar o turno sem
/// rolar até o painel.
class BarraDoRelogio extends StatelessWidget {
  final RelogioTurnos relogio;
  final VoidCallback? aoPassar;
  final VoidCallback? aoDesfazer;

  const BarraDoRelogio({
    super.key,
    required this.relogio,
    required this.aoPassar,
    required this.aoDesfazer,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final luzes = [
      for (final l in relogio.luzes) '${l.fonte.minusculo} ${l.restam}',
    ];
    final resumo = [
      'Turno ${relogio.turno}',
      relogio.tempo,
      ...luzes,
      if (relogio.exausto) 'exausto',
      'errante ${relogio.chance}',
    ].join(' · ');
    return Material(
      color: AppColors.surfaceLight,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  resumo,
                  style: tema.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: 'Desfazer',
                onPressed: aoDesfazer,
                icon: const Icon(Icons.undo),
              ),
              FilledButton(
                onPressed: aoPassar,
                child: const Text('Passar turno'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Atalhos de teclado do relógio: T passa o turno, D descansa, Ctrl+Z (ou
/// Cmd+Z) desfaz. Não age enquanto o Mestre digita num campo de texto.
///
/// Pede o foco ao abrir e cada vez que a seção volta à vista: sem isso,
/// os atalhos paravam depois de passar por outra seção.
class AtalhosDoRelogio extends StatefulWidget {
  final Widget child;
  final VoidCallback? aoPassar;
  final VoidCallback? aoDescansar;
  final VoidCallback? aoDesfazer;

  const AtalhosDoRelogio({
    super.key,
    required this.child,
    required this.aoPassar,
    required this.aoDescansar,
    required this.aoDesfazer,
  });

  @override
  State<AtalhosDoRelogio> createState() => _AtalhosDoRelogioState();
}

class _AtalhosDoRelogioState extends State<AtalhosDoRelogio> {
  final _foco = FocusNode(debugLabel: 'atalhos do relógio');
  bool? _ativa;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ativa = SecaoAtiva.de(context);
    if (ativa && _ativa == false) {
      // Depois do quadro: só então a seção deixa de estar escondida e
      // pode receber o foco.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _ativa == true && !_foco.hasFocus) _foco.requestFocus();
      });
    }
    _ativa = ativa;
  }

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  static bool _digitando() {
    final foco = FocusManager.instance.primaryFocus?.context;
    if (foco == null) return false;
    return foco.widget is EditableText ||
        foco.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  KeyEventResult _tecla(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || _digitando()) return KeyEventResult.ignored;
    final teclado = HardwareKeyboard.instance;
    final comando = teclado.isControlPressed || teclado.isMetaPressed;
    VoidCallback? acao;
    if (comando && e.logicalKey == LogicalKeyboardKey.keyZ) {
      acao = widget.aoDesfazer;
    } else if (!comando && !teclado.isAltPressed) {
      if (e.logicalKey == LogicalKeyboardKey.keyT) acao = widget.aoPassar;
      if (e.logicalKey == LogicalKeyboardKey.keyD) acao = widget.aoDescansar;
    }
    if (acao == null) return KeyEventResult.ignored;
    acao();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _foco,
    autofocus: true,
    onKeyEvent: _tecla,
    child: widget.child,
  );
}
