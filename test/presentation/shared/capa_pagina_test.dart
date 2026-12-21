// A capa recolhida no celular: depois da primeira geração, o resultado sobe
// para perto do topo e o botão de gerar continua à mão.

import 'package:dungeon_forge/constants/image_path.dart';
import 'package:dungeon_forge/presentation/shared/widgets/parchment.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _capa(
  WidgetTester tester, {
  required double largura,
  required bool recolhida,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(largura, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: CapaPagina(
          imagem: Ilustracoes.capaEncontros,
          titulo: 'Encontros',
          abertura: 'Linha de abertura.',
          recolhida: recolhida,
          acoes: [FilledButton(onPressed: () {}, child: const Text('Rolar'))],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('no celular, recolhida fica só o título e o botão', (
    tester,
  ) async {
    await _capa(tester, largura: 390, recolhida: true);
    expect(find.text('Encontros'), findsOneWidget);
    expect(find.text('Rolar'), findsOneWidget);
    expect(find.text('Linha de abertura.'), findsNothing);
    expect(find.byType(Ilustracao), findsNothing);
  });

  testWidgets('no celular, antes de gerar, a capa vem inteira', (tester) async {
    await _capa(tester, largura: 390, recolhida: false);
    expect(find.text('Linha de abertura.'), findsOneWidget);
    expect(find.byType(Ilustracao), findsOneWidget);
  });

  testWidgets('no desktop a capa não recolhe', (tester) async {
    await _capa(tester, largura: 1400, recolhida: true);
    expect(find.text('Linha de abertura.'), findsOneWidget);
    expect(find.byType(Ilustracao), findsOneWidget);
  });
}
