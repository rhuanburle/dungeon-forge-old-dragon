import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/documento.dart';
import '../../../models/ficha.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/texto.dart';
import 'acoes_documento.dart';
import 'parchment.dart';

/// Rótulo com um interruptor ao lado.
class ChaveRotulada extends StatelessWidget {
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  const ChaveRotulada(this.texto, this.valor, this.aoMudar, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ],
      ),
    );
  }
}

/// Cartão de uma tabela: título, controles, botões que rolam e as fichas
/// do último resultado, com os botões de exportar.
class CartaoGerador extends StatelessWidget {
  final String titulo;
  final String fonte;
  final List<Widget> controles;
  final Map<String, VoidCallback> botoes;
  final List<Ficha>? resultados;
  final Documento Function(List<Ficha>) documento;

  /// Seção que guarda o documento nos Salvos.
  final Secao secao;

  /// Algo mais embaixo dos resultados (um aviso, o passo seguinte).
  final Widget? rodape;

  const CartaoGerador({
    super.key,
    required this.titulo,
    required this.fonte,
    this.controles = const [],
    required this.botoes,
    required this.resultados,
    required this.documento,
    required this.secao,
    this.rodape,
  });

  @override
  Widget build(BuildContext context) {
    final rs = resultados;
    final entradas = botoes.entries.toList();
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(titulo, subtitulo: fonte),
          ...controles,
          if (controles.isNotEmpty) const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < entradas.length; i++)
                i == 0
                    ? FilledButton(
                        onPressed: entradas[i].value,
                        child: Text(entradas[i].key),
                      )
                    : OutlinedButton(
                        onPressed: entradas[i].value,
                        child: Text(entradas[i].key),
                      ),
            ],
          ),
          if (rs != null && rs.isNotEmpty) ...[
            const Divider(height: 28),
            for (final r in rs) ...[
              Text(
                r.titulo,
                style: AppTheme.display(19, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              for (final c in r.campos())
                LinhaFicha(c.key, ajustarTexto(c.value)),
              if (r != rs.last) const SizedBox(height: 8),
            ],
            if (rodape != null) ...[const SizedBox(height: 8), rodape!],
            AcoesDocumento(
              secao: secao,
              documento: () => documento(rs),
              compacto: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// Um número com os botões de menos e mais ao lado.
class Contador extends StatelessWidget {
  final String texto;
  final int valor;
  final int minimo;
  final int maximo;
  final ValueChanged<int> aoMudar;

  /// Nome do que se conta, para os botões ("Menos DV").
  final String oQue;

  const Contador({
    super.key,
    required this.texto,
    required this.valor,
    required this.aoMudar,
    required this.oQue,
    this.minimo = 0,
    this.maximo = 99,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(texto, style: Theme.of(context).textTheme.bodyMedium),
        ),
        IconButton(
          tooltip: 'Menos $oQue',
          onPressed: valor > minimo ? () => aoMudar(valor - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          tooltip: 'Mais $oQue',
          onPressed: valor < maximo ? () => aoMudar(valor + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Documento das fichas de um cartão: uma ficha dá o título a ele.
Documento documentoDeFichas({
  required String nome,
  required String subtitulo,
  required List<Ficha> fichas,
}) => Documento(
  titulo: fichas.length == 1 ? fichas.first.titulo : nome,
  subtitulo: subtitulo,
  blocos: [
    for (final f in fichas)
      Bloco(
        f.titulo,
        campos: [for (final c in f.campos()) Campo(c.key, c.value)],
      ),
  ],
);
