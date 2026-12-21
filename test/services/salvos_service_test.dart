import 'dart:convert';
import 'dart:io';

import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/presentation/shared/widgets/acoes_documento.dart';
import 'package:dungeon_forge/services/salvos_service.dart';
import 'package:flutter/material.dart';
import 'package:dungeon_forge/utils/aviso_ao_usuario.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

ItemSalvo _item() => ItemSalvo(
  id: '1',
  secao: Secao.masmorras,
  titulo: 'Cripta',
  criadoEm: DateTime(2026, 12, 17),
  documento: const Documento(
    titulo: 'Cripta',
    subtitulo: 'Masmorra',
    blocos: [Bloco('A masmorra')],
  ),
);

void main() {
  test('renomear muda também o título do documento exportado', () {
    final r = _item().renomeado('Cripta do Rei');
    expect(r.titulo, 'Cripta do Rei');
    expect(r.documento.titulo, 'Cripta do Rei');
    expect(r.documento.subtitulo, 'Masmorra');
    expect(r.documento.toMarkdown(), contains('Cripta do Rei'));
  });

  test('o JSON salvo leva a versão do formato', () {
    expect(_item().toJson()['v'], ItemSalvo.versaoFormato);
  });

  test('item antigo, sem versão e renomeado, abre com o título certo', () {
    final json = _item().toJson()
      ..remove('v')
      ..['titulo'] = 'Nome novo';
    final lido = ItemSalvo.fromJson(json);
    expect(lido.titulo, 'Nome novo');
    expect(lido.documento.titulo, 'Nome novo');
  });

  test('sem armazenamento, a lista vem vazia em vez de quebrar', () {
    expect(SalvosService.instance.disponivel, isFalse);
    expect(SalvosService.instance.todos(), isEmpty);
  });

  group('baixar tudo e importar', () {
    late Directory pasta;
    final servico = SalvosService.instance;

    setUp(() async {
      pasta = await Directory.systemTemp.createTemp('salvos_test');
      Hive.init(pasta.path);
      servico.usarCaixa(await Hive.openBox<String>('salvos'));
    });

    tearDown(() async {
      servico.usarCaixa(null);
      await Hive.deleteFromDisk();
      await pasta.delete(recursive: true);
    });

    test('o arquivo baixado volta inteiro em outro navegador', () async {
      await servico.salvar(Secao.masmorras, _item().documento);
      await servico.salvar(
        Secao.urbano,
        const Documento(titulo: 'Porto Cinza', blocos: [Bloco('Rumores')]),
      );
      final arquivo = servico.exportarTudo();
      final antes = [for (final i in servico.todos()) i.toJson()];

      await Hive.box<String>('salvos').clear();
      expect(servico.todos(), isEmpty);

      final r = await servico.importar(arquivo);
      expect(r.importados, 2);
      expect(r.ilegiveis, 0);
      expect([for (final i in servico.todos()) i.toJson()], antes);

      // Importar de novo não duplica: o id é o mesmo.
      final denovo = await servico.importar(arquivo);
      expect(servico.todos(), hasLength(2));
      expect(denovo.iguais, 2);
      expect(
        denovo.resumo,
        '0 itens entraram nos Salvos; 2 já estavam iguais.',
      );
    });

    test('importar não desfaz uma edição feita depois de baixar', () async {
      final item = await servico.salvar(
        Secao.masmorras,
        const Documento(titulo: 'Cripta', blocos: [Bloco('Sala 1')]),
      );
      final arquivo = servico.exportarTudo();
      await servico.renomear(item, 'Cripta do Rei');

      final r = await servico.importar(arquivo);
      expect(r.copias, 1);
      expect(r.importados, 0);
      expect(r.resumo, contains('como cópia "(do arquivo)"'));
      final titulos = {for (final i in servico.todos()) i.titulo};
      expect(titulos, {'Cripta do Rei', 'Cripta (do arquivo)'});

      // A cópia já está aqui: importar outra vez não cria uma terceira.
      await servico.importar(arquivo);
      expect(servico.todos(), hasLength(2));
    });

    test('item que não dá para ler é contado e os outros entram', () async {
      final arquivo = jsonEncode({
        'formato': SalvosService.formatoArquivo,
        'v': 1,
        'salvos': [
          _item().toJson(),
          {'id': 'x'},
        ],
      });
      final r = await servico.importar(arquivo);
      expect(r.importados, 1);
      expect(r.ilegiveis, 1);
      expect(servico.todos().single.titulo, 'Cripta');
    });

    test('restaurar o próprio backup não duplica itens antigos', () async {
      final caixa = Hive.box<String>('salvos');
      // Gravado antes de o formato levar a versão.
      final semVersao = _item().toJson()..remove('v');
      await caixa.put('1', jsonEncode(semVersao));
      // Renomeado antes de o nome ir para o documento.
      final renomeado = {
        ..._item().toJson(),
        'id': '2',
        'titulo': 'Cripta do Rei',
      };
      await caixa.put('2', jsonEncode(renomeado));

      final r = await servico.importar(servico.exportarTudo());
      expect(r.copias, 0);
      expect(r.iguais, 2);
      expect(
        {for (final i in servico.todos()) i.titulo},
        {'Cripta', 'Cripta do Rei'},
      );
    });

    test('item de versão mais nova vai junto no arquivo e volta', () async {
      final caixa = Hive.box<String>('salvos');
      await servico.salvar(Secao.masmorras, _item().documento);
      const novo = '{"v": 2, "id": "futuro", "secao": "masmorras"}';
      const tavernas = '{"v": 1, "id": "t", "secao": "tavernas"}';
      await caixa.put('futuro', novo);
      await caixa.put('t', tavernas);
      // Estragado de vez: nenhuma versão abriria, não vai junto.
      await caixa.put('torto', '{não é json');
      expect(servico.deVersaoMaisNova(), {'futuro': novo, 't': tavernas});

      final arquivo = servico.exportarTudo();
      await caixa.clear();
      final r = await servico.importar(arquivo);
      expect(r.importados, 1);
      expect(r.guardadosSemLer, 2);
      expect(r.resumo, contains('2 não abrem nesta versão'));
      expect(jsonDecode(caixa.get('futuro')!), jsonDecode(novo));
      expect(caixa.get('torto'), isNull);

      // Importar de novo não mexe no que já voltou.
      final denovo = await servico.importar(arquivo);
      expect(denovo.guardadosSemLer, 0);
      expect(caixa.length, 3);
    });

    test(
      'item de versão mais nova no arquivo fica guardado como veio',
      () async {
        final caixa = Hive.box<String>('salvos');
        final tavernas = {..._item().toJson(), 'id': 't', 'secao': 'tavernas'};
        final arquivo = jsonEncode({
          'formato': SalvosService.formatoArquivo,
          'v': 1,
          'salvos': [tavernas],
        });
        final r = await servico.importar(arquivo);
        expect(r.guardadosSemLer, 1);
        expect(r.ilegiveis, 0);
        expect(jsonDecode(caixa.get('t')!), tavernas);
        expect((await servico.importar(arquivo)).iguais, 1);
      },
    );

    test('texto bruto estragado no arquivo só é contado', () async {
      final arquivo = jsonEncode({
        'formato': SalvosService.formatoArquivo,
        'v': 1,
        'salvos': [],
        'brutos': [
          {'id': 'x', 'texto': '{estragado'},
        ],
      });
      final r = await servico.importar(arquivo);
      expect(r.ilegiveis, 1);
      expect(r.guardadosSemLer, 0);
      expect(Hive.box<String>('salvos').length, 0);
    });

    test('cópia ao lado leva o próprio id dentro dela', () async {
      final caixa = Hive.box<String>('salvos');
      await servico.salvar(Secao.masmorras, _item().documento);
      final daqui = servico.todos().single.id;
      final deLa = {..._item().toJson(), 'id': daqui, 'secao': 'tavernas'};
      final arquivo = jsonEncode({
        'formato': SalvosService.formatoArquivo,
        'v': 1,
        // O mesmo item chega pela lista e como texto, com outros espaços.
        'salvos': [deLa],
        'brutos': [
          {
            'id': daqui,
            'texto': const JsonEncoder.withIndent('  ').convert(deLa),
          },
        ],
      });
      final r = await servico.importar(arquivo);
      expect(r.guardadosSemLer, 1);
      expect(r.iguais, 1);
      final copia = jsonDecode(caixa.get('$daqui-arquivo')!) as Map;
      expect(copia['id'], '$daqui-arquivo');
      expect(copia['secao'], 'tavernas');
      expect(caixa.length, 2);

      final denovo = await servico.importar(arquivo);
      expect(denovo.guardadosSemLer, 0);
      expect(caixa.length, 2);
    });

    test('texto bruto que esta versão abre entra como item', () async {
      final arquivo = jsonEncode({
        'formato': SalvosService.formatoArquivo,
        'v': 1,
        'salvos': [],
        'brutos': [
          {'id': '1', 'texto': jsonEncode(_item().toJson())},
        ],
      });
      final r = await servico.importar(arquivo);
      expect(r.importados, 1);
      expect(servico.todos().single.titulo, 'Cripta');
    });

    test('item de seção desconhecida ou de versão nova não vira outro', () {
      final secaoNova = {..._item().toJson(), 'secao': 'tavernas'};
      final versaoNova = {
        ..._item().toJson(),
        'v': ItemSalvo.versaoFormato + 1,
      };
      expect(() => ItemSalvo.fromJson(secaoNova), throwsFormatException);
      expect(() => ItemSalvo.fromJson(versaoNova), throwsFormatException);
    });

    test('dois salvos no mesmo instante não se sobrescrevem', () async {
      // No navegador o relógio só anda de milissegundo em milissegundo.
      final instante = DateTime(2026, 12, 21, 10);
      servico.relogio = () => instante;
      addTearDown(() => servico.relogio = DateTime.now);
      final a = await servico.salvar(Secao.masmorras, _item().documento);
      final b = await servico.salvar(Secao.masmorras, _item().documento);
      final c = await servico.salvar(Secao.masmorras, _item().documento);
      expect({a.id, b.id, c.id}, hasLength(3));
      expect(servico.todos(), hasLength(3));
    });

    test('arquivo de outro app ou de versão mais nova é recusado', () {
      expect(servico.importar('não é json'), throwsFormatException);
      expect(servico.importar('{"salvos": []}'), throwsFormatException);
      expect(
        servico.importar(
          jsonEncode({'formato': SalvosService.formatoArquivo, 'v': 99}),
        ),
        throwsFormatException,
      );
    });
  });

  testWidgets('erro ao salvar ou baixar vira aviso na tela', (tester) async {
    // O erro esperado iria para o console; aqui só interessa o aviso.
    final antes = debugPrint;
    debugPrint = (String? mensagem, {int? wrapWidth}) {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => comAviso(
                context,
                () => throw StateError('sem espaço'),
                'Não deu para salvar neste navegador.',
              ),
              child: const Text('Salvar'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Salvar'));
    await tester.pump();
    debugPrint = antes;
    expect(find.text('Não deu para salvar neste navegador.'), findsOneWidget);
  });

  testWidgets('um AvisoAoUsuario aparece no lugar do aviso genérico', (
    tester,
  ) async {
    final antes = debugPrint;
    debugPrint = (String? mensagem, {int? wrapWidth}) {};
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => comAviso(
                context,
                () => throw const AvisoAoUsuario('Recarregue a página.'),
                'Não deu para abrir a impressão.',
              ),
              child: const Text('Imprimir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Imprimir'));
    await tester.pump();
    debugPrint = antes;
    expect(find.text('Recarregue a página.'), findsOneWidget);
    expect(find.text('Não deu para abrir a impressão.'), findsNothing);
  });
}
