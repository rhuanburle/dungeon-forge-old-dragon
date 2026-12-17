import 'package:flutter/material.dart';

import '../../../services/relogio_turnos.dart';
import 'parchment.dart';

/// Relógio de turnos na tela (LB1 p.72-73): turno, tempo na masmorra, luz,
/// descanso e os botões para passar o tempo.
class ControlesRelogio extends StatelessWidget {
  final RelogioTurnos relogio;

  /// Marcadores que vêm antes dos do relógio, como o de cômodos do Solo.
  final List<Widget> marcadores;

  final bool luzOuBarulho;
  final ValueChanged<bool> aoMudarLuz;

  /// Nulo desliga os botões (aventura encerrada, nenhum cômodo ainda).
  final VoidCallback? aoPassar;
  final VoidCallback? aoDescansar;
  final VoidCallback? aoAcenderTocha;
  final VoidCallback? aoAcenderLanterna;

  /// De onde sai o monstro errante, ex.: "tirado da coluna Encontros".
  final String origemDoErrante;

  const ControlesRelogio({
    super.key,
    required this.relogio,
    required this.luzOuBarulho,
    required this.aoMudarLuz,
    required this.aoPassar,
    required this.aoDescansar,
    required this.aoAcenderTocha,
    required this.aoAcenderLanterna,
    required this.origemDoErrante,
    this.marcadores = const [],
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final chance = luzOuBarulho ? '1-2 em 1d6' : '1 em 1d6';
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
        const SizedBox(height: 4),
        Text(relogio.situacao, style: tema.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: aoPassar,
              child: const Text('Passar um turno'),
            ),
            TextButton(
              onPressed: aoDescansar,
              child: const Text('Descansar um turno'),
            ),
            TextButton(
              onPressed: aoAcenderTocha,
              child: const Text('Acender tocha'),
            ),
            TextButton(
              onPressed: aoAcenderLanterna,
              child: const Text('Acender lanterna'),
            ),
          ],
        ),
        CheckboxListTile(
          value: luzOuBarulho,
          onChanged: (v) => aoMudarLuz(v ?? false),
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Tochas acesas ou barulho'),
        ),
        Text(
          'A cada 2 turnos, $chance de um monstro errante, $origemDoErrante. '
          'Tocha dura 6 turnos, lanterna 24; 1 turno de descanso a cada 5, '
          'ou o grupo fica exausto (LB1 p.72-73).',
          style: tema.textTheme.bodySmall,
        ),
      ],
    );
  }
}
