import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/documento.dart';
import '../utils/aviso_ao_usuario.dart';
import '../presentation/shared/mapa/mapa_pintor.dart';
import 'mapa/mapa_masmorra.dart';
import 'download/baixar.dart';
// O PDF (pacotes pdf e printing) só desce na primeira impressão.
import 'exportacao_pdf.dart' deferred as pdf;

/// Exporta um [Documento] como Markdown ou como página impressa.
class Exportacao {
  Exportacao._();

  /// 40 pixels por quadrado bastam no papel; mapas grandes descem para
  /// a imagem não passar de 4096 pixels de lado (ver [pixelsPorQuadrado]).
  static int pixelsNoPdf(MapaMasmorra m) {
    final limite = pixelsPorQuadrado(m);
    return limite < 40 ? limite : 40;
  }

  static String nomeArquivo(String titulo, String extensao) {
    final base = titulo
        .toLowerCase()
        .replaceAll(RegExp(r'[áàâã]'), 'a')
        .replaceAll(RegExp(r'[éê]'), 'e')
        .replaceAll(RegExp(r'[í]'), 'i')
        .replaceAll(RegExp(r'[óôõ]'), 'o')
        .replaceAll(RegExp(r'[ú]'), 'u')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return '${base.isEmpty ? 'dungeon-forge' : base}.$extensao';
  }

  static void baixarMarkdown(Documento doc) => baixarArquivo(
    nomeArquivo(doc.titulo, 'md'),
    utf8.encode(doc.toMarkdown()),
    'text/markdown;charset=utf-8',
  );

  static Future<void> carregarPdfPadrao() => pdf.loadLibrary();

  /// Carrega a parte do PDF; trocável nos testes.
  @visibleForTesting
  static Future<void> Function() carregarPdf = carregarPdfPadrao;

  /// Pede a parte do PDF logo depois de o app abrir, para ela vir da mesma
  /// versão do resto: depois de um deploy, a do servidor já é outra. Sem
  /// rede e fora do cache, fica para a hora de imprimir.
  static Future<void> preparar() async {
    try {
      await carregarPdf();
    } catch (erro) {
      debugPrint('A impressão fica para depois: $erro');
    }
  }

  static Future<void> imprimir(Documento doc) async {
    try {
      await carregarPdf();
    } catch (erro) {
      debugPrint('A parte do PDF não carregou: $erro');
      throw const AvisoAoUsuario(
        'A impressão não carregou: talvez o site tenha mudado ou esteja sem '
        'internet. Salve o que quiser guardar, recarregue a página e tente '
        'de novo.',
      );
    }
    await pdf.ExportacaoPdf.imprimir(doc);
  }
}
