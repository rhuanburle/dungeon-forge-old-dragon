// Página e documento de Masmorras (Tabelas 9.1 a 9.3 do LB1).

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/dungeon.dart';
import 'package:dungeon_forge/models/room.dart';
import 'package:dungeon_forge/presentation/features/dungeon/cartao_sala.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_documento.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_page.dart';
import 'package:dungeon_forge/presentation/shared/widgets/parchment.dart';
import 'package:dungeon_forge/services/gerador_de_masmorras.dart';
import 'package:dungeon_forge/services/sessao_service.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';

Room _sala({
  String type = 'Sala Comum (cripta)',
  String common = '',
  String special = '',
  String special2 = '',
  String trap = '',
  String specialTrap = '',
  String treasure = 'Nenhum',
  String specialTreasure = '',
  String magicItem = '',
}) => Room(
  index: 1,
  type: type,
  air: 'sem corrente de ar',
  smell: 'sem cheiro especial',
  sound: 'nenhum som especial',
  item: 'móveis velhos',
  specialItem: '',
  monster1: '',
  monster2: '',
  trap: trap,
  specialTrap: specialTrap,
  roomCommon: common,
  roomSpecial: special,
  roomSpecial2: special2,
  treasure: treasure,
  specialTreasure: specialTreasure,
  magicItem: magicItem,
);

