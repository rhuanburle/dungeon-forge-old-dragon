// Download do mapa: o arquivo é o da masmorra em que o Mestre clicou,
// mesmo que ele gere outra enquanto a imagem é desenhada.

import 'dart:async';
import 'dart:convert';

import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/presentation/shared/mapa/mapa_pintor.dart';
import 'package:dungeon_forge/presentation/shared/mapa/painel_mapa.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = ReceitaMapa(salas: 6, porte: 'Média', secretas: [], semente: 1);
const _b = ReceitaMapa(salas: 12, porte: 'Grande', secretas: [], semente: 2);

Future<void> baixarPeloMenu(WidgetTester tester, String item) async {
  await tester.tap(find.text('Baixar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item));
  await tester.pump();
}

void main() {
  final desenharOriginal = desenharMapaPng;
  final entregarOriginal = entregarArquivo;
  late Completer<Uint8List> desenho;
  late List<(String, List<int>)> entregues;
  late List<MapaMasmorra> desenhados;

  setUp(() {
    entregues = [];
    desenhados = [];
    desenharMapaPng = (mapa, {pixels, paraJogadores = false}) {
      desenhados.add(mapa);
      return desenho.future;
    };
    entregarArquivo = (nome, bytes, tipo) => entregues.add((nome, bytes));
  });

  tearDown(() {
    desenharMapaPng = desenharOriginal;
    entregarArquivo = entregarOriginal;
  });

  Future<StateSetter> abrir(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var receita = _a;
    var titulo = 'Cova A';
    late StateSetter mudar;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) {
                mudar = (f) => setState(() {
                  f();
                  receita = _b;
                  titulo = 'Cova B';
                });
                return PainelMapa(
                  receita: receita,
                  titulo: titulo,
                  aoRefazer: () {},
                  textoDasSalas: () => const {},
                );
              },
            ),
          ),
        ),
      ),
    );
    return mudar;
  }

  testWidgets('os downloads ficam num menu só', (tester) async {
    desenho = Completer();
    await abrir(tester);
    const itens = [
      'Imagem do mapa (PNG)',
      'Para mesa virtual (.dd2vtt)',
      'Para o Foundry (.json)',
      'Copiar macro do Foundry',
    ];
    for (final item in itens) {
      expect(find.text(item), findsNothing);
    }
    await tester.tap(find.text('Baixar'));
    await tester.pumpAndSettle();
    for (final item in itens) {
      expect(find.text(item), findsOneWidget);
    }
    await tester.tap(find.text('Imagem do mapa (PNG)'));
    await tester.pump();
    desenho.complete(Uint8List.fromList([1, 2, 3]));
    await tester.pump();
    expect(entregues.single.$1, endsWith('.png'));
  });

  testWidgets('o menu Baixar abre pelo teclado, numa parada só', (
    tester,
  ) async {
    await abrir(tester);
    final botaoMorto = tester.widget(
      find.ancestor(
        of: find.text('Baixar'),
        matching: find.byType(OutlinedButton),
      ),
    );
    bool focoNoBotaoMorto() {
      var dentro = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((e) {
        if (identical(e.widget, botaoMorto)) dentro = true;
        return !dentro;
      });
      return dentro;
    }

    // Uma volta inteira de Tab: nenhuma parada cai no botão de enfeite.
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focoNoBotaoMorto(), isFalse, reason: 'volta, parada $i');
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    var abriu = false;
    for (var i = 0; i < 8 && !abriu; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focoNoBotaoMorto(), isFalse, reason: 'parada $i');
      if (i < 1) continue;
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      abriu = find.text('Imagem do mapa (PNG)').evaluate().isNotEmpty;
    }
    expect(abriu, isTrue);
  });

  testWidgets('o leitor de tela vê um botão só, que abre o menu', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester);
    final baixar = find.semantics.byPredicate(
      (n) => n.label == 'Baixar' && n.tooltip == 'Baixar o mapa',
    );
    expect(baixar, findsOne);
    tester.semantics.tap(baixar);
    await tester.pumpAndSettle();
    expect(find.text('Imagem do mapa (PNG)'), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('o passo a passo da mesa virtual começa fechado', (tester) async {
    await abrir(tester);
    expect(find.textContaining('Universal Battlemap'), findsNothing);
    final abrirAjuda = find.text('Como levar para a mesa virtual');
    await tester.ensureVisible(abrirAjuda);
    await tester.tap(abrirAjuda);
    await tester.pumpAndSettle();
    expect(find.textContaining('Universal Battlemap'), findsOneWidget);
  });

  testWidgets('tocar perto da sala, fora da parede, também marca a sala', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tocadas = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PainelMapa(
              receita: _b,
              titulo: 'Cova B',
              aoTocarSala: tocadas.add,
            ),
          ),
        ),
      ),
    );
    final planta = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is MapaPintor,
    );
    final caixa = tester.getRect(planta);
    final mapa = gerarMapaDe(_b);
    final c = caixa.width / mapa.largura;
    // A 390 px um quadrado tem poucos pixels: 12 px fora da parede ainda é
    // a sala, se nenhuma outra estiver por perto.
    final folga = 12 / c;
    double distancia(SalaMapa s, double x, double y) {
      final dx = x < s.x
          ? s.x - x
          : (x > s.x + s.largura ? x - s.x - s.largura : 0);
      final dy = y < s.y
          ? s.y - y
          : (y > s.y + s.altura ? y - s.y - s.altura : 0);
      return dx > dy ? dx.toDouble() : dy.toDouble();
    }

    final alvo = mapa.salas.firstWhere((s) {
      final x = s.x - folga, y = s.y + s.altura / 2;
      if (x < 0) return false;
      return mapa.salas.every((o) => o == s || distancia(o, x, y) > 3 * folga);
    });
    await tester.tapAt(
      caixa.topLeft +
          Offset((alvo.x - folga) * c, (alvo.y + alvo.altura / 2) * c),
    );
    await tester.pump();
    expect(tocadas, [alvo.numero]);

    // Longe de todas as salas, o toque não marca nada.
    tocadas.clear();
    final longe =
        [
          for (var y = 0.5; y < mapa.altura; y++)
            for (var x = 0.5; x < mapa.largura; x++) (x, y),
        ].firstWhere(
          (p) => mapa.salas.every((o) => distancia(o, p.$1, p.$2) > 48 / c),
        );
    await tester.tapAt(caixa.topLeft + Offset(longe.$1 * c, longe.$2 * c));
    await tester.pump();
    expect(tocadas, isEmpty);
  });

  testWidgets('outra masmorra no meio do download não troca o arquivo', (
    tester,
  ) async {
    // Criado aqui dentro, na zona do teste, para o pump entregar a imagem.
    desenho = Completer();
    final trocar = await abrir(tester);
    await baixarPeloMenu(tester, 'Para o Foundry (.json)');

    // Enquanto desenha: aviso na tela e nada de outro traçado.
    expect(find.text('Desenhando o mapa para baixar…'), findsOneWidget);
    final outro = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Outro traçado'),
    );
    expect(outro.onPressed, isNull);

    trocar(() {});
    await tester.pump();
    desenho.complete(Uint8List.fromList([1, 2, 3]));
    await tester.pump();

    expect(entregues, hasLength(1));
    final (nome, bytes) = entregues.single;
    expect(nome, contains('cova-a'));
    final cena = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    expect(jsonEncode(cena), contains('Cova A'));
    expect(jsonEncode(cena), isNot(contains('Cova B')));
    // A imagem e as paredes saem do mesmo mapa, o de 6 salas.
    expect(desenhados.single.salas, hasLength(6));
    expect(find.text('Desenhando o mapa para baixar…'), findsNothing);
  });

  testWidgets('erro ao montar o texto das salas vira aviso', (tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: PainelMapa(
              receita: _a,
              titulo: 'Cova A',
              textoDasSalas: () => throw StateError('masmorra inconsistente'),
            ),
          ),
        ),
      ),
    );
    await baixarPeloMenu(tester, 'Para o Foundry (.json)');
    expect(tester.takeException(), isNull);
    expect(find.text('Não deu para baixar o mapa.'), findsOneWidget);
    expect(find.text('Desenhando o mapa para baixar…'), findsNothing);
    expect(entregues, isEmpty);
  });

  testWidgets('área de transferência negada vira aviso', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (chamada) async {
        if (chamada.method == 'Clipboard.setData') {
          throw PlatformException(code: 'negado');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await abrir(tester);
    await baixarPeloMenu(tester, 'Copiar macro do Foundry');
    expect(
      find.textContaining('O navegador não deixou copiar'),
      findsOneWidget,
    );
    expect(find.textContaining('Macro copiada'), findsNothing);
  });
}
