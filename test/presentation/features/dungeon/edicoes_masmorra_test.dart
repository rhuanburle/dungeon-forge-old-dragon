// O Mestre reescreve a masmorra por cima do que saiu nas tabelas.

import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/dungeon.dart';
import 'package:dungeon_forge/models/room.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_documento.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_page.dart';
import 'package:dungeon_forge/presentation/features/salvos/salvos_page.dart';
import 'package:dungeon_forge/presentation/shared/widgets/edicao.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Room _sala(int n, {String trap = '', String monster1 = ''}) => Room(
  index: n,
  type: trap.isEmpty ? 'Sala Comum (cripta)' : 'Armadilha ($trap)',
  air: 'sem corrente de ar',
  smell: 'cheiro de mofo',
  sound: 'nenhum som especial',
  item: 'móveis velhos',
  specialItem: '',
  monster1: monster1,
  monster2: '',
  trap: trap,
  specialTrap: '',
  roomCommon: '',
  roomSpecial: '',
  roomSpecial2: '',
  treasure: 'Nenhum',
  specialTreasure: '',
  magicItem: '',
);

Dungeon _masmorra() => Dungeon(
  type: 'Covil Desabitado',
  builderOrInhabitant: 'Anões',
  status: 'Extintos',
  objective: 'Defender um livro',
  location: 'Pântano Fétido',
  entry: 'Fissura numa Rocha',
  roomsCount: 2,
  occupant1: 'Orcs',
  occupant2: 'Kobolds',
  leader: 'Ogro',
  rumor1: 'Um dos Orcs foi visto na aldeia',
  rooms: [_sala(1), _sala(2, trap: 'Bloco que Cai')],
);

String _valor(List<CampoSala> campos, String rotulo) =>
    campos.where((c) => c.rotulo == rotulo).map((c) => c.valor).join();

