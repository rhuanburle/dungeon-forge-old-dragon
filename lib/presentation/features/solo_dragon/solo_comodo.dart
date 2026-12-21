import 'package:flutter/material.dart';

import '../../../constants/image_path.dart';
import '../../../data/monstros_lb3.dart';
import '../../../services/solo_dragon/solo_dragon_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/parchment.dart';
import 'solo_sessao.dart';
import 'solo_widgets.dart';

/// O cômodo onde o personagem está agora.
class PainelComodo extends StatelessWidget {
  final SoloRoom sala;
  final int numero;

  /// Sobrou um trecho por coluna: em vez de seguir, abre-se a Câmara Final.
  final bool misterioDesvendado;

  /// Procura a porta secreta; `true` quando é um elfo que procura.
  final ValueChanged<bool> aoProcurarPorta;
  final VoidCallback aoAvancar;
  final VoidCallback aoAbrirCamaraFinal;

  const PainelComodo({
    super.key,
    required this.sala,
    required this.numero,
    required this.misterioDesvendado,
    required this.aoProcurarPorta,
    required this.aoAvancar,
    required this.aoAbrirCamaraFinal,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final s = sala;
    final t = s.treasureResult;

    return Painel(
      destaque: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sala $numero',
                      style: AppTheme.display(24, color: AppColors.primary),
                    ),
                    Text(s.type, style: tema.textTheme.titleMedium),
                    Text(
                      '2d6: ${s.roomTypeRoll}',
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Ilustracao(vinhetaDoComodo(s), width: 96, height: 96),
            ],
          ),
          const SizedBox(height: 8),
          const Fio(largura: 120),
          const SizedBox(height: 14),
          LinhaRolagem('Portas', s.doors, dado: 'd6+d6: ${s.doorsRoll}'),
          if (s.contentRoll != null)
            LinhaRolagem(
              'Conteúdo',
              s.content,
              dado: [
                'd6+d6: ${s.contentRoll}',
                if (s.contentDice != null) s.contentDice!,
              ].join(', '),
            ),
          if (t != null) _Tesouro(t),
          if (s.trapRoll != null)
            LinhaRolagem(
              'Armadilha',
              textoArmadilha(s),
              dado: 'd6+d6: ${s.trapRoll}',
              nota: s.encounterFromTrapText ? null : _detalhe(s.trap),
            ),
          if (s.encounterRoll != null)
            LinhaRolagem(
              'Encontro',
              s.encounter,
              dado: 'd6+d6: ${s.encounterRoll}',
              nota: _notaDoEncontro(s.encounter),
            ),
          if (s.contentRoll == null)
            Text(
              'Só as portas. O resto do cômodo está quieto.',
              style: tema.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          if (s.secretDoorPossible) ...[
            const Divider(),
            _PortaSecreta(sala: s, aoProcurar: aoProcurarPorta),
          ],
          if (s.investigation != null) ...[
            const Divider(),
            _Investigacao(s.investigation!),
          ],
          const SizedBox(height: 16),
          if (misterioDesvendado) ...[
            Text(
              'Sobrou um trecho em cada coluna dos rumores. '
              'A câmara do clímax está logo adiante.',
              style: tema.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: aoAbrirCamaraFinal,
                child: const Text('Abrir a Câmara Final'),
              ),
            ),
          ] else
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: aoAvancar,
                child: const Text('Seguir para o próximo cômodo'),
              ),
            ),
        ],
      ),
    );
  }

  static String? _detalhe(String armadilha) {
    final d = getTrapDetail(armadilha);
    if (d == armadilha) return null;
    final linhas = d.split('\n');
    return linhas
        .skip(1)
        .map((l) => l.replaceFirst(RegExp(r'^- '), ''))
        .join('. ');
  }
}

class _Tesouro extends StatelessWidget {
  final TreasureResult t;
  const _Tesouro(this.t);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinhaRolagem(
            'Tesouro',
            t.isEmpty ? 'Nada de valor.' : t.summary,
            dado: t.checks.isEmpty
                ? '2d6: ${t.roll}'
                : '2d6: ${t.roll}, ${tipoDeTesouro(t)}',
          ),
          for (final c in t.checks)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 2),
              child: Text(
                textoTesouroCheck(c),
                style: tema.textTheme.bodySmall?.copyWith(
                  color: c.success
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PortaSecreta extends StatelessWidget {
  final SoloRoom sala;
  final ValueChanged<bool> aoProcurar;
  const _PortaSecreta({required this.sala, required this.aoProcurar});

  @override
  Widget build(BuildContext context) {
    final busca = sala.secretDoorSearch;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaRolagem(
          'Porta secreta',
          busca == null
              ? 'Algo neste cômodo sugere uma passagem escondida.'
              : textoPortaSecreta(busca),
          dado: busca == null ? '1 em 1d6, elfo 1-2' : null,
        ),
        if (busca == null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () => aoProcurar(false),
                child: const Text('Procurar na parede'),
              ),
              OutlinedButton(
                onPressed: () => aoProcurar(true),
                child: const Text('Um elfo procura'),
              ),
            ],
          ),
      ],
    );
  }
}

/// Teste de Investigação, feito ao entrar na câmara (LB2 p.166).
class _Investigacao extends StatelessWidget {
  final InvestigationResult r;
  const _Investigacao(this.r);

  @override
  Widget build(BuildContext context) =>
      LinhaRolagem('Investigação', textoInvestigacao(r), dado: '1-2 em 1d6');
}

/// Vinheta que combina com o que há no cômodo.
String vinhetaDoComodo(SoloRoom s) {
  if (s.hasEncounter) return Ilustracoes.salaCovil;
  final t = s.treasureResult;
  if (t != null && !t.isEmpty) return Ilustracoes.salaTesouro;
  if (s.trapRoll != null && !s.encounterFromTrapText) {
    return Ilustracoes.salaArmadilha;
  }
  return Ilustracoes.salaVazia;
}

/// Página do Livro III e XP do monstro do encontro, por exemplo
/// "Ficha: Livro III, p. 141. XP: 15 cada".
String? _notaDoEncontro(String encontro) {
  final ficha = fichaLb3([encontro]);
  if (ficha == null) return null;
  final xp = xpLb3([encontro]);
  return xp == null ? 'Ficha: $ficha' : 'Ficha: $ficha. XP: $xp';
}
