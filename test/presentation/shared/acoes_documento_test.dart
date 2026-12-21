// O botão PDF: no celular o navegador pode exigir um toque novo para abrir
// a folha de compartilhar; o aviso oferece esse toque.

import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/presentation/shared/widgets/acoes_documento.dart';
import 'package:dungeon_forge/services/download/compartilhar.dart';
import 'package:dungeon_forge/services/exportacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final doc = Documento(titulo: 'Cova', blocos: [Bloco('Sala 1')]);
  late List<Entrega> respostas;
  var entregas = 0;

  setUp(() {
    entregas = 0;
    Exportacao.entregarPdf =
        (nome, bytes, tipo, {depoisDoToque = false}) async {
          entregas++;
          return respostas.removeAt(0);
        };
  });
  tearDown(() => Exportacao.entregarPdf = compartilharOuBaixar);

  Future<void> abrir(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AcoesDocumento(secao: Secao.masmorras, documento: () => doc),
      ),
    ),
  );

  testWidgets('PDF pronto, mas o navegador quer outro toque', (tester) async {
    respostas = [Entrega.pedeOutroToque, Entrega.compartilhado];
    await abrir(tester);
    await tester.runAsync(() async {
      await tester.tap(find.text('PDF'));
      // Gerar o PDF lê as fontes de verdade, fora do relógio do teste.
      for (var i = 0; i < 50 && entregas == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pump();
    expect(entregas, 1);
    expect(find.text('O PDF está pronto.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Compartilhar'));
    await tester.pump();
    expect(entregas, 2);
  });

  testWidgets('baixado de primeira, nenhum aviso', (tester) async {
    respostas = [Entrega.baixado];
    await abrir(tester);
    await tester.runAsync(() async {
      await tester.tap(find.text('PDF'));
      for (var i = 0; i < 50 && entregas == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    await tester.pump();
    expect(entregas, 1);
    expect(find.text('O PDF está pronto.'), findsNothing);
  });

  Future<void> esperarEntrega(WidgetTester tester, int quantas) =>
      tester.runAsync(() async {
        for (var i = 0; i < 50 && entregas < quantas; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      });

  testWidgets('um segundo toque enquanto gera não gera outro PDF', (
    tester,
  ) async {
    respostas = [Entrega.compartilhado, Entrega.baixado];
    await abrir(tester);
    // Os toques fora do relógio do teste: gerar o PDF lê arquivos.
    await tester.runAsync(() => tester.tap(find.text('PDF')));
    await tester.pump();
    expect(find.text('Gerando PDF…'), findsOneWidget);
    await tester.runAsync(() => tester.tap(find.text('Gerando PDF…')));
    await tester.pump();
    await esperarEntrega(tester, 2);
    await tester.pump();
    expect(entregas, 1);
    expect(find.text('PDF'), findsOneWidget);
  });

  testWidgets('a capa recolher no meio não perde o aviso', (tester) async {
    respostas = [Entrega.pedeOutroToque];
    var recolhida = false;
    late StateSetter mudar;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              mudar = setState;
              const acoes = AcoesDocumento(
                secao: Secao.masmorras,
                documento: _documento,
              );
              // Como a CapaPagina: outro pai para as mesmas ações.
              return recolhida
                  ? const Column(children: [acoes])
                  : const Row(children: [acoes]);
            },
          ),
        ),
      ),
    );
    await tester.runAsync(() => tester.tap(find.text('PDF')));
    await tester.pump();
    mudar(() => recolhida = true);
    await tester.pump();
    await esperarEntrega(tester, 1);
    await tester.pump();
    expect(entregas, 1);
    expect(find.text('O PDF está pronto.'), findsOneWidget);
  });
}

Documento _documento() => Documento(titulo: 'Cova', blocos: [Bloco('Sala 1')]);
