import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/ficha.dart';
import '../../../services/mesa/dominio.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import 'cartao_da_mesa.dart';

/// Um Domínio, ano a ano (Livro II, p. 131 a 134, Tabela 9.9).
class CartaoDominio extends StatefulWidget {
  final DiceRoller? dados;
  const CartaoDominio({super.key, this.dados});

  @override
  State<CartaoDominio> createState() => _CartaoDominioState();
}

class _CartaoDominioState extends State<CartaoDominio> {
  late final _dados = widget.dados ?? DiceRoller();
  Dominio? _dominio;
  List<Ficha>? _resultado;
  int _carisma = 10;
  bool _venceu = false;
  bool _perdeu = false;
  bool _ausente = false;
  int _turno = 0;
  final _campoRetirada = TextEditingController();
  int _retirada = 0;

  @override
  void dispose() {
    _campoRetirada.dispose();
    super.dispose();
  }

  void _fundar() => setState(() {
    final d = Dominio.fundar(_dados);
    _dominio = d;
    _resultado = [d.fundacao!];
  });

  void _fecharAno(Dominio d) => setState(() {
    _resultado = [
      d.fecharAno(
        carisma: _carisma,
        venceuGuerra: _venceu,
        perdeuGuerra: _perdeu,
        ausente: _ausente,
        ajusteDoTurno: _turno,
      ),
    ];
    _venceu = _perdeu = _ausente = false;
    _turno = 0;
  });

  void _retirar(Dominio d) => setState(() {
    d.retirar(_retirada);
    _campoRetirada.clear();
    _retirada = 0;
  });

  String _situacao(Dominio d) =>
      'Ano ${d.ano}: ${d.estado.rotulo.toLowerCase()}. Tesouro ${d.tesouro} '
      'PO, apuração em 1d${d.dadoDeApuracao}. ${d.familias} famílias: até '
      '${d.soldados} soldados, ou ${d.soldadosNaGuerra} na guerra (sem '
      'impostos no ano).';

  @override
  Widget build(BuildContext context) {
    final d = _dominio;
    return cartaoDaMesa(
      titulo: 'Domínio',
      fonte: 'Livro II, Tabela 9.9, p. 131 a 134',
      controles: [
        if (d == null)
          const NotaDaMesa(
            'Funde o Domínio para acompanhar o tesouro, os colonos e o teste '
            'de governo de cada ano.',
          )
        else ...[
          NotaDaMesa(_situacao(d)),
          if (!d.emConvulsao) ...[
            Contador(
              texto: 'Carisma do governante: $_carisma',
              valor: _carisma,
              minimo: 3,
              maximo: 18,
              oQue: 'Carisma',
              aoMudar: (v) => setState(() => _carisma = v),
            ),
            Contador(
              texto:
                  'Ajuste dos Turnos de Legado: '
                  '${_turno > 0 ? '+$_turno' : _turno}',
              valor: _turno,
              minimo: -4,
              maximo: 4,
              oQue: 'ajuste',
              aoMudar: (v) => setState(() => _turno = v),
            ),
            ChaveRotulada(
              'Venceu uma guerra este ano (+1)',
              _venceu,
              (v) => setState(() => _venceu = v),
            ),
            ChaveRotulada(
              'Perdeu uma guerra este ano (−2)',
              _perdeu,
              (v) => setState(() => _perdeu = v),
            ),
            ChaveRotulada(
              'O governante saiu em aventura (−1)',
              _ausente,
              (v) => setState(() => _ausente = v),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _campoRetirada,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Retirada do tesouro, em PO (−2 no teste)',
              ),
              onChanged: (v) =>
                  setState(() => _retirada = int.tryParse(v) ?? 0),
            ),
          ],
        ],
      ],
      botoes: {
        if (d == null) 'Fundar domínio': _fundar,
        if (d != null && !d.emConvulsao) ...{
          'Fechar o ano': () => _fecharAno(d),
          if (_retirada > 0) 'Retirar': () => _retirar(d),
          if (d.podeDistribuir)
            'Distribuir bens (1.000 PO, +1)': () => setState(d.distribuir),
        },
        if (d != null && d.emConvulsao) ...{
          'Vencer a revolta': () =>
              setState(() => _resultado = [d.reconstruir()]),
          'Perder ou abdicar': () => setState(() {
            _dominio = null;
            _resultado = null;
          }),
        },
        if (d != null && !d.emConvulsao)
          'Abandonar': () => setState(() {
            _dominio = null;
            _resultado = null;
          }),
      },
      resultados: _resultado,
    );
  }
}
