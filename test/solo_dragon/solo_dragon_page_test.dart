import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/presentation/features/solo_dragon/solo_documento.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_dragon_page.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_comodo.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_grupo.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_quadro_rumores.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_sessao.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';
import 'package:dungeon_forge/theme/app_theme.dart';

/// Devolve um PNG de 1x1 para qualquer ilustração; as vinhetas ainda podem
/// não existir no disco enquanto são desenhadas.
class _BundleFalso extends CachingAssetBundle {
  static final _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
  );

  @override
  Future<ByteData> load(String key) async {
    if (key.startsWith('assets/images/')) {
      return ByteData.sublistView(Uint8List.fromList(_png));
    }
    return rootBundle.load(key);
  }
}

void main() {
  group('@test solo dragon session', () {
    test('a session walks rooms, investigates and turns into a document', () {
      final s = SessaoSolo(SoloDragonService.withSeed(3));
      for (int i = 0; i < 30; i++) {
        s.avancar();
        s.investigar();
        s.procurarPortaSecreta();
        if (s.quadro.isFinalMysteryRevealed) break;
      }
      s.novoAjudante();
      s.novoAjudante();
      s.trocarPostura(1);
      s.ferir(4);
      s.perguntar('A porta está trancada?');
      s.passarTurno();
      s.passarTurno();

      expect(s.ajudantes.map((h) => h.hp), [0, 2]);
      final doc = sessaoParaDocumento(s);
      expect(doc.titulo, startsWith('Solo Dragon'));
      final titulos = doc.blocos.map((b) => b.titulo).toList();
      expect(
        titulos,
        containsAll(['A masmorra', 'Quadro de rumores', 'Diário']),
      );
      expect(
        titulos.where((t) => t.startsWith('Sala ')).length,
        s.comodos.length,
      );
      final md = doc.toMarkdown();
      expect(md, isNot(contains('null')));
      expect(md, isNot(contains('em 1d6 para')));
    });

    test('investigation text names the section that fell (LB2 p.166)', () {
      const r = InvestigationResult(
        found: true,
        testRoll: 2,
        columnRoll: 5,
        rowRoll: 4,
        target: RumorCell(ColumnId.c, 1),
        eliminated: RumorCell(ColumnId.c, 2),
        eliminatedText: 'líder religioso.',
      );
      final t = textoInvestigacao(r);
      expect(t, contains('C2 já não valia'));
      expect(t, contains('cai C3'));
    });
  });

  // A página inteira importa AcoesDocumento (pdf/printing); aqui montamos os
  // painéis dela sem esse botão, nas duas larguras.
  group('@test solo dragon panels', () {
    Future<SessaoSolo> montar(WidgetTester tester, Size tamanho) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final sessao = SessaoSolo(SoloDragonService.withSeed(11));
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _BundleFalso(),
          child: MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, set) => SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (sessao.comodoAtual != null)
                        PainelComodo(
                          sala: sessao.comodoAtual!,
                          numero: sessao.atual + 1,
                          misterioDesvendado: sessao.misterioDesvendado,
                          aoProcurarPorta: (elfo) => set(
                            () => sessao.procurarPortaSecreta(elfo: elfo),
                          ),
                          aoAvancar: () => set(() => sessao.avancar()),
                          aoAbrirCamaraFinal: () =>
                              set(() => sessao.abrirCamaraFinal()),
                        )
                      else
                        TextButton(
                          onPressed: () => set(() => sessao.avancar()),
                          child: const Text('Entrar'),
                        ),
                      QuadroRumores(quadro: sessao.quadro),
                      PainelOraculo(sessao: sessao, aoMudar: () => set(() {})),
                      PainelGrupo(sessao: sessao, aoMudar: () => set(() {})),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return sessao;
    }

    for (final tamanho in const [Size(1400, 1000), Size(420, 900)]) {
      testWidgets('explores rooms without layout errors at $tamanho', (
        tester,
      ) async {
        final sessao = await montar(tester, tamanho);
        expect(find.text('Rumores'), findsOneWidget);
        await tester.tap(find.text('Entrar'));
        await tester.pump();
        expect(find.text('Sala 1'), findsOneWidget);

        for (int i = 0; i < 8; i++) {
          expect(find.text('Investigar a câmara'), findsNothing);
          final seguir = find.text('Seguir para o próximo cômodo');
          await tester.ensureVisible(seguir);
          await tester.tap(seguir);
          await tester.pump();
        }
        expect(find.text('Sala 9'), findsOneWidget);
        expect(sessao.comodos.length, 9);

        final chamar = find.text('Chamar um ajudante');
        await tester.ensureVisible(chamar);
        await tester.tap(chamar);
        await tester.pump();
        expect(find.text('Ajudante 1'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('Nova masmorra pergunta antes de jogar fora a exploração', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _BundleFalso(),
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: SoloDragonPage()),
        ),
      ),
    );
    final entrar = find.text('Entrar na masmorra');
    await tester.ensureVisible(entrar);
    await tester.tap(entrar);
    await tester.pump();
    expect(find.text('Sala 1'), findsOneWidget);

    final nova = find.text('Nova masmorra').first;
    await tester.ensureVisible(nova);
    await tester.tap(nova);
    await tester.pumpAndSettle();
    expect(find.text('Começar outra masmorra?'), findsOneWidget);
    await tester.tap(find.text('Continuar nesta'));
    await tester.pumpAndSettle();
    expect(find.text('Sala 1'), findsOneWidget);

    await tester.ensureVisible(nova);
    await tester.tap(nova);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Nova masmorra').last);
    await tester.pumpAndSettle();
    expect(find.text('Sala 1'), findsNothing);
    expect(find.text('Entrar na masmorra'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
