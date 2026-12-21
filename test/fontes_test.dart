// As fontes Alegreya vão reduzidas ao alfabeto latino
// (tool/reduzir_fontes.sh). Este teste avisa quando o app passa a escrever
// um caractere que elas não têm: sem rede, ele sairia em branco.

import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:test/test.dart';

void main() {
  final fontes = Directory(
    'assets/fonts',
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.ttf')).toList();

  final usados = <int>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is File && f.path.endsWith('.dart')) {
      usados.addAll(f.readAsStringSync().runes.where((r) => r > 126));
    }
  }

  test('as sete fontes estão lá', () {
    expect(fontes, hasLength(7));
  });

  for (final fonte in fontes) {
    test('${fonte.uri.pathSegments.last} tem todo caractere do app', () {
      final ttf = TtfParser(ByteData.sublistView(fonte.readAsBytesSync()));
      final faltam = usados
          .where((r) => !ttf.charToGlyphIndexMap.containsKey(r))
          .map(
            (r) =>
                'U+${r.toRadixString(16).toUpperCase()} '
                '${String.fromCharCode(r)}',
          )
          .toList();
      expect(faltam, isEmpty, reason: 'inclua em tool/reduzir_fontes.sh');
      // Acentos de nomes que o usuário digita, além dos do app.
      for (final r in 'ÀÁÂÃÄÇÈÉÊÍÓÔÕÚÜàáâãäçèéêíóôõúüñÑœŒ'.runes) {
        expect(ttf.charToGlyphIndexMap, contains(r));
      }
      // Acentos que vêm separados da letra (o macOS às vezes digita assim):
      // grave, agudo, circunflexo, til, trema e cedilha.
      for (final r in const [0x300, 0x301, 0x302, 0x303, 0x308, 0x327]) {
        expect(
          ttf.charToGlyphIndexMap,
          contains(r),
          reason: 'U+${r.toRadixString(16)}',
        );
      }
    });
  }
}
