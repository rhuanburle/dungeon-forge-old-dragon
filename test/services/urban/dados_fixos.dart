import 'package:dungeon_forge/utils/dice_roller.dart';

/// DiceRoller que devolve resultados pré-definidos, na ordem, e registra
/// quais dados foram pedidos (ex.: "1d6", "2d6").
class DadosFixos extends DiceRoller {
  final List<int> _fila;
  final List<String> pedidos = [];

  DadosFixos(List<int> resultados) : _fila = List.of(resultados);

  bool get esgotado => _fila.isEmpty;

  @override
  int rollDice(int times, int sides) {
    pedidos.add('${times}d$sides');
    if (_fila.isEmpty) {
      throw StateError('Sem resultados para ${times}d$sides');
    }
    final valor = _fila.removeAt(0);
    if (valor < times || valor > times * sides) {
      throw ArgumentError('$valor impossível em ${times}d$sides');
    }
    return valor;
  }
}
