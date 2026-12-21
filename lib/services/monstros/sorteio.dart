// services/monstros/sorteio.dart
//
// Sorteio de um entre N itens com os dados da mesa: o menor dado que cobre N,
// rolando de novo o que passar. Acima de 100, um dado escolhe a centena e o
// d100 a unidade.

import '../../utils/dice_roller.dart';

const _dados = [2, 3, 4, 6, 8, 10, 12, 20, 100];

int _dadoQueCobre(int n) => _dados.firstWhere((d) => d >= n);

/// Um número de 1 a [n], igual para todos.
int sortearAte(DiceRoller dados, int n) {
  if (n < 1) throw ArgumentError.value(n, 'n', 'a partir de 1');
  if (n == 1) return 1;
  if (n <= 100) {
    final d = _dadoQueCobre(n);
    while (true) {
      final r = dados.rollDice(1, d);
      if (r <= n) return r;
    }
  }
  final centenas = (n + 99) ~/ 100;
  if (centenas > 100) throw ArgumentError.value(n, 'n', 'até 10.000');
  final d = _dadoQueCobre(centenas);
  while (true) {
    final c = dados.rollDice(1, d);
    if (c > centenas) continue;
    final r = (c - 1) * 100 + dados.rollDice(1, 100);
    if (r <= n) return r;
  }
}

/// Um item de [lista], com o número que saiu.
(T, int) sortearDe<T>(DiceRoller dados, List<T> lista) {
  final r = sortearAte(dados, lista.length);
  return (lista[r - 1], r);
}
