import '../../../models/documento.dart';
import 'ermos_achados.dart';

/// Linha do diário de um Hex, por exemplo
/// "Hex 3, Floresta: Teste de Explorar 1d6: 1, Tabela 4.3 1d6: 2, Covis: Tocas".
String linhaDoDiario(HexExplorado h) {
  final rolagens = [
    '${h.teste.tabela} ${h.teste.texto}',
    if (h.tipo != null) '${h.tipo!.tabela} ${h.tipo!.texto}',
  ].join(', ');
  return 'Hex ${h.numero}, ${h.terreno.description}: $rolagens. ${h.resumo}.';
}

/// Achado atual e o diário da sessão em forma de documento.
Documento ermosParaDocumento(Achado? atual, List<HexExplorado> diario) {
  if (atual == null) {
    return Documento(
      titulo: 'Diário dos ermos',
      subtitulo: diario.length == 1
          ? '1 Hex explorado nesta sessão'
          : '${diario.length} Hex explorados nesta sessão',
      blocos: [
        Bloco('Diário', paragrafos: [for (final h in diario) linhaDoDiario(h)]),
      ],
    );
  }
  return Documento(
    titulo: atual.titulo,
    subtitulo: '${atual.tipo.description} ${noTerreno(atual.terreno)}',
    blocos: [
      Bloco(
        'Resumo',
        campos: [
          for (final (valor, legenda) in atual.marcadores)
            Campo(_maiuscula(legenda), valor),
        ],
        paragrafos: [atual.resumo],
      ),
      ...atual.blocos,
      if (atual.trechos.isNotEmpty)
        Bloco(
          atual.curso == null
              ? 'Trechos seguidos'
              : 'Seguindo ${artigoDoCurso(atual)}',
          paragrafos: [
            for (var i = 0; i < atual.trechos.length; i++)
              'Hex ${i + 2}: ${_comPonto(atual.trechos[i])}',
          ],
        ),
      if (diario.isNotEmpty)
        Bloco('Diário', paragrafos: [for (final h in diario) linhaDoDiario(h)]),
    ],
  );
}

String _maiuscula(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

String _comPonto(String t) {
  final s = t.trimRight();
  return s.endsWith('.') || s.endsWith('!') || s.endsWith('?') ? s : '$s.';
}
