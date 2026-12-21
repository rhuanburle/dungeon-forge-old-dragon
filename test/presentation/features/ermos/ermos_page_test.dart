import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/services/exploration/achados.dart';
import 'package:dungeon_forge/services/exploration/jornada_ermos.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_page.dart';
import 'package:dungeon_forge/presentation/features/ermos/widgets/ficha_achado.dart';
import 'package:dungeon_forge/theme/app_theme.dart';

Future<void> _abrir(WidgetTester tester, Size tamanho) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: ErmosPage()),
    ),
  );
  await tester.pump();
}

void main() {
  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('explora e gera direto sem erro de layout em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      expect(find.text('Ermos'), findsWidgets);
      expect(find.text('Escolha o terreno do Hex e explore.'), findsOneWidget);

      for (var i = 0; i < 8; i++) {
        final explorar = find.text('Explorar o hexágono').first;
        await tester.ensureVisible(explorar);
        await tester.tap(explorar);
        await tester.pumpAndSettle();
      }
      expect(find.text('Diário da jornada'), findsOneWidget);
      expect(find.textContaining('Teste de Explorar 1d6: '), findsWidgets);

      for (final nome in const [
        'Descoberta ancestral',
        'Covil',
        'Rio, estrada ou ilha',
        'Castelo ou forte',
        'Templo ou santuário',
        'Perigo natural',
        'Civilização',
      ]) {
        final botao = find.widgetWithText(OutlinedButton, nome);
        await tester.ensureVisible(botao);
        await tester.tap(botao);
        await tester.pump();
        expect(find.byType(FichaAchado), findsOneWidget, reason: nome);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('no celular a tela rola até o resultado novo', (tester) async {
    await _abrir(tester, const Size(375, 700));
    final covil = find.widgetWithText(OutlinedButton, 'Covil');
    await tester.ensureVisible(covil);
    await tester.pumpAndSettle();
    await tester.tap(covil);
    await tester.pumpAndSettle();
    final ficha = tester.getRect(find.byType(FichaAchado));
    // O topo da ficha está na tela, e não lá embaixo dos controles.
    expect(ficha.top, greaterThanOrEqualTo(0));
    expect(ficha.top, lessThan(700));
  });

  testWidgets('seguir viagem gasta pontos e anota Hex, navegação e encontro', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    final entrar = find.text('Entrar no próximo Hex');
    for (var i = 0; i < 6; i++) {
      await tester.ensureVisible(entrar);
      await tester.tap(entrar);
      await tester.pump();
    }
    // Com 9 pontos, o grupo para quando o próximo Hex custa mais do que
    // resta (Guia Ermos p.20), ou segue em terrenos baratos.
    expect(find.textContaining('Tabela 4.2, 1d6: '), findsWidgets);
    expect(find.textContaining('pontos de jornada'), findsWidgets);
    final acampar = find.text('Acampar e começar outro dia');
    await tester.ensureVisible(acampar);
    await tester.tap(acampar);
    await tester.pump();
    expect(find.text('9 de 9'), findsOneWidget);
    // Reorientar custa 1 ponto e traz o novo teste (p.24).
    final reorientar = find.text('Reorientar (1 ponto)');
    await tester.ensureVisible(reorientar);
    await tester.tap(reorientar);
    await tester.pump();
    expect(find.text('8 de 9'), findsOneWidget);
    expect(find.textContaining('Reorientar, 2d6: '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final tamanho in const [Size(1400, 1000), Size(375, 800)]) {
    testWidgets('o dia: tempo, acampamento e provisões em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      Future<void> tocar(String texto) async {
        final alvo = find.text(texto).first;
        await tester.ensureVisible(alvo);
        await tester.tap(alvo);
        await tester.pump();
      }

      await tocar('Rolar o tempo de hoje');
      expect(
        find.textContaining('Tabela 1.2, coluna Aberto, 2d6: '),
        findsWidgets,
      );
      expect(find.textContaining('Tabela 1.4, '), findsOneWidget);

      await tocar('Acampar e começar outro dia');
      expect(find.textContaining('Noite. '), findsOneWidget);
      expect(find.textContaining('Tabela 2.5, 1d'), findsOneWidget);
      expect(find.text('Rolar o tempo de novo'), findsOneWidget);

      await tocar('Forragear (1)');
      expect(
        find.textContaining('Forragear, 1 ponto: 1-5 em 1d6'),
        findsOneWidget,
      );
      expect(find.text('8 de 9'), findsOneWidget);
      await tocar('Caçar (2)');
      expect(find.textContaining('Caçar, 2 pontos'), findsOneWidget);
      expect(find.text('6 de 9'), findsOneWidget);
      await tocar('Pescar (1)');
      expect(find.textContaining('Sem água para pescar'), findsOneWidget);
      expect(find.text('6 de 9'), findsOneWidget);
      await tocar('Procurar água (1)');
      expect(find.textContaining('Procurar água, 1 ponto'), findsOneWidget);
      await tocar('Explorar o hexágono');
      expect(find.textContaining('Tabela 4.2A, 1d6: '), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('com guia, "viajando à noite" continua visível e desliga', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    Future<void> tocar(String texto) async {
      final alvo = find.text(texto).first;
      await tester.ensureVisible(alvo);
      await tester.tap(alvo);
      await tester.pump();
    }

    Future<void> chave(String rotulo) async {
      final alvo = find.descendant(
        of: find.ancestor(of: find.text(rotulo), matching: find.byType(Row)),
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(alvo.first);
      await tester.tap(alvo.first);
      await tester.pump();
    }

    await chave('Viajando à noite');
    await chave('Sem guia, mapa ou marco');
    // A noite ainda impede forragear (p.32), então a chave fica à vista.
    await tocar('Forragear (1)');
    expect(find.textContaining('não dá para forragear'), findsOneWidget);
    await chave('Viajando à noite');
    await tocar('Forragear (1)');
    expect(
      find.textContaining('Forragear, 1 ponto: 1-5 em 1d6'),
      findsOneWidget,
    );
  });

  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('o período liga as chaves de luz (Tabela 2.4) em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      Future<void> escolher(String rotulo, String opcao) async {
        final campo = find.widgetWithText(
          DropdownButtonFormField<PeriodoDaViagem>,
          rotulo,
        );
        await tester.ensureVisible(campo);
        await tester.tap(campo);
        await tester.pumpAndSettle();
        await tester.tap(find.text(opcao).last);
        await tester.pumpAndSettle();
      }

      bool chave(String rotulo) => tester
          .widget<Switch>(
            find.descendant(
              // A Row mais perto do rótulo é a da chave.
              of: find
                  .ancestor(of: find.text(rotulo), matching: find.byType(Row))
                  .first,
              matching: find.byType(Switch),
            ),
          )
          .value;

      // Temperado na primavera: a madrugada é escura.
      expect(find.textContaining('Tabela 2.4: há luz natural'), findsOne);
      await escolher('Período do dia', 'Madrugada');
      expect(chave('Viajando à noite'), isTrue);
      expect(chave('Sem luz natural'), isFalse);
      expect(find.textContaining('Tabela 2.4: sem luz natural'), findsOne);
      final forragear = find.text('Forragear (1)');
      await tester.ensureVisible(forragear);
      await tester.tap(forragear);
      await tester.pump();
      expect(find.textContaining('não dá para forragear'), findsOneWidget);

      // Acampar recomeça de manhã, com luz.
      final acampar = find.text('Acampar e começar outro dia');
      await tester.ensureVisible(acampar);
      await tester.tap(acampar);
      await tester.pumpAndSettle();
      expect(chave('Viajando à noite'), isFalse);
      expect(find.text('Manhã'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
    testWidgets('animais em viagem (Tabela 2.6) em $tamanho', (tester) async {
      await _abrir(tester, tamanho);
      Future<void> tocar(Finder alvo) async {
        await tester.ensureVisible(alvo.first);
        await tester.tap(alvo.first);
        await tester.pumpAndSettle();
      }

      await tocar(find.text('Acrescentar animal'));
      await tocar(find.text('Camelo').last);
      await tocar(find.byTooltip('Mais um Camelo'));
      await tocar(find.text('Acrescentar animal'));
      await tocar(find.text('Boi ou Iaque').last);
      expect(find.text('2 × Camelo'), findsOneWidget);
      expect(
        find.textContaining('Juntos: 8.000 moedas, 24 rações'),
        findsOneWidget,
      );
      await tocar(find.text('Moral: perigo'));
      expect(find.textContaining('Moral. Camelo, perigo (moral 7'), findsOne);
      expect(find.textContaining('o Mestre decide'), findsOneWidget);
      // Na floresta, sem marcha, ninguém está forçado: o Mestre escolhe.
      final forcados = find.widgetWithText(OutlinedButton, 'Moral: forçados');
      expect(tester.widget<OutlinedButton>(forcados).onPressed, isNull);
      await tocar(find.byTooltip('Moral do Camelo forçado'));
      expect(find.textContaining('Moral. Camelo, forçado'), findsOne);
      expect(find.textContaining('Boi ou Iaque, forçado'), findsNothing);
      await tocar(find.byTooltip('Menos um Boi ou Iaque'));
      expect(find.text('1 × Boi ou Iaque'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('trocar o clima não apaga a noite ligada à mão', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    final alvo = find.descendant(
      of: find
          .ancestor(
            of: find.text('Viajando à noite'),
            matching: find.byType(Row),
          )
          .first,
      matching: find.byType(Switch),
    );
    Switch chave() => tester.widget<Switch>(alvo);
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await tester.pump();
    expect(chave().value, isTrue);
    final clima = find.widgetWithText(
      DropdownButtonFormField<ClimaHex>,
      'Clima',
    );
    await tester.ensureVisible(clima);
    await tester.tap(clima);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tropical').last);
    await tester.pumpAndSettle();
    expect(chave().value, isTrue);
    expect(find.textContaining('Chaves de luz à mão'), findsOne);
  });

  testWidgets('segue o rio ou a estrada pela coluna Continuação', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    final gerar = find.widgetWithText(OutlinedButton, 'Rio, estrada ou ilha');
    Finder seguir() => find.byWidgetPredicate(
      (w) =>
          w is OutlinedButton &&
          w.child is Text &&
          (w.child as Text).data!.startsWith('Seguir '),
    );
    for (var i = 0; i < 40 && seguir().evaluate().isEmpty; i++) {
      await tester.ensureVisible(gerar);
      await tester.tap(gerar);
      await tester.pump();
    }
    expect(seguir(), findsOneWidget);
    await tester.ensureVisible(seguir());
    await tester.tap(seguir());
    await tester.pump();
    expect(find.textContaining('Hex 2'), findsWidgets);
  });

  testWidgets('rio que acabou não tem botão de seguir', (tester) async {
    final gerador = GeradorDeAchados();
    final r = gerador.servico.generateRiversRoadsIslandsWithRolls(
      isOcean: false,
      hasRiver: false,
      typeRoll: 6,
      directionRoll: 1,
    );
    final a = gerador.curso(r, HexTerrain.forest)..encerrado = true;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: FichaAchado(achado: a, aoSeguir: () {}),
          ),
        ),
      ),
    );
    expect(find.text('O rio acaba aqui.'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Seguir o rio'), findsNothing);
    expect(find.textContaining('na floresta'), findsWidgets);
  });
}
