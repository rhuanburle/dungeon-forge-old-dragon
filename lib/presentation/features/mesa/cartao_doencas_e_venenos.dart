import 'package:flutter/material.dart';

import '../../../models/ficha.dart';
import '../../../services/mesa/doencas_e_venenos.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

// Doenças e venenos (Livro II, p. 99 e 100).

/// Contador da JPC da vítima, que os dois cartões usam.
Widget _contadorDeJpc(int valor, ValueChanged<int> aoMudar) => Contador(
  texto: 'JPC da vítima: $valor',
  valor: valor,
  minimo: 1,
  maximo: 20,
  oQue: 'JPC',
  aoMudar: aoMudar,
);

class CartaoDoencas extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoDoencas({super.key, this.dados});

  @override
  State<CartaoDoencas> createState() => _CartaoDoencasState();
}

class _CartaoDoencasState extends State<CartaoDoencas> {
  late final _gerador = GeradorDeDoencas(widget.dados ?? DiceRoller());
  Doenca _doenca = Doenca.febreDoEsgoto;
  int _mordidas = 1;
  int _jpc = 5;
  List<Ficha>? _resultado;

  @override
  Widget build(BuildContext context) {
    return cartaoDaMesa(
      titulo: 'Doenças',
      fonte: 'Livro II, p. 99',
      controles: [
        Seletor<Doenca>(
          rotulo: 'Doença',
          valor: _doenca,
          opcoes: Doenca.values,
          nome: (d) => d.rotulo,
          aoMudar: (v) => setState(() => _doenca = v),
        ),
        NotaDaMesa('${_doenca.origem} Virulência ${_doenca.virulencia}.'),
        if (_doenca.porMordida) ...[
          Contador(
            texto: 'Mordidas recebidas: $_mordidas',
            valor: _mordidas,
            minimo: 1,
            maximo: 20,
            oQue: 'mordidas',
            aoMudar: (v) => setState(() => _mordidas = v),
          ),
          _contadorDeJpc(_jpc, (v) => setState(() => _jpc = v)),
        ],
      ],
      botoes: {
        'Rolar contágio': () => setState(
          () => _resultado = [
            _gerador.contagio(_doenca, mordidas: _mordidas, jpc: _jpc),
          ],
        ),
      },
      resultados: _resultado,
    );
  }
}

class CartaoVenenos extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoVenenos({super.key, this.dados});

  @override
  State<CartaoVenenos> createState() => _CartaoVenenosState();
}

class _CartaoVenenosState extends State<CartaoVenenos> {
  late final _gerador = GeradorDeVenenos(widget.dados ?? DiceRoller());
  Veneno _veneno = Veneno.mortal;
  int _jpc = 5;
  int _dv = 1;
  int _atributo = 10;
  bool _superdose = false;
  List<Ficha>? _resultado;

  @override
  Widget build(BuildContext context) {
    final v = _veneno;
    return cartaoDaMesa(
      titulo: 'Venenos',
      fonte: 'Livro II, p. 99 e 100',
      controles: [
        Seletor<Veneno>(
          rotulo: 'Veneno',
          valor: v,
          opcoes: Veneno.values,
          nome: (x) => x.rotulo,
          aoMudar: (x) => setState(() => _veneno = x),
        ),
        NotaDaMesa(v.efeito),
        _contadorDeJpc(_jpc, (x) => setState(() => _jpc = x)),
        if (v == Veneno.deCriatura)
          Contador(
            texto: 'DV da criatura: $_dv',
            valor: _dv,
            minimo: 1,
            maximo: 20,
            oQue: 'DV',
            aoMudar: (x) => setState(() => _dv = x),
          ),
        if (v.preparado) ...[
          Contador(
            texto: '${v.nomeDoAtributo} da vítima: $_atributo',
            valor: _atributo,
            minimo: 4,
            maximo: 18,
            oQue: v.atributo!,
            aoMudar: (x) => setState(() => _atributo = x),
          ),
          ChaveRotulada(
            'Superdose',
            _superdose,
            (x) => setState(() => _superdose = x),
          ),
        ],
      ],
      botoes: {
        'Envenenar': () => setState(
          () => _resultado = [
            _gerador.envenenar(
              v,
              jpc: _jpc,
              dv: _dv,
              atributo: _atributo,
              superdose: v.preparado && _superdose,
            ),
          ],
        ),
        if (v.preparado)
          'Preparar uma dose': () => setState(
            () => _resultado = [_gerador.preparar(superdose: _superdose)],
          ),
      },
      resultados: _resultado,
    );
  }
}
