import 'package:flutter/material.dart';

import '../../../services/mesa/viagem.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_da_mesa.dart';

/// Viagem por água, dia a dia: corrente nos rios, vento e tempestade no mar
/// (Livro II, Tabelas 5.11 e 6.13, p. 55, 79 e 80).
class CartaoViagemPorAgua extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoViagemPorAgua({super.key, this.dados});

  @override
  State<CartaoViagemPorAgua> createState() => _CartaoViagemPorAguaState();
}

class _CartaoViagemPorAguaState extends State<CartaoViagemPorAgua> {
  late final _gerador = GeradorDeViagemPorAgua(widget.dados ?? DiceRoller());
  Embarcacao _barco = Embarcacao.barcoAVela;
  late int _mv = _barco.movimentos.first;
  Aguas _aguas = Aguas.mar;
  bool _capitao = true;
  bool _costa = false;
  bool _ancorada = false;
  final List<DiaNaAgua> _dias = [];

  void _rolarDia() => setState(
    () => _dias.add(
      _gerador.dia(
        _dias.length + 1,
        embarcacao: _barco,
        mv: _mv,
        aguas: _aguas,
        comCapitao: _capitao,
        paraleloACosta: _costa,
        ancorada: _ancorada,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final noMar = _aguas == Aguas.mar;
    final total = _dias.fold<double>(0, (s, d) => s + d.hex);
    return cartaoDaMesa(
      titulo: 'Viagem por água',
      fonte: 'Livro II, Tabelas 5.11 e 6.13, p. 55, 79 e 80',
      controles: [
        Seletor<Embarcacao>(
          rotulo: 'Embarcação',
          valor: _barco,
          opcoes: Embarcacao.values,
          nome: (e) => e.rotulo,
          aoMudar: (v) => setState(() {
            _barco = v;
            _mv = v.movimentos.first;
          }),
        ),
        NotaDaMesa(_barco.resumo),
        if (_barco.movimentos.length > 1) ...[
          const SizedBox(height: 10),
          Seletor<int>(
            key: ValueKey('mv-${_barco.name}'),
            rotulo: 'Movimento',
            valor: _mv,
            opcoes: _barco.movimentos,
            nome: (m) => 'MV $m',
            aoMudar: (v) => setState(() => _mv = v),
          ),
        ],
        const SizedBox(height: 10),
        Seletor<Aguas>(
          rotulo: 'Águas',
          valor: _aguas,
          opcoes: Aguas.values,
          nome: (a) => a.rotulo,
          aoMudar: (v) => setState(() => _aguas = v),
        ),
        if (noMar) ...[
          ChaveRotulada(
            'Capitão ou navegador a bordo',
            _capitao,
            (v) => setState(() => _capitao = v),
          ),
          ChaveRotulada(
            'Navegando paralelo à costa',
            _costa,
            (v) => setState(() => _costa = v),
          ),
          ChaveRotulada(
            'Ancorada em porto protegido',
            _ancorada,
            (v) => setState(() => _ancorada = v),
          ),
        ],
      ],
      botoes: {
        'Rolar o dia': _rolarDia,
        if (_dias.isNotEmpty) 'Recomeçar': () => setState(_dias.clear),
      },
      resultados: _dias.isEmpty ? null : List.of(_dias.reversed),
      rodape: _dias.length < 2
          ? null
          : Text(
              'Em ${_dias.length} dias: ${numeroComVirgula(total)} Hex '
              '(${numeroComVirgula(total * 6)} km).',
            ),
    );
  }
}
