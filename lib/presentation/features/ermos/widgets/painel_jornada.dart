import 'package:flutter/material.dart';

import '../../../../enums/table_enums.dart';
import '../../../../services/exploration/jornada_ermos.dart';
import '../../../shared/widgets/parchment.dart';

/// Viagem de Hex em Hex: clima, periculosidade, pontos de jornada e
/// navegação (Guia Ermos p.19-24 e 45-47). O dia é mudado aqui mesmo e
/// [aoMudar] avisa a página para guardar e redesenhar.
class PainelJornada extends StatelessWidget {
  final DiaDeViagem dia;
  final VoidCallback aoMudar;
  final VoidCallback aoSeguir;
  final VoidCallback aoDescansar;
  final VoidCallback aoReorientar;
  final VoidCallback aoNovoDia;

  /// Recado da última tentativa, como faltar ponto para entrar no Hex.
  final String? aviso;

  const PainelJornada({
    super.key,
    required this.dia,
    required this.aoMudar,
    required this.aoSeguir,
    required this.aoDescansar,
    required this.aoReorientar,
    required this.aoNovoDia,
    this.aviso,
  });

  void _mudar(void Function() f) {
    f();
    aoMudar();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final restante = pontosLegiveis(dia.restante);
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Seguir viagem',
            subtitulo:
                'O próximo Hex sai da Tabela 4.2, com navegação, custo em '
                'pontos de jornada e teste de encontro.',
          ),
          Row(
            children: [
              Expanded(
                child: Seletor<ClimaHex>(
                  rotulo: 'Clima',
                  valor: dia.clima,
                  opcoes: ClimaHex.values,
                  nome: (c) => c.descricao,
                  aoMudar: (c) => _mudar(
                    () => dia
                      ..clima = c
                      ..aplicarLuzNatural(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Seletor<DangerLevel>(
                  rotulo: 'Periculosidade',
                  valor: dia.perigo,
                  opcoes: DangerLevel.values,
                  nome: (p) => p.description,
                  aoMudar: (p) => _mudar(() => dia.perigo = p),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Seletor<CaminhoHex>(
            rotulo: 'Caminho',
            valor: dia.caminho,
            opcoes: CaminhoHex.values,
            nome: (c) => c.descricao,
            aoMudar: (c) => _mudar(() => dia.caminho = c),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Marcador(
                  '$restante de ${dia.pontosDoDia}',
                  'pontos de jornada',
                ),
              ),
              IconButton(
                tooltip: 'Menos 1 ponto no dia',
                onPressed: dia.pontosDoDia > 1
                    ? () => _mudar(() => dia.pontosDoDia--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              IconButton(
                tooltip: 'Mais 1 ponto no dia',
                onPressed: () => _mudar(() => dia.pontosDoDia++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          Text(
            'Pontos do dia = menor movimento do grupo.'
            '${dia.motivoDaExaustao == null ? '' : ' ${dia.motivoDaExaustao}'}',
            style: tema.textTheme.bodySmall,
          ),
          if (dia.desvio case final desvio?)
            Text(
              'Só para o Mestre: o grupo está perdido e segue $desvio.',
              style: tema.textTheme.bodySmall,
            ),
          _chave(
            'Marcha (metade do custo)',
            dia.marcha,
            (v) => _mudar(() => dia.marcha = v),
          ),
          _chave(
            'Sem guia, mapa ou marco',
            dia.navegacaoLivre,
            (v) => _mudar(() => dia.navegacaoLivre = v),
          ),
          if (dia.navegacaoLivre) ...[
            _chave(
              'Nevoeiro',
              dia.nevoeiro,
              (v) => _mudar(() => dia.nevoeiro = v),
            ),
            if (dia.tempestuoso)
              Text(
                '${dia.tempo!.tempo.descricao} hoje: a navegação já perde 4.',
                style: tema.textTheme.bodySmall,
              ),
          ],
          // Fora do bloco da navegação: sem luz também não se forrageia
          // nem se caça (p.32-33), com ou sem guia. O período liga as duas
          // chaves pela Tabela 2.4; mexidas à mão, ficam até outro período.
          const SizedBox(height: 8),
          Seletor<PeriodoDaViagem>(
            rotulo: 'Período do dia',
            valor: dia.periodo,
            opcoes: PeriodoDaViagem.values,
            nome: (p) => p.descricao,
            aoMudar: (p) => _mudar(() => dia.escolherPeriodo(p)),
          ),
          Text(
            dia.luzNatural
                ? 'Tabela 2.4: há luz natural. Quem observa o horizonte vê '
                      'todo o Hex onde está, até um subhex.'
                : 'Tabela 2.4: sem luz natural. A vista vai só até o limite '
                      'de visão de cada um.',
            style: tema.textTheme.bodySmall,
          ),
          if (dia.luzManual)
            Text(
              'Chaves de luz à mão: escolha o período para voltar à tabela.',
              style: tema.textTheme.bodySmall,
            ),
          _chave(
            'Sem luz natural',
            dia.semLuz,
            (v) => _mudar(() => dia.mudarSemLuz(v)),
          ),
          _chave(
            'Viajando à noite',
            dia.noite,
            (v) => _mudar(() => dia.mudarNoite(v)),
          ),
          if (aviso != null) ...[
            const SizedBox(height: 8),
            Text(aviso!, style: tema.textTheme.bodyMedium),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: aoSeguir,
              child: const Text('Entrar no próximo Hex'),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: dia.custoDoDescanso <= dia.restante
                    ? aoDescansar
                    : null,
                child: Text(
                  'Descansar (${pontosLegiveis(dia.custoDoDescanso)} '
                  '${dia.custoDoDescanso == 1 ? 'ponto' : 'pontos'})',
                ),
              ),
              if (dia.navegacaoLivre)
                OutlinedButton(
                  onPressed: dia.restante >= 1 ? aoReorientar : null,
                  child: const Text('Reorientar (1 ponto)'),
                ),
              OutlinedButton(
                onPressed: aoNovoDia,
                child: const Text('Acampar e começar outro dia'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chave(String titulo, bool valor, ValueChanged<bool> aoMudar) => Row(
    children: [
      Expanded(child: Text(titulo)),
      Switch(value: valor, onChanged: aoMudar),
    ],
  );
}
