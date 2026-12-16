import 'package:flutter/material.dart';

import '../../../constants/image_path.dart';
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
  final VoidCallback aoInvestigar;
  final VoidCallback aoProcurarPorta;
  final VoidCallback aoAvancar;

  const PainelComodo({
    super.key,
    required this.sala,
    required this.numero,
    required this.aoInvestigar,
    required this.aoProcurarPorta,
    required this.aoAvancar,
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
              dado: 'd6+d6: ${s.contentRoll}',
            ),
          if (t != null) _Tesouro(t),
          if (s.trapRoll != null)
            LinhaRolagem(
              'Armadilha',
              s.encounterFromTrapText
                  ? 'Nenhuma. Algo vem ao encontro.'
                  : s.trap,
              dado: 'd6+d6: ${s.trapRoll}',
              nota: s.encounterFromTrapText ? null : _detalhe(s.trap),
            ),
          if (s.encounterRoll != null)
            LinhaRolagem(
              'Encontro',
              s.encounter,
              dado: 'd6+d6: ${s.encounterRoll}',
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
          if (s.isChamber) ...[
            const Divider(),
            _Investigacao(sala: s, aoInvestigar: aoInvestigar),
          ],
          const SizedBox(height: 16),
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
            t.isEmpty ? 'Procura-se bem, e nada.' : t.summary,
            dado: '2d6: ${t.roll}, ${t.type.toLowerCase()}',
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
  final VoidCallback aoProcurar;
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
          dado: '1 em 1d6',
        ),
        if (busca == null)
          OutlinedButton(
            onPressed: aoProcurar,
            child: const Text('Procurar na parede'),
          ),
      ],
    );
  }
}

class _Investigacao extends StatelessWidget {
  final SoloRoom sala;
  final VoidCallback aoInvestigar;
  const _Investigacao({required this.sala, required this.aoInvestigar});

  @override
  Widget build(BuildContext context) {
    final r = sala.investigation;
    if (r == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LinhaRolagem(
            'Investigação',
            'Toda câmara pede um teste antes de seguir.',
            dado: '1-2 em 1d6',
          ),
          OutlinedButton(
            onPressed: aoInvestigar,
            child: const Text('Investigar a câmara'),
          ),
        ],
      );
    }
    final cela = r.eliminated;
    return LinhaRolagem(
      cela == null ? 'Investigação' : 'Investigação, cai ${cela.label}',
      textoInvestigacao(r),
    );
  }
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