void main() {
  group('Campos da sala (mesma lista na tela e no documento)', () {
    test('detalhe que já está no título não se repete', () {
      final campos = camposDaSala(
        _sala(
          type: 'Sala Comum (laboratório mágico)',
          common: 'laboratório mágico',
          special: 'laboratório mágico',
          special2: 'laboratório mágico',
        ),
      );
      expect(campos.map((c) => c.valor), isNot(contains('laboratório mágico')));
    });

    test('armadilha aparece uma vez, com o resumo da regra (LB1 p. 148)', () {
      final campos = camposDaSala(
        _sala(type: 'Armadilha (Bloco que Cai)', trap: 'Bloco que Cai'),
      );
      final armadilhas = campos.where((c) => c.rotulo.contains('Armadilha'));
      expect(armadilhas, hasLength(1));
      final a = armadilhas.single;
      expect(
        a.nota,
        'Bloco que Cai: uma pedra despenca do teto. 1d10 de dano em quem estiver embaixo.',
      );
      expect(a.destaque, 'Bloco que Cai');
      expect(a.textoCompleto, a.nota);
    });

    test(
      'toda armadilha das colunas 11 e 12 tem texto começando pelo nome',
      () {
        for (final nome in [
          ...Trap.values
              .where((t) => t != Trap.specialTrap)
              .map((t) => t.description),
          ...SpecialTrap.values.map((t) => t.description),
        ]) {
          final texto = descricaoArmadilha(nome);
          expect(texto, isNotNull, reason: nome);
          expect(texto!.startsWith(nome), isTrue, reason: texto);
        }
      },
    );

    test('"Tesouro Especial" e "Item Mágico" não repetem o rótulo', () {
      final campos = camposDaSala(
        _sala(
          treasure: 'Tesouro Especial',
          specialTreasure: '300 PP + 20 PO',
          magicItem: 'Poção de Cura',
        ),
      );
      expect(campos.map((c) => c.rotulo), isNot(contains('Tesouro')));
      expect(campos.map((c) => c.rotulo), contains('Tesouro especial'));
      expect(campos.map((c) => c.rotulo), contains('Item mágico'));
    });

    test('documento exportado sem valores repetidos nem reticências', () {
      for (int seed = 0; seed < 40; seed++) {
        final d = GeradorDeMasmorras(
          dice: DiceRoller.withSeed(seed),
        ).generate(level: 3, theme: '');
        final doc = dungeonParaDocumento(d);
        for (final bloco in doc.blocos.skip(1)) {
          final valores = bloco.campos.map((c) => c.valor).toList();
          expect(valores.toSet().length, valores.length, reason: '$valores');
          for (final v in valores) {
            expect(v, isNot(contains('…')), reason: bloco.titulo);
            expect(v, isNot(matches(RegExp(r'\b1 (Gemas|Objetos)\b'))));
            expect(v, isNot(matches(RegExp(r'\d{4,} P[OP]'))), reason: v);
          }
        }
      }
    });
  });

  group('Ficha da masmorra', () {
    test('a coluna 3 fala dos construtores', () {
      final d = Dungeon(
        type: 'Cavernas Naturais',
        builderOrInhabitant: 'Anões',
        status: 'Em outro local',
        objective: 'Esconder um livro que está desaparecido',
        location: 'Montanha Gelada',
        entry: 'Pequena Gruta',
        roomsCount: 9,
        occupant1: 'Orc',
        occupant2: 'Lobo',
        leader: 'Hidra (5 cabeças)',
        occupant1Quantity: '5',
        occupant2Quantity: 'solitário',
        leaderQuantity: 'solitária',
        size: 'Pequena',
        rumor1: 'Um camponês bêbado amaldiçoou a aldeia vizinha próxima',
        rooms: const [],
      );
      final campos = {for (final c in camposDaMasmorra(d)) c.rotulo: c.valor};
      expect(campos['Construída ou habitada por'], 'Anões');
      expect(campos['Os construtores estão'], 'em outro local');
      expect(campos['Porte'], 'Pequena');
      expect(campos['Ocupantes'], 'Orc (5) e Lobo (solitário)');
      expect(campos['Líder'], 'Hidra (5 cabeças, solitária)');
      expect(campos.containsKey('Estado'), isFalse);
    });

    test(
      'com encontros, ocupantes têm quantidade e o monstro novo é sorteado',
      () {
        var algumNovo = false;
        for (int seed = 0; seed < 20; seed++) {
          final d = GeradorDeMasmorras(dice: DiceRoller.withSeed(seed))
              .generate(
                level: 3,
                theme: '',
                terrainType: TerrainType.subterranean,
                difficultyLevel: DifficultyLevel.medium,
                partyLevel: PartyLevel.heroic,
                useEncounterTables: true,
              );
          expect(d.occupant1Quantity, isNotEmpty);
          expect(d.occupant2Quantity, isNotEmpty);
          // O Líder é um só, e as três posições não repetem a criatura.
          expect(d.leaderQuantity, isEmpty);
          expect({d.occupant1, d.occupant2, d.leader}.length, 3);
          for (final r in d.rooms) {
            expect(r.monster1, isNot('Um monstro novo à escolha do Mestre'));
            if (r.type == 'Monstro' && r.monster1.contains('(')) {
              algumNovo = true;
            }
          }
        }
        expect(algumNovo, isTrue);
      },
    );
  });

  group('Página', () {
    Future<void> abrir(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DungeonPage()),
        ),
      );
      await tester.pump();
    }

    testWidgets('mínimo maior que o máximo troca os dois e avisa', (
      tester,
    ) async {
      await abrir(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Mínimo'), '10');
      await tester.enterText(find.widgetWithText(TextField, 'Máximo'), '4');
      final gerar = find.text('Gerar com estes ajustes');
      await tester.ensureVisible(gerar);
      await tester.tap(gerar);
      await tester.pump();
      expect(
        find.textContaining('O mínimo era maior que o máximo'),
        findsOneWidget,
      );
      expect(find.text('Os construtores estão'), findsOneWidget);
      expect(find.text('Estado'), findsNothing);
    });

    testWidgets('encontros não ligam o tesouro por nível', (tester) async {
      await abrir(tester);
      // As chaves dos ajustes; a do mapa (masmorra escura) fica de fora.
      final ajustes = find.descendant(
        of: find.ancestor(
          of: find.text('Gerar com estes ajustes'),
          matching: find.byType(Painel),
        ),
        matching: find.byType(Switch),
      );
      // Encontros, tesouro por nível e itens mágicos do Livro II.
      expect(ajustes, findsNWidgets(3));
      await tester.ensureVisible(ajustes.first);
      await tester.tap(ajustes.first);
      await tester.pump();
      final switches = tester.widgetList<Switch>(ajustes).toList();
      expect(switches.first.value, isTrue);
      expect(switches[1].value, isFalse);
      expect(find.text('Dificuldade da tabela'), findsOneWidget);
      expect(find.text('Perigo'), findsNothing);
    });

    for (final largura in [1400.0, 420.0]) {
      testWidgets('item mágico do Livro II rola em $largura px (LB2 8.2)', (
        tester,
      ) async {
        tester.view.physicalSize = Size(largura, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: DungeonPage()),
          ),
        );
        await tester.pump();
        expect(find.text('Fonte'), findsNothing);
        final rolar = find.text('Rolar item mágico');
        await tester.ensureVisible(rolar);
        await tester.tap(rolar);
        await tester.pump();
        expect(find.text('Fonte'), findsOneWidget);
        expect(find.textContaining('LB2 Tabela 8.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('relógio de turnos: tocha, descanso e errante (LB1 p.70-72)', (
      tester,
    ) async {
      await abrir(tester);
      Future<void> tocar(String rotulo) async {
        final botao = find.text(rotulo);
        await tester.ensureVisible(botao);
        await tester.tap(botao);
        await tester.pumpAndSettle();
      }

      await tocar('Passar um turno');
      expect(find.text('Turno 1: nada se move.'), findsOneWidget);
      final acender = find.byTooltip('Acender uma luz');
      await tester.ensureVisible(acender);
      await tester.tap(acender);
      await tester.pumpAndSettle();
      await tocar('Tocha (6 turnos)');
      expect(find.textContaining('tocha: 6 turnos'), findsOneWidget);
      expect(find.textContaining('turno 2: 1-2 em 1d6 (luz acesa)'), findsOne);
      await tocar('Passar um turno');
      // O 2º turno rola o errante, e a tocha acesa sobe a chance.
      expect(find.textContaining('Turno 2: 1-2 em 1d6, saiu'), findsOneWidget);
      expect(find.text('20 min'), findsOneWidget);
      await tocar('Descansar um turno');
      expect(find.textContaining('Turno 3, descanso'), findsOneWidget);
      expect(find.textContaining('tocha: 4 turnos'), findsOneWidget);

      // Desfazer volta o descanso; a tecla T passa o turno de novo.
      await tocar('Desfazer');
      expect(find.textContaining('Turno 3, descanso'), findsNothing);
      expect(find.textContaining('tocha: 5 turnos'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pump();
      expect(find.textContaining('Turno 3: '), findsOneWidget);

      // A barra do pé da página passa o turno sem rolar até o painel.
      await tester.tap(find.text('Passar turno'));
      await tester.pump();
      expect(find.textContaining('Turno 4'), findsWidgets);

      // Outra masmorra zera o relógio.
      final nova = find.text('Nova masmorra');
      await tester.ensureVisible(nova);
      await tester.tap(nova);
      await tester.pump();
      expect(find.text('0 min'), findsOneWidget);
    });
  });

  testWidgets('num cartão largo, "O grupo está aqui" fica na borda direita', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 700,
              child: CartaoSala(
                sala: _sala(),
                tipo: 'Sala Comum',
                campos: const [],
                editada: false,
                aoEditar: () {},
                entrada: false,
                atual: true,
                visitada: true,
                aoMarcar: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final cartao = find.byType(CartaoSala);
    final rotulo = find.text('O grupo está aqui');
    // Só o recuo do Painel entre o rótulo e a borda.
    expect(
      tester.getRect(cartao).right - tester.getRect(rotulo).right,
      lessThan(40),
    );
  });

  group('Mapa', () {
    testWidgets('masmorra escura com luz nas salas marcadas', (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DungeonPage()),
        ),
      );
      await tester.pump();
      final escura = find.text('Masmorra escura na mesa virtual');
      await tester.ensureVisible(escura);
      await tester.tap(escura);
      await tester.pump();
      expect(find.textContaining('Salas com uma tocha acesa (9 m'), findsOne);
      final sala = find.widgetWithText(FilterChip, '1');
      await tester.ensureVisible(sala);
      await tester.tap(sala);
      await tester.pump();
      expect(tester.widget<FilterChip>(sala).selected, isTrue);
      final baixar = find.text('Baixar');
      await tester.ensureVisible(baixar);
      await tester.tap(baixar);
      await tester.pumpAndSettle();
      expect(find.text('Para o Foundry (.json)'), findsOneWidget);
      expect(find.text('Copiar macro do Foundry'), findsOneWidget);
    });
  });

  group('Sessão guardada', () {
    late _CaixaEmMemoria caixa;
    setUp(() => SessaoService.instance.usarCaixa(caixa = _CaixaEmMemoria()));
    tearDown(() => SessaoService.instance.usarCaixa(null));

    testWidgets('sessão de antes do relógio abre a mesma masmorra', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget pagina() => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: DungeonPage(key: UniqueKey())),
      );
      await tester.pumpWidget(pagina());
      final gravada = SessaoService.instance.ler('masmorra')!;
      final antiga = Map<String, dynamic>.of(gravada)
        ..remove('v')
        ..remove('relogio')
        ..remove('luzOuBarulho')
        ..remove('registroTurnos');
      SessaoService.instance.gravar('masmorra', antiga);

      await tester.pumpWidget(pagina());
      final depois = SessaoService.instance.ler('masmorra')!;
      expect(
        jsonEncode(depois['masmorra']),
        jsonEncode(gravada['masmorra']),
        reason: 'sem relógio, a masmorra guardada não pode ser trocada',
      );
      expect(find.text('Relógio de turnos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a chave dos itens do Livro II fica na sessão', (tester) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Widget pagina() => MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: DungeonPage(key: UniqueKey())),
      );
      await tester.pumpWidget(pagina());
      // Começa desligada: a saída do Livro I não muda.
      expect(SessaoService.instance.ler('masmorra')!['itensDoLivroII'], false);
      final chave = find.descendant(
        of: find
            .ancestor(
              of: find.text('Itens mágicos do Livro II'),
              matching: find.byType(Row),
            )
            .first,
        matching: find.byType(Switch),
      );
      await tester.ensureVisible(chave);
      await tester.tap(chave);
      await tester.pump();
      expect(SessaoService.instance.ler('masmorra')!['itensDoLivroII'], true);

      await tester.pumpWidget(pagina());
      expect(tester.widget<Switch>(chave).value, isTrue);

      final antiga = Map<String, dynamic>.of(
        SessaoService.instance.ler('masmorra')!,
      )..remove('itensDoLivroII');
      SessaoService.instance.gravar('masmorra', antiga);
      await tester.pumpWidget(pagina());
      expect(tester.widget<Switch>(chave).value, isFalse);
    });

    testWidgets('sessão que não monta fica guardada, não é sobrescrita', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Lê como JSON da versão certa, mas falta a masmorra.
      SessaoService.instance.gravar('masmorra', {'salaAtual': 1});
      final quebrada = jsonEncode({'salaAtual': 1, 'v': 1});

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: DungeonPage()),
        ),
      );
      expect(caixa.get(SessaoService.chaveAnterior('masmorra', 1)), quebrada);
      // A masmorra nova foi gravada no lugar.
      expect(SessaoService.instance.ler('masmorra')?['masmorra'], isNotNull);
    });
  });
}

/// Caixa do Hive só em memória: a de disco não termina de gravar dentro do
/// relógio falso dos widget tests.
class _CaixaEmMemoria implements Box<String> {
  final _dados = <dynamic, String>{};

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
