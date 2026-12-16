import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/services/exportacao.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const doc = Documento(
    titulo: 'Cripta do Rei Ávido',
    subtitulo: 'Recuperar um artefato',
    blocos: [
      Bloco('A masmorra', campos: [Campo('Salas', '7'), Campo('Vazio', ' ')]),
      Bloco('Sala 1', paragrafos: ['Cheiro de mofo.']),
    ],
  );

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
    expect(Exportacao.nomeArquivo('Cripta do Rei Ávido', 'md'),
        'cripta-do-rei-avido.md');
  });

  test('PDF é gerado com as fontes do app', () async {
    final bytes = await Exportacao.gerarPdf(doc, PdfPageFormat.a4);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
