// No celular, a capa de cada seção recolhe depois da primeira geração.

import 'package:dungeon_forge/presentation/features/dungeon/dungeon_page.dart';
import 'package:dungeon_forge/presentation/features/encounters/encounters_page.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_page.dart';
import 'package:dungeon_forge/presentation/features/mesa/mesa_page.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_dragon_page.dart';
import 'package:dungeon_forge/presentation/features/urbano/urbano_page.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final casos = <(String, Widget, String, String)>[
    ('Masmorras', const DungeonPage(), 'Uma masmorra inteira', 'Nova masmorra'),
    (
      'Encontros',
      const EncountersPage(),
      'Quem cruza o caminho',
      'Rolar encontro',
    ),
    ('Ermos', const ErmosPage(), 'O grupo entra no Hex', 'Explorar o hexágono'),
    ('Cidades', const UrbanoPage(), 'Quando o grupo chega', 'Nova localidade'),
    ('Mesa', const MesaPage(), 'O que se consulta', 'Rolar NPC'),
    (
      'Solo Dragon',
      const SoloDragonPage(),
      'Sem mestre à mesa',
      'Nova masmorra',
    ),
  ];

  for (final (nome, pagina, abertura, botao) in casos) {
    testWidgets('$nome: a capa recolhe depois de gerar, no celular', (
      tester,
    ) async {
      // A fonte dos testes é mais larga que a Alegreya: as linhas que
      // transbordam a 390 px aqui cabem no navegador.
      final erroDeAntes = FlutterError.onError;
      FlutterError.onError = (d) {
        if (!d.exceptionAsString().contains('overflowed')) erroDeAntes?.call(d);
      };
      addTearDown(() => FlutterError.onError = erroDeAntes);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: pagina),
        ),
      );
      await tester.pump();
      expect(find.textContaining(abertura), findsOneWidget);

      final f = find.widgetWithText(FilledButton, botao).first;
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
      expect(find.textContaining(abertura), findsNothing);
      expect(find.widgetWithText(FilledButton, botao), findsWidgets);
    });
  }
}
