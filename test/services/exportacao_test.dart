import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/services/download/compartilhar.dart';
import 'package:dungeon_forge/services/exportacao.dart';
import 'package:dungeon_forge/services/exportacao_pdf.dart';
import 'package:dungeon_forge/utils/aviso_ao_usuario.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final doc = Documento(
    titulo: 'Cripta do Rei Ávido',
    subtitulo: 'Recuperar um artefato',
    blocos: [
      Bloco('A masmorra', campos: [Campo('Salas', '7'), Campo('Vazio', ' ')]),
      Bloco('Sala 1', paragrafos: ['Cheiro de mofo.']),
    ],
  );

  group('impressão carregada à parte', () {
    tearDown(() => Exportacao.carregarPdf = Exportacao.carregarPdfPadrao);

    test('se a parte do PDF não carrega, o aviso pede para recarregar', () {
      Exportacao.carregarPdf = () => Future.error(Exception('hash diferente'));
      expect(
        Exportacao.imprimir(doc),
        throwsA(
          isA<AvisoAoUsuario>().having(
            (a) => a.mensagem,
            'mensagem',
            allOf(contains('recarregue a página'), contains('Salve')),
          ),
        ),
      );
    });

    test('preparar carrega cedo e engole a falha', () async {
      var chamadas = 0;
      Exportacao.carregarPdf = () async {
        chamadas++;
        throw Exception('sem rede');
      };
      await Exportacao.preparar();
      expect(chamadas, 1);
    });
  });

  group('baixar o PDF', () {
    late List<(String, Uint8List, String, bool)> entregues;
    late List<Entrega> respostas;

    setUp(() {
      entregues = [];
      respostas = [];
      Exportacao.entregarPdf =
          (nome, bytes, tipo, {depoisDoToque = false}) async {
            entregues.add((nome, bytes, tipo, depoisDoToque));
            return respostas.isEmpty ? Entrega.baixado : respostas.removeAt(0);
          };
    });
    tearDown(() {
      Exportacao.entregarPdf = compartilharOuBaixar;
      Exportacao.carregarPdf = Exportacao.carregarPdfPadrao;
    });

    test('entrega um PDF com o nome do documento', () async {
      final repetir = await Exportacao.baixarPdf(doc);
      expect(repetir, isNull);
      final (nome, bytes, tipo, depoisDoToque) = entregues.single;
      expect(depoisDoToque, isFalse);
      expect(nome, 'cripta-do-rei-avido.pdf');
      expect(tipo, 'application/pdf');
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test(
      'se o navegador pede outro toque, repete com o mesmo arquivo',
      () async {
        respostas = [Entrega.pedeOutroToque, Entrega.compartilhado];
        final repetir = await Exportacao.baixarPdf(doc);
        expect(repetir, isNotNull);
        await repetir!();
        expect(entregues, hasLength(2));
        expect(identical(entregues[0].$2, entregues[1].$2), isTrue);
        // Na segunda vez, se o navegador recusar de novo, vira download.
        expect(entregues[1].$4, isTrue);
      },
    );

    test('cancelar a folha de compartilhar não pede nada', () async {
      respostas = [Entrega.cancelado];
      expect(await Exportacao.baixarPdf(doc), isNull);
    });

    test('se a parte do PDF não carrega, o aviso pede para recarregar', () {
      Exportacao.carregarPdf = () => Future.error(Exception('hash diferente'));
      expect(
        Exportacao.baixarPdf(doc),
        throwsA(
          isA<AvisoAoUsuario>().having(
            (a) => a.mensagem,
            'mensagem',
            allOf(contains('O PDF não carregou'), contains('recarregue')),
          ),
        ),
      );
    });
  });

  test('Markdown traz título, campos preenchidos e parágrafos', () {
    final md = doc.toMarkdown();
    expect(md, startsWith('# Cripta do Rei Ávido'));
    expect(md, contains('- **Salas:** 7'));
    expect(md, isNot(contains('Vazio')));
    expect(md, contains('Cheiro de mofo.'));
  });

  test('Documento sobrevive a ida e volta em JSON', () {
    final volta = Documento.fromJson(doc.toJson());
    expect(volta.toMarkdown(), doc.toMarkdown());
  });

  test('Nome de arquivo sem acentos nem espaços', () {
    expect(
      Exportacao.nomeArquivo('Cripta do Rei Ávido', 'md'),
      'cripta-do-rei-avido.md',
    );
  });

  test('PDF é gerado com as fontes do app', () async {
    final bytes = await ExportacaoPdf.gerarPdf(doc, PdfPageFormat.a4);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  testWidgets('PDF com a planta da masmorra', (t) async {
    await t.runAsync(() async {
      final comMapa = Documento(
        titulo: doc.titulo,
        blocos: doc.blocos,
        mapa: const ReceitaMapa(
          salas: 10,
          porte: 'Média',
          secretas: [3],
          semente: 7,
        ),
      );
      final sem = await ExportacaoPdf.gerarPdf(doc, PdfPageFormat.a4);
      final com = await ExportacaoPdf.gerarPdf(comMapa, PdfPageFormat.a4);
      expect(String.fromCharCodes(com.take(5)), '%PDF-');
      expect(com.length, greaterThan(sem.length + 10000));
    });
  });
}
