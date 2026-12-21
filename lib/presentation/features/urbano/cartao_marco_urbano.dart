import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/marco_urbano.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';

/// A cidade-base da Rejornada, dia a dia (pp. 80–87).
class CartaoMarcoUrbano extends StatefulWidget {
  /// Os 1d4 rumores de uma bebedeira, das tabelas de rumores.
  final List<Ficha> Function() rumoresDaNoite;
  final DiceRoller? dados;

  const CartaoMarcoUrbano({
    super.key,
    required this.rumoresDaNoite,
    this.dados,
  });

  @override
  State<CartaoMarcoUrbano> createState() => _CartaoMarcoUrbanoState();
}

class _CartaoMarcoUrbanoState extends State<CartaoMarcoUrbano> {
  late final _estadia = EstadiaNoMarco(widget.dados);
  int _acampados = 0;
  List<Ficha>? _fichas;

  void _mostrar(List<Ficha> fs) => setState(() => _fichas = fs);

  @override
  Widget build(BuildContext context) {
    final e = _estadia;
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Marco Urbano',
      fonte: 'A cidade-base da Rejornada, p. 80 a 87',
      controles: [
        Text(
          e.encerrada
              ? 'Estadia encerrada.'
              : 'Dia ${e.dia}, trilha de ocorrências em ${e.trilha}.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Contador(
          texto: 'Acampados no Arredor: $_acampados',
          valor: _acampados,
          maximo: 20,
          oQue: 'acampados',
          aoMudar: (v) => setState(() => _acampados = v),
        ),
      ],
      botoes: {
        if (!e.encerrada) ...{
          'Manhã no Arredor': () => _mostrar([e.arredor(_acampados)]),
          'Fim do dia': () => _mostrar([e.fimDoDia()]),
          'Bebedeira': () =>
              _mostrar([e.bebedeira(), ...widget.rumoresDaNoite()]),
          'Estoques': () => _mostrar([e.estoques()]),
        },
        'Localidades': () => _mostrar([e.localidades()]),
        'Nova estadia': () => setState(() {
          e.recomecar();
          _fichas = [e.resumo()];
        }),
      },
      resultados: _fichas,
      documento: (rs) => documentoDeFichas(
        nome: 'Marco Urbano',
        subtitulo: 'Marco Urbano, Guia de Campanha Urbana',
        fichas: rs,
      ),
    );
  }
}
