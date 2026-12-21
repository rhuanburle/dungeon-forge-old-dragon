import 'package:dungeon_forge/utils/magic_item_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tabela A1.1 – Itens Mágicos (LB1 p. 160-161): cada coluna de 1d100 cobre
/// 1 a 100 sem buraco, e uma faixa não pisa na outra.
void main() {
  /// Para cada resultado de 1 a 100, os itens cujas faixas o contêm.
  Map<int, List<String>> donos(List<(String, int, int)> faixas) => {
    for (var d = 1; d <= 100; d++)
      d: [
        for (final (nome, min, max) in faixas)
          if (d >= min && d <= max) nome,
      ],
  };

  for (final coluna in MagicItemColumn.values) {
    test('coluna ${coluna.name} cobre 1 a 100 sem sobreposição', () {
      final faixas = MagicItemResolver.faixas(coluna);
      expect(faixas, isNotEmpty);
      for (final (nome, min, max) in faixas) {
        expect(min <= max, isTrue, reason: '$nome: $min-$max');
      }
      donos(faixas).forEach((d, itens) {
        expect(itens, isNotEmpty, reason: '${coluna.name} sem item no $d');
        // Única sobreposição impressa no livro: Armadura Acolchoada 4-6 e
        // Armadura de Couro 5-6 na Não Arma (a primeira linha vence).
        if (coluna == MagicItemColumn.naoArma && (d == 5 || d == 6)) {
          expect(itens, ['Armadura Acolchoada +1', 'Armadura de Couro +1']);
        } else {
          expect(itens, hasLength(1), reason: '${coluna.name} $d: $itens');
        }
        expect(MagicItemResolver.lookup(coluna, d), itens.first);
      });
    });
  }

  for (final grupo in MagicItemGroup.values) {
    test('coluna Tipo de ${grupo.name} cobre 1 a 100 sem sobreposição', () {
      final faixas = MagicItemResolver.faixas(null, grupo: grupo);
      expect(faixas, isNotEmpty);
      donos(faixas).forEach((d, itens) {
        // O livro para no Escudo +1 (81-90): 91-00 das armaduras não tem item.
        if (grupo == MagicItemGroup.armadura && d > 90) {
          expect(itens, isEmpty, reason: 'armadura $d');
          return;
        }
        expect(itens, hasLength(1), reason: 'Tipo/${grupo.name} $d: $itens');
        expect(MagicItemResolver.lookupTipo(grupo, d), itens.single);
      });
    });
  }
}