void main() {
  test('troca, apaga e acrescenta linhas da sala', () {
    final e = EdicoesMasmorra();
    final s = _sala(1);
    final campos = e.editaveisSala(s);
    expect(campos.map((c) => c.rotulo), containsAll(['Ar', 'Item', 'Monstros', rotuloAnotacoes]));

    final valores = [
      for (final c in campos)
        switch (c.rotulo) {
          'Cheiro' => 'fedor de carniça',
          'Item' => '',
          rotuloAnotacoes => 'O ogro dorme atrás da cortina.',
          _ => c.valor,
        },
    ];
    e.gravarSala(s, 'Sala Comum (cripta)', campos, valores);

    final depois = e.sala(s);
    expect(_valor(depois, 'Cheiro'), 'fedor de carniça');
    expect(depois.any((c) => c.rotulo == 'Item'), isFalse);
    expect(_valor(depois, rotuloAnotacoes), 'O ogro dorme atrás da cortina.');
    expect(_valor(depois, 'Ar'), 'sem corrente de ar');
    expect(campos.map((c) => c.rotulo).toList(), [
      'Ar', 'Cheiro', 'Som', 'Item', 'Monstros', 'Tesouro', rotuloAnotacoes,
    ]);
    expect(e.salaEditada(1), isTrue);
    expect(e.salaEditada(2), isFalse);

    e.limparSala(1);
    expect(e.vazia, isTrue);
    expect(_valor(e.sala(s), 'Cheiro'), 'cheiro de mofo');
  });

  test('o texto do Mestre substitui a armadilha do livro', () {
    final e = EdicoesMasmorra();
    final s = _sala(2, trap: 'Bloco que Cai');
    final campos = e.editaveisSala(s);
    final armadilha = campos.firstWhere((c) => c.rotulo == 'Armadilha');
    expect(armadilha.valor, startsWith('Bloco que Cai:'));
    e.gravarSala(s, null, campos, [
      for (final c in campos) c.rotulo == 'Armadilha' ? 'Lâminas giram no piso.' : c.valor,
    ]);
    final linha = e.sala(s).firstWhere((c) => c.rotulo == 'Armadilha');
    expect(linha.valor, 'Lâminas giram no piso.');
    expect(linha.nota, isNull);
  });

  test('o documento exportado leva o nome, a ficha e as salas editadas', () {
    final d = _masmorra();
    final e = EdicoesMasmorra();
    final ficha = e.editaveisFicha(d);
    expect(ficha.map((c) => c.rotulo), isNot(contains('Salas')));
    e.gravarFicha(d, 'Cripta do Rei Ávido', ficha, [
      for (final c in ficha) c.rotulo == 'Objetivo' ? 'Resgatar a princesa' : c.valor,
    ]);
    final sala = e.editaveisSala(d.rooms.first);
    e.gravarSala(d.rooms.first, 'Capela profanada', sala, [for (final c in sala) c.valor]);

    final doc = dungeonParaDocumento(d, e);
    expect(doc.titulo, 'Cripta do Rei Ávido');
    expect(doc.subtitulo, 'Resgatar a princesa, Pântano Fétido');
    expect(doc.blocos[1].titulo, 'Sala 1: Capela profanada');
    expect(doc.blocos[2].titulo, 'Sala 2: Armadilha (Bloco que Cai)');

    // Sem edição, o documento é o das tabelas.
    expect(dungeonParaDocumento(d).titulo, 'Covil Desabitado');
  });

  test('a sala principal leva o Líder, com a troca do Mestre (LB1 p.144)', () {
    final d = _masmorra();
    final e = EdicoesMasmorra();
    final ficha = e.editaveisFicha(d);
    e.gravarFicha(d, null, ficha, [
      for (final c in ficha) c.rotulo == 'Líder' ? 'Troll' : c.valor,
    ]);
    final doc = dungeonParaDocumento(d, e, 2);
    final campos = {for (final c in doc.blocos[0].campos) c.rotulo: c.valor};
    expect(campos['Sala principal'], 'Sala 2');
    expect(doc.blocos[2].titulo, 'Sala 2, sala principal: Armadilha (Bloco que Cai)');
    expect(doc.blocos[2].campos.last.rotulo, 'Líder');
    expect(doc.blocos[2].campos.last.valor, startsWith('Troll'));
    expect(doc.blocos[1].campos.any((c) => c.rotulo == 'Líder'), isFalse);
  });

  test('trocar o ocupante na ficha muda as salas, o rumor e a linha Ficha', () {
    final d = Dungeon(
      type: 'Covil Desabitado',
      builderOrInhabitant: 'Anões',
      status: 'Extintos',
      objective: 'Defender um livro',
      location: 'Pântano Fétido',
      entry: 'Fissura numa Rocha',
      roomsCount: 2,
      occupant1: 'Orcs',
      occupant2: 'Kobolds',
      leader: 'Ogro',
      occupant1Quantity: '1d6 × 10: 40',
      occupant2Quantity: '6d10: 33',
      rumor1: 'Um dos Orcs foi visto na aldeia',
      rooms: [
        _sala(1, monster1: 'Orcs'),
        _sala(2, monster1: 'Kobolds', trap: 'Bloco que Cai'),
      ],
    );
    final e = EdicoesMasmorra();
    final ficha = e.editaveisFicha(d);
    expect(
      ficha.firstWhere((c) => c.rotulo == 'Ocupantes').valor,
      'Orcs, 1d6 × 10: 40 e Kobolds, 6d10: 33',
    );
    e.gravarFicha(d, null, ficha, [
      for (final c in ficha)
        switch (c.rotulo) {
          'Ocupantes' => 'Harpias, 12 e Kobolds, 6d10: 33',
          'Líder' => 'Troll',
          _ => c.valor,
        },
    ]);

    expect(_valor(e.sala(d.rooms[0]), 'Monstros'), 'Harpias');
    expect(_valor(e.sala(d.rooms[1]), 'Monstros'), 'Kobolds');
    // Harpia é feminino: o rumor concorda.
    expect(_valor(e.ficha(d), 'Rumor'), 'Uma das Harpias foi vista na aldeia');
    final linhaFicha = _valor(e.ficha(d), 'Ficha');
    expect(linhaFicha, contains('Harpias'));
    expect(linhaFicha, contains('Troll'));
    expect(linhaFicha, isNot(contains('Orcs')));
    expect(linhaFicha, isNot(contains('Ogro')));

    // O documento leva a troca; restaurar a ficha desfaz.
    final doc = dungeonParaDocumento(d, e);
    expect(
      doc.blocos[1].campos.firstWhere((c) => c.rotulo == 'Monstros').valor,
      'Harpias',
    );
    e.limparFicha();
    expect(_valor(e.sala(d.rooms[0]), 'Monstros'), 'Orcs');
    expect(_valor(e.ficha(d), 'Rumor'), 'Um dos Orcs foi visto na aldeia');
  });

  test('inverter os ocupantes troca o sujeito do rumor uma vez só', () {
    const trocas = {'Orcs': 'Kobolds', 'Kobolds': 'Orcs'};
    expect(
      rumorComTrocas('Um dos Orcs foi visto na aldeia', trocas),
      'Um dos Kobolds foi visto na aldeia',
    );
    expect(
      rumorComTrocas('Um dos Kobolds decapitado foi visto na aldeia', trocas),
      'Um dos Orcs decapitado foi visto na aldeia',
    );
  });

  test('nomeSemQuantidade desfaz o rótulo da ficha', () {
    expect(nomeSemQuantidade('Orcs, 1d6 × 10: 40'), 'Orcs');
    expect(nomeSemQuantidade('Lobo (solitário)'), 'Lobo');
    expect(nomeSemQuantidade('Hidra (5 cabeças, solitária)'), 'Hidra (5 cabeças)');
    expect(nomeSemQuantidade('Gnolls (12)'), 'Gnolls');
    expect(nomeSemQuantidade('Gnolls, 12'), 'Gnolls');
    expect(nomeSemQuantidade('Troll'), 'Troll');
  });

  test('pôr ou tirar Porta Secreta numa sala muda a planta', () {
    final d = _masmorra();
    final e = EdicoesMasmorra();
    expect(e.salasComPortaSecreta(d.rooms), isEmpty);

    final s = d.rooms[1];
    var campos = e.editaveisSala(s);
    e.gravarSala(s, null, campos, [
      for (final c in campos) c.rotulo == 'Armadilha' ? 'Porta Secreta atrás da estante' : c.valor,
    ]);
    expect(e.salasComPortaSecreta(d.rooms), [2]);

    // Falar da porta não é ter a porta.
    campos = e.editaveisSala(s);
    e.gravarSala(s, null, campos, [
      for (final c in campos) c.rotulo == 'Armadilha' ? 'Não há porta secreta aqui' : c.valor,
    ]);
    expect(e.salasComPortaSecreta(d.rooms), isEmpty);

    final secreta = _sala(1, trap: 'Porta Secreta');
    expect(e.salasComPortaSecreta([secreta]), [1]);
    campos = e.editaveisSala(secreta);
    e.gravarSala(secreta, null, campos, [
      for (final c in campos) c.rotulo == 'Armadilha' ? '' : c.valor,
    ]);
    expect(e.salasComPortaSecreta([secreta]), isEmpty);
  });

  testWidgets('Editar numa sala abre as caixas e grava o texto', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const Scaffold(body: DungeonPage())),
    );
    await tester.pump();

    // O primeiro "Editar" é o da ficha; o segundo, o da sala 1.
    final editar = find.text('Editar').at(1);
    await tester.ensureVisible(editar);
    await tester.tap(editar);
    await tester.pump();

    final notas = find.widgetWithText(TextField, rotuloAnotacoes);
    await tester.ensureVisible(notas);
    await tester.enterText(notas, 'Uma estátua de olhos de rubi.');
    final pronto = find.text('Pronto');
    await tester.ensureVisible(pronto);
    await tester.tap(pronto);
    await tester.pump();

    expect(find.text('Uma estátua de olhos de rubi.'), findsOneWidget);
    expect(find.text('Editada'), findsOneWidget);
    expect(find.text('Pronto'), findsNothing);
  });

  testWidgets('item salvo: Editar reescreve o bloco', (tester) async {
    Documento? novo;
    final doc = Documento(
      titulo: 'Encontro',
      blocos: [
        Bloco('Lobos', campos: [Campo('Quantidade', '6'), Campo('Reação', 'hostil')]),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: DocumentoView(doc, aoMudar: (d) => novo = d),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Editar'));
    await tester.pump();
    await tester.enterText(find.widgetWithText(TextField, 'Reação'), '');
    await tester.enterText(find.widgetWithText(TextField, rotuloAnotacoes), 'Fogem do fogo.');
    await tester.tap(find.text('Pronto'));
    await tester.pump();

    final b = novo!.blocos.single;
    expect(b.titulo, 'Lobos');
    expect([for (final c in b.campos) '${c.rotulo}: ${c.valor}'], [
      'Quantidade: 6',
      '$rotuloAnotacoes: Fogem do fogo.',
    ]);
  });
}
