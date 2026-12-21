// Download do mapa: o arquivo é o da masmorra em que o Mestre clicou,
// mesmo que ele gere outra enquanto a imagem é desenhada.

import 'dart:async';
import 'dart:convert';

import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/presentation/shared/mapa/painel_mapa.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = ReceitaMapa(salas: 6, porte: 'Média', secretas: [], semente: 1);
const _b = ReceitaMapa(salas: 12, porte: 'Grande', secretas: [], semente: 2);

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

  testWidgets('outra masmorra no meio do download não troca o arquivo', (
    tester,
  ) async {
    // Criado aqui dentro, na zona do teste, para o pump entregar a imagem.
    desenho = Completer();
    final trocar = await abrir(tester);
    await tester.tap(find.text('Baixar para o Foundry'));
    await tester.pump();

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
    await tester.tap(find.text('Baixar para o Foundry'));
    await tester.pump();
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
    await tester.tap(find.text('Copiar macro do Foundry'));
    await tester.pump();
    expect(
      find.textContaining('O navegador não deixou copiar'),
      findsOneWidget,
    );
    expect(find.textContaining('Macro copiada'), findsNothing);
  });
}
