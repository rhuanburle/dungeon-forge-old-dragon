import 'package:dungeon_forge/presentation/features/mesa/mesa_page.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _abrir(
  WidgetTester tester,
  Size tamanho, {
  int semente = 1,
}) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: MesaPage(dados: DiceRoller.withSeed(semente))),
    ),
  );
  await tester.pump();
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  final f = find.text(texto).first;
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('todas as tabelas rolam sem erro em $tamanho', (tester) async {
      await _abrir(tester, tamanho);
      for (final botao in const [
        'Rolar NPC',
        'Rolar crítico',
        'Combate entre unidades',
        'Só o evento',
        'Rolar pano de fundo',
        'Um ajudante',
        'Ficha de quatro',
        'Pilhar os corpos',
      ]) {
        for (var i = 0; i < 3; i++) {
          await _tocar(tester, botao);
        }
      }
      for (var i = 0; i < 6; i++) {
        await _tocar(
          tester,
          find.text('Rodada seguinte').evaluate().isEmpty
              ? 'Testar a fuga'
              : 'Rodada seguinte',
        );
      }
      expect(find.textContaining('Rodada 1'), findsOneWidget);
      expect(find.textContaining('Pilhagem de'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('XP soma inimigos e tesouro e divide pelos personagens', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    expect(find.text('Total'), findsNothing);
    await _tocar(tester, 'Adicionar inimigo');
    // Um monstro de 1 DV: 15 XP.
    expect(find.text('1 × monstro de 1 DV: 15 XP'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Mais inimigos'));
    await tester.tap(find.byTooltip('Mais inimigos'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '50');
    await tester.pump();
    // 2 × 15 + 50 = 80, por 4 personagens = 20.
    expect(find.text('80 XP'), findsWidgets);
    expect(find.text('20 XP para cada um'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Tirar este inimigo'));
    await tester.tap(find.byTooltip('Tirar este inimigo'));
    await tester.pump();
    expect(find.text('50 XP'), findsWidgets);
  });

  testWidgets('XP: quem conta na divisão (LB1 p.151)', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    expect(find.textContaining('mortos também contam'), findsOneWidget);
    expect(find.textContaining('aprendizes'), findsOneWidget);
  });

  testWidgets('NPC com raça e sexo escolhidos', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    await _tocar(tester, 'Sorteada (Tabela A3.1, 1d8)');
    await _tocar(tester, 'Anão');
    await _tocar(tester, 'Rolar NPC');
    expect(find.textContaining('Anão, '), findsOneWidget);
    expect(find.textContaining('Encaixe nos seis modelos'), findsOneWidget);
  });
}
