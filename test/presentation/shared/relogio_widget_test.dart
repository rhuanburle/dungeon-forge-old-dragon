// "Acender luz" é um menu: pelo leitor de tela ele também precisa abrir.

import 'package:dungeon_forge/presentation/shared/widgets/relogio.dart';
import 'package:dungeon_forge/services/relogio_turnos.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('o leitor de tela abre o menu de luz', (tester) async {
    final semantica = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ControlesRelogio(
              relogio: RelogioTurnos(),
              aoMudarBarulho: (_) {},
              aoPassar: () {},
              aoDescansar: () {},
              aoAcender: (_) {},
              aoApagar: (_) {},
              aoDesfazer: null,
              origemDoErrante: 'da tabela',
            ),
          ),
        ),
      ),
    );
    final acender = find.semantics.byPredicate(
      (n) => n.label == 'Acender luz' && n.tooltip == 'Acender uma luz',
    );
    expect(acender, findsOne);
    tester.semantics.tap(acender);
    await tester.pumpAndSettle();
    expect(find.textContaining('turnos)'), findsWidgets);
    semantica.dispose();
  });
}
