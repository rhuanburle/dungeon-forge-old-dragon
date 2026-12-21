import 'package:flutter/material.dart';

import '../../../models/ficha.dart';
import '../../../services/mesa/reinos.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

// Reinos, assentamentos e distritos comerciais (Livro II, Tabelas 9.17 a
// 9.19, p. 143 a 145).

class CartaoReino extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoReino({super.key, this.dados});

  @override
  State<CartaoReino> createState() => _CartaoReinoState();
}

class _CartaoReinoState extends State<CartaoReino> {
  late final _gerador = GeradorDeReinos(widget.dados ?? DiceRoller());
  List<Ficha>? _resultado;

  @override
  Widget build(BuildContext context) => cartaoDaMesa(
    titulo: 'Reino',
    fonte: 'Livro II, Tabelas 9.17 e 9.18, p. 143',
    botoes: {
      'Rolar reino': () => setState(() => _resultado = [_gerador.reino()]),
      'Só um assentamento': () =>
          setState(() => _resultado = [_gerador.assentamento()]),
    },
    resultados: _resultado,
  );
}

class CartaoDistritoComercial extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoDistritoComercial({super.key, this.dados});

  @override
  State<CartaoDistritoComercial> createState() =>
      _CartaoDistritoComercialState();
}

class _CartaoDistritoComercialState extends State<CartaoDistritoComercial> {
  late final _gerador = GeradorDeReinos(widget.dados ?? DiceRoller());
  TamanhoDoMercado _tamanho = TamanhoDoMercado.medio;
  DistritoComercial? _distrito;
  String? _procurado;
  ProcuraNaFeira? _procura;

  @override
  Widget build(BuildContext context) {
    final d = _distrito;
    final ausentes = d?.ausentes.map((a) => a.$2).toList() ?? const [];
    return cartaoDaMesa(
      titulo: 'Distrito comercial',
      fonte: 'Livro II, Tabela 9.19, p. 144 e 145',
      controles: [
        Seletor<TamanhoDoMercado>(
          rotulo: 'Tamanho do mercado',
          valor: _tamanho,
          opcoes: TamanhoDoMercado.values,
          nome: (t) => t.rotulo,
          aoMudar: (v) => setState(() => _tamanho = v),
        ),
        if (ausentes.isNotEmpty) ...[
          const SizedBox(height: 10),
          Seletor<String?>(
            // Um mercado novo refaz a lista do que falta.
            key: ValueKey('procura-${d!.tamanho.name}-${d.resultado}'),
            rotulo: 'Negócio que falta, para procurar na feira',
            valor: _procurado,
            opcoes: [null, ...ausentes],
            nome: (n) => n ?? 'Nenhum',
            aoMudar: (v) => setState(() => _procurado = v),
          ),
        ],
      ],
      botoes: {
        'Rolar mercado': () => setState(() {
          _distrito = _gerador.distrito(_tamanho);
          _procurado = null;
          _procura = null;
        }),
        if (d != null && _procurado != null)
          'Procurar na feira': () => setState(
            () => _procura = _gerador.procurarNaFeira(d, _procurado!),
          ),
      },
      resultados: d == null ? null : [?_procura, d],
    );
  }
}
