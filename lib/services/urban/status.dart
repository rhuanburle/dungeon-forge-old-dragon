// services/urban/status.dart
//
// Testando Status (Guia de Campanha Urbana p. 11): o Status do distrito,
// de 1 a 5, vira a chance em 1d6 de algo dar certo ali.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';
import 'urban_enums.dart';

/// Um teste de Status: 1d6 igual ou menor que o Status é sucesso.
class TesteDeStatus implements Ficha {
  final StatusDistrito status;
  final int dado;

  const TesteDeStatus(this.status, this.dado);

  bool get sucesso => dado <= status.valor;

  @override
  String get titulo => sucesso ? 'Sucesso no Status' : 'Falha no Status';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry('Distrito', status.rotulo),
    MapEntry(
      '${status.valor} ou menos em 1d6: $dado',
      sucesso ? 'Sucesso.' : 'Falha.',
    ),
    // O exemplo da p. 11 usa o próprio dado para dizer quando a guarda chega.
    if (sucesso)
      MapEntry(
        'Medida',
        'O dado também pode dizer quanto demora ou quanto vem: $dado '
            '(ex.: $dado ${dado == 1 ? 'turno' : 'turnos'} até a guarda '
            'chegar).',
      ),
  ];
}

TesteDeStatus testarStatus(StatusDistrito status, DiceRoller dados) =>
    TesteDeStatus(status, dados.rollDice(1, 6));
