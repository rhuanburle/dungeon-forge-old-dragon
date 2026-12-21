import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/services/exportacao.dart';
import 'package:dungeon_forge/services/exportacao_pdf.dart';
import 'package:dungeon_forge/utils/aviso_ao_usuario.dart';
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
