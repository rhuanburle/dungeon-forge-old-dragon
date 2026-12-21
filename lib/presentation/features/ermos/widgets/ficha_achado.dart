import 'package:flutter/material.dart';

import '../../../../app/rotas.dart';
import '../../../../enums/exploration_enums.dart';
import '../../../../models/documento.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_theme.dart';
import '../../../shared/widgets/parchment.dart';
import '../covil_page.dart';
import '../../../../services/exploration/achados.dart';

/// Ficha do que o grupo encontrou no Hex.
class FichaAchado extends StatelessWidget {
  final Achado achado;

  /// Rolagens do Teste de Explorar, quando o achado veio de uma exploração.
  final HexExplorado? hex;

  /// Segue o rio ou a estrada para o próximo Hex.
  final VoidCallback? aoSeguir;

  const FichaAchado({super.key, required this.achado, this.hex, this.aoSeguir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final a = achado;
    final estreito = MediaQuery.sizeOf(context).width < 600;

    final cabeca = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${a.tipo.description} ${noTerreno(a.terreno)}',
          style: AppTheme.display(15, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(a.titulo, style: AppTheme.display(estreito ? 28 : 34)),
        const SizedBox(height: 6),
        const Fio(largura: 72),
        const SizedBox(height: 10),
        Text(a.resumo, style: tema.textTheme.bodyLarge),
        if (hex != null) ...[
          const SizedBox(height: 8),
          Text(rolagensDoHex(hex!), style: tema.textTheme.bodySmall),
        ],
        if (a.marcadores.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 28,
            runSpacing: 10,
            children: [for (final (v, l) in a.marcadores) Marcador(v, l)],
          ),
        ],
      ],
    );

    return Painel(
      destaque: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (estreito) ...[
            Center(child: Ilustracao(a.imagem, height: 120)),
            const SizedBox(height: 12),
            cabeca,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: cabeca),
                const SizedBox(width: 16),
                Ilustracao(a.imagem, width: 170, height: 140),
              ],
            ),
          if (a.plantas.isNotEmpty) ...[
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _abrirCovil(context, a),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: Text(
                a.plantas.first.caverna
                    ? 'Explorar a caverna com mapa'
                    : 'Explorar a masmorra com mapa',
              ),
            ),
          ],
          for (final b in a.blocos) _BlocoFicha(b),
          if (a.curso != null) ...[
            const Divider(height: 32),
            _Seguir(achado: a, aoSeguir: aoSeguir),
          ],
        ],
      ),
    );
  }
}

/// "Teste de Explorar 1d6: 1. Tabela 4.3 1d6: 2."
String rolagensDoHex(HexExplorado h) => [
  ?h.paisagem,
  ...h.jornada,
  '${h.teste.tabela} ${h.teste.texto}.',
  if (h.tipo != null) '${h.tipo!.tabela} ${h.tipo!.texto}.',
].join(' ');

class _BlocoFicha extends StatelessWidget {
  final Bloco bloco;
  const _BlocoFicha(this.bloco);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    if (bloco.campos.isEmpty && bloco.paragrafos.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 32),
        Text(bloco.titulo, style: AppTheme.display(18)),
        const SizedBox(height: 10),
        for (final c in bloco.campos) LinhaFicha(c.rotulo, c.valor),
        for (final p in bloco.paragrafos)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(p, style: tema.textTheme.bodyMedium),
          ),
      ],
    );
  }
}

class _Seguir extends StatelessWidget {
  final Achado achado;
  final VoidCallback? aoSeguir;

  const _Seguir({required this.achado, required this.aoSeguir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final artigo = artigoDoCurso(achado);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seguindo $artigo', style: AppTheme.display(18)),
        const SizedBox(height: 6),
        Text(
          'A cada novo Hex, 1d6 na coluna Continuação. Um Especial pede outra '
          'rolagem na coluna Especial.',
          style: tema.textTheme.bodySmall,
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < achado.trechos.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(
              TextSpan(
                style: tema.textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: 'Hex ${i + 2}: ',
                    style: AppTheme.display(15, color: AppColors.primary),
                  ),
                  TextSpan(text: achado.trechos[i]),
                ],
              ),
            ),
          ),
        const SizedBox(height: 6),
        if (achado.encerrado)
          Text(
            achado.curso == RiversRoadsIslandsType.road
                ? 'A estrada acaba aqui.'
                : 'O rio acaba aqui.',
            style: tema.textTheme.bodyMedium,
          )
        else
          OutlinedButton(onPressed: aoSeguir, child: Text('Seguir $artigo')),
      ],
    );
  }
}

/// Com o roteador do app, o covil ganha endereço (/ermos/covil) e o voltar
/// do navegador o fecha; sem ele (testes), entra no Navigator.
void _abrirCovil(BuildContext context, Achado a) {
  final rotas = RotasSecao.de(context);
  if (rotas != null) {
    rotas.abrirCovil(a);
    return;
  }
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => CovilPage(achado: a)));
}
