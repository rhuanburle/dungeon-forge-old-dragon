import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../constants/image_path.dart';
import '../../../services/solo_dragon/solo_dragon_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/parchment.dart';
import 'solo_sessao.dart';

/// Oráculo: uma pergunta de sim ou não e um d6 (LB2 p.158).
class PainelOraculo extends StatefulWidget {
  final SessaoSolo sessao;
  final VoidCallback aoMudar;
  const PainelOraculo({super.key, required this.sessao, required this.aoMudar});

  @override
  State<PainelOraculo> createState() => _PainelOraculoState();
}

class _PainelOraculoState extends State<PainelOraculo> {
  final _pergunta = TextEditingController();
  OracleResult? _ultima;
  String _feita = '';
  late int _aventura = widget.sessao.aventura;

  @override
  void dispose() {
    _pergunta.dispose();
    super.dispose();
  }

  void _perguntar() {
    _feita = _pergunta.text.trim();
    _ultima = widget.sessao.perguntar(_feita);
    _pergunta.clear();
    widget.aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (_aventura != widget.sessao.aventura) {
      // Nova masmorra: a resposta antiga não vale mais.
      _aventura = widget.sessao.aventura;
      _ultima = null;
      _feita = '';
    }
    final r = _ultima;
    return Painel(
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: TituloSecao(
                  'Oráculo',
                  subtitulo:
                      'Pergunte algo que se responda com sim ou não. '
                      'Aceite a primeira imagem que vier.',
                ),
              ),
              const SizedBox(width: 12),
              Ilustracao(Ilustracoes.dados, width: 64, height: 64),
            ],
          ),
          TextField(
            controller: _pergunta,
            decoration: const InputDecoration(
              labelText: 'Sua pergunta',
              hintText: 'A porta está trancada?',
            ),
            onSubmitted: (_) => _perguntar(),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _perguntar,
            child: const Text('Consultar o oráculo'),
          ),
          if (r != null) ...[
            const SizedBox(height: 14),
            if (_feita.isNotEmpty)
              Text(
                _feita,
                style: tema.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  r.answer,
                  style: AppTheme.display(26, color: AppColors.primary),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    '1d6: ${r.roll}',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              sentidoDoOraculo(r.roll),
              style: tema.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Grupo de ajudantes: posturas e ferimentos (LB2 p.157-158).
class PainelGrupo extends StatefulWidget {
  final SessaoSolo sessao;
  final VoidCallback aoMudar;
  const PainelGrupo({super.key, required this.sessao, required this.aoMudar});

  @override
  State<PainelGrupo> createState() => _PainelGrupoState();
}

class _PainelGrupoState extends State<PainelGrupo> {
  final _dano = TextEditingController();

  @override
  void dispose() {
    _dano.dispose();
    super.dispose();
  }

  void _ferir() {
    final v = int.tryParse(_dano.text.trim()) ?? 0;
    if (v <= 0) return;
    widget.sessao.ferir(v);
    _dano.clear();
    widget.aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sessao;
    final tema = Theme.of(context);
    final bonus = SoloParty.bonusFor(s.ajudantes);
    final ajudantes = s.composicao == SoloPartyComposition.helperGroup;

    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('O grupo'),
          Seletor<SoloPartyComposition>(
            rotulo: 'Composição',
            valor: s.composicao,
            opcoes: SoloPartyComposition.values,
            nome: (c) => c.title,
            aoMudar: (c) {
              s.composicao = c;
              widget.aoMudar();
            },
          ),
          const SizedBox(height: 8),
          Text(s.composicao.description, style: tema.textTheme.bodySmall),
          if (ajudantes) ...[
            const Divider(height: 28),
            if (s.ajudantes.isEmpty)
              Text(
                'Nenhum ajudante ainda. Cada um entra com '
                '${SoloParty.helperHp} PV.',
                style: tema.textTheme.bodyMedium?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: AppColors.textSecondary,
                ),
              ),
            for (int i = 0; i < s.ajudantes.length; i++)
              _LinhaAjudante(
                ajudante: s.ajudantes[i],
                aoTrocar: () {
                  s.trocarPostura(i);
                  widget.aoMudar();
                },
                aoDispensar: () {
                  s.dispensar(i);
                  widget.aoMudar();
                },
              ),
            if (s.podeContratar)
              TextButton(
                onPressed: () {
                  s.novoAjudante();
                  widget.aoMudar();
                },
                child: const Text('Chamar um ajudante'),
              ),
            if (s.ajudantes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Marcador('+${bonus.attack}', 'postura ofensiva'),
                  ),
                  Expanded(child: Marcador('+${bonus.armorClass}', 'na CA')),
                  Expanded(
                    child: Marcador(
                      '${s.danoNoAventureiro}',
                      'dano no aventureiro',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _dano,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Dano recebido',
                      ),
                      onSubmitted: (_) => _ferir(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(onPressed: _ferir, child: const Text('Ferir')),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Cada ofensivo dá +1 ao aventureiro e cada defensivo, +1 na '
                'CA. O dano cai primeiro nos ofensivos, depois nos '
                'defensivos, e só então no aventureiro.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _LinhaAjudante extends StatelessWidget {
  final SoloHelper ajudante;
  final VoidCallback aoTrocar;
  final VoidCallback aoDispensar;

  const _LinhaAjudante({
    required this.ajudante,
    required this.aoTrocar,
    required this.aoDispensar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final caido = !ajudante.isActive;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ajudante.name,
                  style: tema.textTheme.titleSmall?.copyWith(
                    decoration: caido ? TextDecoration.lineThrough : null,
                    color: caido ? AppColors.textTertiary : null,
                  ),
                ),
                Text(
                  caido
                      ? 'Caído'
                      : '${nomePostura(ajudante.stance)}, ${ajudante.hp} PV',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (!caido)
            TextButton(onPressed: aoTrocar, child: const Text('Postura')),
          TextButton(onPressed: aoDispensar, child: const Text('Dispensar')),
        ],
      ),
    );
  }
}
