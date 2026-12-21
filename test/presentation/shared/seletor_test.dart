import 'package:dungeon_forge/presentation/shared/widgets/parchment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a opção nula também pode ser escolhida', (tester) async {
    final escolhas = <int?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Seletor<int?>(
            rotulo: 'Número',
            valor: 2,
            opcoes: const [null, 1, 2],
            nome: (n) => n == null ? 'Qualquer' : '$n',
            aoMudar: escolhas.add,
          ),
        ),
      ),
    );
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qualquer').last);
    await tester.pumpAndSettle();
    expect(escolhas, [null]);
  });
}
