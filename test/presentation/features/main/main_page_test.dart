// Estado das telas: girar o tablet, trocar de seção e o rodapé que
// aparece não podem recriar o que o Mestre está editando.

import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/presentation/features/main/main_page.dart';
import 'package:dungeon_forge/presentation/shared/widgets/edicao.dart';
import 'package:dungeon_forge/presentation/shared/widgets/pagina.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _tamanho(WidgetTester tester, double largura) async {
  tester.view.physicalSize = Size(largura, 1000);
  await tester.pump();
}

Future<void> _abrir(WidgetTester tester, {double largura = 1400}) async {
  // A fonte dos testes é mais larga: o nome do app transborda na barra.
  final erroDeAntes = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.exceptionAsString().contains('overflowed')) erroDeAntes?.call(d);
  };
  addTearDown(() => FlutterError.onError = erroDeAntes);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(largura, 1000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(theme: AppTheme.light, home: const MainPage()),
  );
  await tester.pump();
}

/// O item da seção no trilho ou no topo (o resumo só aparece no trilho).
Finder _itemDaSecao(Secao s) =>
    find.ancestor(of: find.text(s.resumo), matching: find.byType(InkWell));

void main() {
  group('Girar a tela', () {
    Future<void> editarFicha(WidgetTester tester) async {
      final editar = find.text('Editar').first;
      await tester.ensureVisible(editar);
      await tester.tap(editar);
      await tester.pump();
      final nome = find.descendant(
        of: find.byType(FormularioEdicao),
        matching: find.byType(TextField),
      );
      await tester.enterText(nome.first, 'Cova do Teste');
      await tester.pump();
    }

    for (final largura in [900.0, 1100.0]) {
      testWidgets(
        'de 1400 para ${largura.toInt()} px mantém o texto em edição',
        (tester) async {
          await _abrir(tester);
          await editarFicha(tester);
          final antes = tester.state(find.byType(FormularioEdicao));

          await _tamanho(tester, largura);
          expect(tester.state(find.byType(FormularioEdicao)), same(antes));
          expect(find.text('Cova do Teste'), findsOneWidget);

          await _tamanho(tester, 1400);
          expect(tester.state(find.byType(FormularioEdicao)), same(antes));
          expect(find.text('Cova do Teste'), findsOneWidget);
        },
      );
    }
  });

  testWidgets('os atalhos do relógio voltam com a seção', (tester) async {
    await _abrir(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    expect(find.text('Turno 1: nada se move.'), findsOneWidget);

    await tester.tap(_itemDaSecao(Secao.encontros));
    await tester.pump();
    await tester.tap(_itemDaSecao(Secao.masmorras));
    await tester.pump();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    expect(find.textContaining('Turno 2'), findsWidgets);
  });

  testWidgets('a tecla não passa o turno da seção escondida', (tester) async {
    await _abrir(tester);
    await tester.tap(_itemDaSecao(Secao.encontros));
    await tester.pump();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();
    await tester.tap(_itemDaSecao(Secao.masmorras));
    await tester.pump();
    expect(find.textContaining('Turno 1'), findsNothing);
  });

  testWidgets('o rodapé que aparece não recria a página', (tester) async {
    var comRodape = false;
    late StateSetter mudar;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              mudar = setState;
              return Pagina(
                capa: const Text('capa'),
                corpo: const _Contador(),
                rodape: comRodape ? const Text('rodapé') : null,
              );
            },
          ),
        ),
      ),
    );
    final antes = tester.state(find.byType(_Contador));
    mudar(() => comRodape = true);
    await tester.pump();
    expect(find.text('rodapé'), findsOneWidget);
    expect(tester.state(find.byType(_Contador)), same(antes));
  });
}

class _Contador extends StatefulWidget {
  const _Contador();

  @override
  State<_Contador> createState() => _ContadorState();
}

class _ContadorState extends State<_Contador> {
  @override
  Widget build(BuildContext context) => const Text('corpo');
}
