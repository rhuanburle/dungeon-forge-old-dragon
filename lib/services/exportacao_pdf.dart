import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/documento.dart';
import '../presentation/shared/mapa/mapa_pintor.dart';
import 'exportacao.dart';
import 'mapa/mapa_masmorra.dart';

/// A página impressa de um [Documento]. Fica numa biblioteca própria para
/// ser carregada só quando alguém imprime (ver [Exportacao.imprimir]).
class ExportacaoPdf {
  ExportacaoPdf._();

  static Future<void> imprimir(Documento doc) async {
    await Printing.layoutPdf(
      name: Exportacao.nomeArquivo(doc.titulo, 'pdf'),
      onLayout: (formato) => gerarPdf(doc, formato),
    );
  }

  /// O arquivo para baixar ou compartilhar, em A4.
  static Future<Uint8List> paraBaixar(Documento doc) =>
      gerarPdf(doc, PdfPageFormat.a4);

  static const _papel = PdfColor.fromInt(0xFFF7F1E6);
  static const _tinta = PdfColor.fromInt(0xFF2B2420);
  static const _tintaSuave = PdfColor.fromInt(0xFF5C5047);
  static const _rubrica = PdfColor.fromInt(0xFF9E1F1A);
  static const _filete = PdfColor.fromInt(0xFFCDBEA3);

  static Future<Uint8List> gerarPdf(
    Documento doc,
    PdfPageFormat formato,
  ) async {
    Future<pw.Font> fonte(String nome) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$nome.ttf'));

    final corpo = await fonte('Alegreya-Regular');
    final negrito = await fonte('Alegreya-Bold');
    final italico = await fonte('Alegreya-Italic');
    final titulo = await fonte('AlegreyaSC-Medium');

    final mapa = doc.mapa == null ? null : gerarMapaDe(doc.mapa!);
    final planta = mapa == null
        ? null
        : await mapaPng(mapa, pixels: Exportacao.pixelsNoPdf(mapa));

    final pdf = pw.Document(title: doc.titulo, creator: 'Dungeon Forge');
    final estilo = pw.TextStyle(font: corpo, fontSize: 10.5, color: _tinta);

    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: formato,
          margin: const pw.EdgeInsets.fromLTRB(48, 44, 48, 48),
          theme: pw.ThemeData.withFont(
            base: corpo,
            bold: negrito,
            italic: italico,
          ),
          buildBackground: (context) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Container(color: _papel),
          ),
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            '${context.pageNumber}',
            style: estilo.copyWith(fontSize: 8, color: _tintaSuave),
          ),
        ),
        build: (context) => [
          pw.Text(
            doc.titulo,
            style: pw.TextStyle(font: titulo, fontSize: 24, color: _tinta),
          ),
          pw.Container(
            margin: const pw.EdgeInsets.only(top: 4, bottom: 8),
            width: 60,
            height: 1.2,
            color: _rubrica,
          ),
          if (doc.subtitulo != null && doc.subtitulo!.isNotEmpty)
            pw.Text(
              doc.subtitulo!,
              style: estilo.copyWith(font: italico, color: _tintaSuave),
            ),
          pw.SizedBox(height: 10),
          if (planta != null)
            pw.Container(
              constraints: const pw.BoxConstraints(maxHeight: 560),
              alignment: pw.Alignment.center,
              child: pw.Image(pw.MemoryImage(planta), fit: pw.BoxFit.contain),
            ),
          for (final b in doc.blocos) ...[
            pw.Container(
              margin: const pw.EdgeInsets.only(top: 12, bottom: 6),
              padding: const pw.EdgeInsets.only(bottom: 3),
              decoration: const pw.BoxDecoration(
                border: pw.Border(bottom: pw.BorderSide(color: _filete)),
              ),
              child: pw.Text(
                b.titulo,
                style: pw.TextStyle(
                  font: titulo,
                  fontSize: 14,
                  color: _rubrica,
                ),
              ),
            ),
            for (final c in b.campos)
              if (c.valor.trim().isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.RichText(
                    text: pw.TextSpan(
                      style: estilo,
                      children: [
                        pw.TextSpan(
                          text: '${c.rotulo}: ',
                          style: estilo.copyWith(font: negrito),
                        ),
                        pw.TextSpan(text: c.valor),
                      ],
                    ),
                  ),
                ),
            for (final p in b.paragrafos)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Text(p, style: estilo),
              ),
          ],
        ],
      ),
    );
    return pdf.save();
  }
}
