// Tela de Salvos no celular e na tela larga.

import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/presentation/features/salvos/salvos_page.dart';
import 'package:dungeon_forge/services/salvos_service.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  setUp(() => SalvosService.instance.usarCaixa(_CaixaEmMemoria()));
  tearDown(() => SalvosService.instance.usarCaixa(null));

  Future<void> abrir(WidgetTester tester, Size tamanho) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => SalvosService.instance.salvar(
        Secao.masmorras,
        Documento(
          titulo: 'Cripta',
          subtitulo: 'Masmorra',
          blocos: [
            for (var i = 1; i <= 30; i++)
              Bloco('Sala $i', paragrafos: ['Uma sala comprida.']),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: SalvosPage()),
      ),
    );
    await tester.pump();
  }

  testWidgets('no celular o item abre numa tela só dele', (tester) async {
    await abrir(tester, const Size(375, 700));
    await tester.ensureVisible(find.text('Abrir'));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    // Tela própria, com as ações antes do documento.
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.text('Markdown'), findsOneWidget);
    expect(find.text('Apagar'), findsOneWidget);
    final acoes = tester.getTopLeft(find.text('Markdown')).dy;
    expect(acoes, lessThan(tester.getTopLeft(find.text('Sala 1')).dy));
    expect(acoes, lessThan(700));

    // Apagar fecha a tela e o item some da lista.
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Apagar'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Cripta'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('na tela larga abre na lista, com as ações em cima', (
    tester,
  ) async {
    await abrir(tester, const Size(1400, 1000));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(AppBar), findsNothing);
    final acoes = tester.getTopLeft(find.text('Markdown')).dy;
    expect(acoes, lessThan(tester.getTopLeft(find.text('Sala 1')).dy));
    // "Fechar" fica em cima e no fim do item.
    expect(find.text('Fechar'), findsNWidgets(2));
    await tester.tap(find.text('Fechar').first);
    await tester.pump();
    expect(find.text('Markdown'), findsNothing);
  });

  testWidgets('renomear fecha o diálogo sem erro e grava o nome', (
    tester,
  ) async {
    await abrir(tester, const Size(1400, 1000));
    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Renomear'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Cripta Velha',
    );
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Renomear'));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });
    // A animação de fechar ainda desenha o campo: o controlador não pode
    // ter sido descartado antes dela.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
    expect(SalvosService.instance.todos().single.titulo, 'Cripta Velha');
  });

  testWidgets('item que não abre é avisado e continua no Baixar tudo', (
    tester,
  ) async {
    final caixa = _CaixaEmMemoria();
    SalvosService.instance.usarCaixa(caixa);
    await caixa.put('futuro', '{"v": 2, "id": "futuro"}');
    // Estragado de vez: não entra no aviso.
    await caixa.put('torto', '{não é json');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: SalvosPage()),
      ),
    );
    expect(find.textContaining('1 item guardado não abre'), findsOneWidget);
    expect(find.text('Baixar tudo'), findsOneWidget);
    expect(find.textContaining('Nada guardado ainda'), findsNothing);
  });
}

/// Caixa do Hive só em memória: a de disco não termina de gravar dentro do
/// relógio falso dos widget tests.
class _CaixaEmMemoria implements Box<String> {
  final _dados = <dynamic, String>{};

  @override
  Iterable<String> get values => _dados.values;

  @override
  Iterable<dynamic> get keys => _dados.keys;

  @override
  bool containsKey(dynamic key) => _dados.containsKey(key);

  @override
  String? get(dynamic key, {String? defaultValue}) =>
      _dados[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, String value) async => _dados[key] = value;

  @override
  Future<void> delete(dynamic key) async => _dados.remove(key);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
