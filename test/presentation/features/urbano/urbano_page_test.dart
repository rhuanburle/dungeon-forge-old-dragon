import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/presentation/features/urbano/urbano_page.dart';
import 'package:dungeon_forge/services/urban/comercio.dart';
import 'package:dungeon_forge/services/urban/perigos.dart';
import 'package:dungeon_forge/services/urban/urbancrawl.dart';
import 'package:dungeon_forge/theme/app_theme.dart';

Future<void> _abrir(WidgetTester tester, Size tamanho) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: const Scaffold(body: UrbanoPage()),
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
    testWidgets('todos os geradores rolam sem erro em $tamanho', (
      tester,
    ) async {
      await _abrir(tester, tamanho);
      expect(find.text('Eventos urbanos, p. 58 a 68'), findsOneWidget);
      expect(find.text('Dificuldade'), findsOneWidget);
      expect(find.text('Perigo'), findsNothing);
      expect(find.text('Nível da água'), findsOneWidget);
      for (final botao in const [
        'Rolar localidade',
        'Rolar habitante',
        'Rumor',
        'Sussurro',
        'Quadro inteiro',
        'Testar Status',
        'Rolar evento',
        'Correr uma rodada',
        'Casa de obstáculo',
        'Nova perseguição',
        'Rolar construção',
        'Reconhecer galeria',
        'Percorrer trajeto',
        'Explorar um turno',
        'Outro ponto',
        'Rolar telhado',
        'Atravessar',
        'Ver preços',
        'Abrir as portas',
        'Rinha da noite',
        'Começar a briga',
        'Golpe certeiro',
        'Fim da briga',
        'Sacaram armas',
        'Chamar a guarda',
        'Subornar',
        'Reforços',
        'Julgar',
        'Apelar',
        'Pena do Livro II',
        'Fugitivo',
        'Rolar perigo',
      ]) {
        for (var i = 0; i < 3; i++) {
          await _tocar(tester, botao);
        }
      }
      expect(find.textContaining('['), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('noite mostra a opção de crime na lista do dia', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    const chave = 'Crime noturno na lista de Crime do dia';
    expect(find.text(chave), findsNothing);
    await _tocar(tester, 'Dia');
    await _tocar(tester, 'Noite');
    expect(find.text(chave), findsOneWidget);
  });

  testWidgets('cidade mostra o dado fora da folha e os Status', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    const rotulo = 'Dado que caiu fora da folha';
    expect(find.text(rotulo), findsNothing);
    await _tocar(tester, 'Grupo urbano pequeno (aleatório)');
    await _tocar(tester, 'Cidade ou Metrópole');
    expect(find.text(rotulo), findsOneWidget);
    await _tocar(tester, 'Rolar localidade');
    expect(find.textContaining('Status 5 – Distrito Nobre'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('o mercado segue a localidade gerada', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    await _tocar(tester, 'Grupo urbano pequeno (aleatório)');
    await _tocar(tester, 'Aldeia');
    await _tocar(tester, 'Rolar localidade');
    await _tocar(tester, 'Ver preços');
    expect(find.text('Mercado de aldeia'), findsOneWidget);
    expect(find.text('Teto de preços'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('outra localidade do mesmo tamanho desfaz a escolha à mão', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    await _tocar(tester, 'Grupo urbano pequeno (aleatório)');
    await _tocar(tester, 'Aldeia');
    await _tocar(tester, 'Rolar localidade');
    final seletor = find.byType(DropdownButtonFormField<GrupoUrbano>);
    await tester.ensureVisible(seletor);
    await tester.tap(seletor);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Metrópole').last);
    await tester.pumpAndSettle();
    await _tocar(tester, 'Ver preços');
    expect(find.text('Mercado de metrópole'), findsOneWidget);
    await _tocar(tester, 'Rolar localidade');
    expect(find.text('Mercado de aldeia'), findsOneWidget);
  });

  testWidgets('impostos calculam ao contar e mostram a tabela', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    await tester.ensureVisible(find.byTooltip('Mais armas'));
    await tester.tap(find.byTooltip('Mais armas'));
    await tester.pump();
    await tester.tap(find.byTooltip('Mais armas'));
    await tester.pumpAndSettle();
    expect(find.text('Na entrada: 2 PO'), findsOneWidget);
    await _tocar(tester, 'Ver os outros impostos');
    expect(find.text('Funerária'), findsOneWidget);
    await _tocar(tester, 'Esconder os outros impostos');
    expect(find.text('Funerária'), findsNothing);
  });

  testWidgets('telhados: sobrecarga só aparece com não ladrões', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    expect(find.byTooltip('Mais com sobrecarga'), findsNothing);
    await tester.ensureVisible(find.byTooltip('Mais não ladrões'));
    await tester.tap(find.byTooltip('Mais não ladrões'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Mais com sobrecarga'), findsOneWidget);
    await _tocar(tester, 'Atravessar');
    expect(find.textContaining('Não ladrão 1, 1 em 1d6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('perseguição: o obstáculo vale para a próxima rodada', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    await _tocar(tester, 'Correr uma rodada');
    expect(find.text('Rodada 1'), findsOneWidget);
    await _tocar(tester, 'Casa de obstáculo');
    expect(find.textContaining('Obstáculo nas ruas'), findsOneWidget);
    await _tocar(tester, 'Correr uma rodada');
    expect(find.text('Rodada 2'), findsOneWidget);
    await _tocar(tester, 'Nova perseguição');
    expect(find.text('Rodada 2'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('briga: a multidão segue os brigões contados', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    await tester.ensureVisible(find.byTooltip('Mais marinheiros'));
    await tester.tap(find.byTooltip('Mais marinheiros'));
    await tester.pump();
    await tester.tap(find.byTooltip('Mais marinheiros'));
    await tester.pumpAndSettle();
    await _tocar(tester, 'Começar a briga');
    expect(find.text('A briga começa: 2 brigões'), findsOneWidget);
    await _tocar(tester, 'Fim da briga');
    expect(find.text('Fim da briga'), findsNWidgets(2));
    expect(find.textContaining('Verdadeiro, confirmado'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('perigos: cada um rola, e o monstro tem rodadas', (tester) async {
    await _abrir(tester, const Size(420, 900));
    // O monstro por último, para as rodadas.
    for (final p in [
      ...PerigoUrbano.values.where((p) => p != PerigoUrbano.monstro),
      PerigoUrbano.monstro,
    ]) {
      final seletor = find.byType(DropdownButtonFormField<PerigoUrbano>);
      await tester.ensureVisible(seletor);
      await tester.tap(seletor);
      await tester.pumpAndSettle();
      await tester.tap(find.text(p.rotulo).last);
      await tester.pumpAndSettle();
      await _tocar(tester, 'Rolar perigo');
      expect(find.text(p.rotulo), findsWidgets);
    }
    await _tocar(tester, 'Rodada do monstro');
    await _tocar(tester, 'Rodada do monstro');
    expect(find.textContaining('Rodada 2'), findsOneWidget);
    await _tocar(tester, 'Nova luta');
    expect(tester.takeException(), isNull);
  });

  testWidgets('facções: criar, reagir, turno e tirar', (tester) async {
    await _abrir(tester, const Size(420, 900));
    expect(find.text('Turno de facções'), findsNothing);
    await _tocar(tester, 'Nova facção');
    expect(find.text('Facções da cidade'), findsOneWidget);
    await _tocar(tester, 'Nova facção');
    for (final botao in const [
      'Turno de facções',
      'Reação',
      'O grupo atrapalhou',
      'Atrapalhou o grupo',
    ]) {
      for (var i = 0; i < 4; i++) {
        await _tocar(tester, botao);
      }
    }
    if (find.text('Teste de vingança').evaluate().isNotEmpty) {
      await _tocar(tester, 'Teste de vingança');
    }
    await _tocar(tester, 'Tirar a facção');
    await _tocar(tester, 'Tirar a facção');
    expect(find.text('Facções da cidade'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('marco urbano: dias até o fim da estadia', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    await tester.ensureVisible(find.byTooltip('Mais acampados'));
    await tester.tap(find.byTooltip('Mais acampados'));
    await tester.pumpAndSettle();
    await _tocar(tester, 'Manhã no Arredor');
    expect(find.textContaining('Acampado 1, 2d6'), findsOneWidget);
    await _tocar(tester, 'Bebedeira');
    expect(find.text('Bebedeira na taverna'), findsOneWidget);
    expect(find.text('Rumor'), findsWidgets);
    await _tocar(tester, 'Estoques');
    await _tocar(tester, 'Localidades');
    expect(find.textContaining('Torre do Mago'), findsWidgets);
    for (
      var i = 0;
      i < 30 && find.text('Fim do dia').evaluate().isNotEmpty;
      i++
    ) {
      await _tocar(tester, 'Fim do dia');
    }
    await _tocar(tester, 'Nova estadia');
    expect(find.text('Dia 1, trilha de ocorrências em 1.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('urbancrawl: trajeto pelos caminhos, atalhos e relógio', (
    tester,
  ) async {
    await _abrir(tester, const Size(1400, 1000));
    for (final caminho in CaminhoUrbano.values.reversed) {
      final seletor = find.byType(DropdownButtonFormField<CaminhoUrbano>);
      await tester.ensureVisible(seletor);
      await tester.tap(seletor);
      await tester.pumpAndSettle();
      await tester.tap(find.text(caminho.rotulo).last);
      await tester.pumpAndSettle();
      await _tocar(tester, 'Percorrer trajeto');
      expect(find.text('Trajeto: ${caminho.curto}'), findsOneWidget);
    }
    await _tocar(tester, 'Abrir atalho');
    if (find.text('Abrir atalho').evaluate().isNotEmpty) {
      await _tocar(tester, 'Abrir atalho');
    }
    expect(find.text('Abrir atalho'), findsNothing);
    await _tocar(tester, 'Outro ponto');
    expect(find.text('Abrir atalho'), findsOneWidget);
    await _tocar(tester, 'Zerar o relógio');
    expect(find.text('Relógio: 0 turnos (0 min).'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('crime especial não tem apelação', (tester) async {
    await _abrir(tester, const Size(1400, 1000));
    expect(find.text('Apelar'), findsOneWidget);
    await _tocar(tester, 'Leve');
    await _tocar(tester, 'Especial');
    expect(find.text('Apelar'), findsNothing);
    await _tocar(tester, 'Julgar');
    expect(find.text('Condenado'), findsOneWidget);
  });
}
