import 'package:dungeon_forge/app/secoes.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/presentation/shared/widgets/acoes_documento.dart';
import 'package:dungeon_forge/services/salvos_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

  testWidgets('erro ao salvar ou baixar vira aviso na tela', (tester) async {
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
    expect(find.text('Não deu para salvar neste navegador.'), findsOneWidget);
  });
}
