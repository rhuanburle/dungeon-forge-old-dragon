import 'package:flutter/material.dart';

import '../../../../services/exploration/clima_ermos.dart';
import '../../../../services/exploration/jornada_ermos.dart';
import '../../../../theme/app_theme.dart';
import '../../../shared/widgets/parchment.dart';

/// O dia nos ermos: o tempo, as roupas, as provisões e os testes de
/// privação e de temperatura (Guia Ermos, cap. 1 e 2). O dia é mudado aqui
/// mesmo e [aoMudar] avisa a página para guardar e redesenhar.
class PainelDoDia extends StatelessWidget {
  final DiaDeViagem dia;
  final VoidCallback aoMudar;
  final VoidCallback aoRolarTempo;
  final VoidCallback aoForragear;
  final VoidCallback aoCacar;
  final VoidCallback aoPescar;
  final VoidCallback aoProcurarAgua;
  final VoidCallback aoTestarTemperatura;
  final VoidCallback aoTestarPrivacao;

  const PainelDoDia({
    super.key,
    required this.dia,
    required this.aoMudar,
    required this.aoRolarTempo,
    required this.aoForragear,
    required this.aoCacar,
    required this.aoPescar,
    required this.aoProcurarAgua,
    required this.aoTestarTemperatura,
    required this.aoTestarPrivacao,
  });

  void _mudar(void Function() f) {
    f();
    aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final tempo = dia.tempo;
    VoidCallback? seHouver(double custo, VoidCallback f) =>
        dia.restante >= custo ? f : null;
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'O dia nos ermos',
            subtitulo:
                'Tempo, roupas e provisões. Acampar rola a noite e o tempo '
                'do dia seguinte.',
          ),
          Seletor<Estacao>(
            rotulo: 'Estação',
            valor: dia.estacao,
            opcoes: Estacao.values,
            nome: (e) => e.descricao,
            // A estação muda a luz natural (Tabela 2.4, p.25).
            aoMudar: (e) => _mudar(
              () => dia
                ..estacao = e
                ..aplicarLuzNatural(),
            ),
          ),
          _chave(
            'Variação de temperatura',
            dia.variacaoDeTemperatura,
            (v) => _mudar(() => dia.variacaoDeTemperatura = v),
          ),
          if (tempo != null) ...[
            const SizedBox(height: 4),
            Text(
              '${tempo.tempo.descricao}, ${tempo.temperatura}°',
              style: AppTheme.display(22),
            ),
            const SizedBox(height: 4),
            Text(tempo.texto, style: tema.textTheme.bodySmall),
            for (final e in tempo.efeitos)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(e, style: tema.textTheme.bodyMedium),
              ),
            const SizedBox(height: 4),
            Text(
              resumoDasRoupas(tempo.temperatura),
              style: tema.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: aoRolarTempo,
            child: Text(
              tempo == null ? 'Rolar o tempo de hoje' : 'Rolar o tempo de novo',
            ),
          ),
          const Divider(height: 28),
          Text('Provisões', style: tema.textTheme.titleSmall),
          _contador(
            context,
            dia.pessoas == 1 ? '1 pessoa' : '${dia.pessoas} pessoas',
            'uma pessoa',
            menos: dia.pessoas > 1 ? () => _mudar(() => dia.pessoas--) : null,
            mais: () => _mudar(() => dia.pessoas++),
          ),
          _contador(
            context,
            dia.rastrear == 0
                ? 'Sem ranger'
                : 'Ranger com Rastrear ${dia.rastrear}',
            '1 de Rastrear',
            menos: dia.rastrear > 0 ? () => _mudar(() => dia.rastrear--) : null,
            mais: () => _mudar(() => dia.rastrear++),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: seHouver(1, aoForragear),
                child: const Text('Forragear (1)'),
              ),
              OutlinedButton(
                onPressed: seHouver(2, aoCacar),
                child: const Text('Caçar (2)'),
              ),
              OutlinedButton(
                onPressed: seHouver(1, aoPescar),
                child: const Text('Pescar (1)'),
              ),
              OutlinedButton(
                onPressed: seHouver(1, aoProcurarAgua),
                child: const Text('Procurar água (1)'),
              ),
            ],
          ),
          Text(
            'Entre parênteses, os pontos de jornada. Uma ração por pessoa '
            'por dia; sem comida ou água, teste a privação.',
            style: tema.textTheme.bodySmall,
          ),
          const Divider(height: 28),
          _contador(
            context,
            dia.periodosExpostos == 1
                ? '1 período em hipo ou hipertermia'
                : '${dia.periodosExpostos} períodos em hipo ou hipertermia',
            'um período',
            menos: dia.periodosExpostos > 1
                ? () => _mudar(() => dia.periodosExpostos--)
                : null,
            mais: dia.periodosExpostos < 6
                ? () => _mudar(() => dia.periodosExpostos++)
                : null,
            acao: TextButton(
              onPressed: aoTestarTemperatura,
              child: const Text('Testar'),
            ),
          ),
          _contador(
            context,
            dia.diasDePrivacao == 1
                ? '1 dia sem comida ou água'
                : '${dia.diasDePrivacao} dias sem comida ou água',
            'um dia',
            menos: dia.diasDePrivacao > 1
                ? () => _mudar(() => dia.diasDePrivacao--)
                : null,
            mais: dia.diasDePrivacao < 6
                ? () => _mudar(() => dia.diasDePrivacao++)
                : null,
            acao: TextButton(
              onPressed: aoTestarPrivacao,
              child: const Text('Testar'),
            ),
          ),
          _chave(
            'Ranger 6º+ ou druida 3º+ no grupo',
            dia.rangerOuDruida,
            (v) => _mudar(() => dia.rangerOuDruida = v),
          ),
          Text(
            'Com eles o acampamento é sempre seguro.',
            style: tema.textTheme.bodySmall,
          ),
          if (dia.registro.isNotEmpty) ...[
            const Divider(height: 28),
            Text('Hoje', style: tema.textTheme.titleSmall),
            for (final linha in dia.registro)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(linha, style: tema.textTheme.bodyMedium),
              ),
          ],
        ],
      ),
    );
  }

  Widget _contador(
    BuildContext context,
    String texto,
    String oQue, {
    required VoidCallback? menos,
    required VoidCallback? mais,
    Widget? acao,
  }) => Row(
    children: [
      Expanded(child: Text(texto)),
      IconButton(
        tooltip: 'Menos $oQue',
        onPressed: menos,
        icon: const Icon(Icons.remove),
      ),
      IconButton(
        tooltip: 'Mais $oQue',
        onPressed: mais,
        icon: const Icon(Icons.add),
      ),
      ?acao,
    ],
  );

  Widget _chave(String titulo, bool valor, ValueChanged<bool> aoMudar) => Row(
    children: [
      Expanded(child: Text(titulo)),
      Switch(value: valor, onChanged: aoMudar),
    ],
  );
}
