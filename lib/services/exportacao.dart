import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/documento.dart';
import '../utils/aviso_ao_usuario.dart';
import '../presentation/shared/mapa/mapa_pintor.dart';
import 'mapa/mapa_masmorra.dart';
import 'download/baixar.dart';
import 'download/compartilhar.dart';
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

  /// Carrega a parte do PDF; se não vier, avisa com [oQue] no começo.
  static Future<void> _carregar(String oQue) async {
    try {
      await carregarPdf();
    } catch (erro) {
      debugPrint('A parte do PDF não carregou: $erro');
      throw AvisoAoUsuario(
        '$oQue não carregou: talvez o site tenha mudado ou esteja sem '
        'internet. Salve o que quiser guardar, recarregue a página e tente '
        'de novo.',
      );
    }
  }

  static Future<void> imprimir(Documento doc) async {
    await _carregar('A impressão');
    await pdf.ExportacaoPdf.imprimir(doc);
  }

  /// Entrega o arquivo ao jogador; trocável nos testes.
  @visibleForTesting
  static Future<Entrega> Function(
    String nome,
    Uint8List bytes,
    String tipo, {
    bool depoisDoToque,
  })
  entregarPdf = compartilharOuBaixar;

  /// Gera o PDF e o entrega: no celular pela folha de compartilhar, no
  /// computador como download. Devolve nulo quando acabou; se o navegador
  /// pedir outro toque, devolve a função que tenta de novo com o mesmo
  /// arquivo, para chamar direto do toque seguinte; se o navegador recusar
  /// outra vez, o arquivo desce como download.
  static Future<Future<void> Function()?> baixarPdf(Documento doc) async {
    await _carregar('O PDF');
    final nome = nomeArquivo(doc.titulo, 'pdf');
    final bytes = await pdf.ExportacaoPdf.paraBaixar(doc);
    const tipo = 'application/pdf';
    final entrega = await entregarPdf(nome, bytes, tipo);
    if (entrega != Entrega.pedeOutroToque) return null;
    return () => entregarPdf(nome, bytes, tipo, depoisDoToque: true);
  }
}
