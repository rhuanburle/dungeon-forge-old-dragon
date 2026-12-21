import '../../../models/documento.dart';
import '../../../services/exploration/achados.dart';

/// Linha do diário de um Hex, por exemplo
/// "Hex 3, Floresta: Teste de Explorar 1d6: 1, Tabela 4.3 1d6: 2, Covis: Tocas".
String linhaDoDiario(HexExplorado h) {
  final rolagens = [
    '${h.teste.tabela} ${h.teste.texto}',
    if (h.tipo != null) '${h.tipo!.tabela} ${h.tipo!.texto}',
  ].join(', ');
  final viagem = [?h.paisagem, ...h.jornada].map((t) => ' $t').join();
  return 'Hex ${h.numero}, ${h.terreno.description}: $rolagens. '
      '${h.resumo}.$viagem';
}

/// Achado atual e o diário da sessão em forma de documento. [explorados] é
/// quantos Hex a sessão explorou; o diário guarda só os últimos. [hoje] é o
/// registro do dia: a noite, o tempo e as provisões.
Documento ermosParaDocumento(
  Achado? atual,
  List<HexExplorado> diario, {
  int? explorados,
  List<String> hoje = const [],
}) {
  final total = explorados ?? diario.length;
  final blocoHoje = Bloco('Hoje nos ermos', paragrafos: hoje);
  final blocoDiario = Bloco(
    'Diário',
    paragrafos: [
      for (final h in diario) linhaDoDiario(h),
      if (total > diario.length)
        total - diario.length == 1
            ? 'O primeiro Hex da sessão ficou fora do diário, que guarda '
                  'os últimos ${diario.length}.'
            : 'Os ${total - diario.length} primeiros Hex da sessão ficaram '
                  'fora do diário, que guarda os últimos ${diario.length}.',
    ],
  );
  if (atual == null) {
    return Documento(
      titulo: 'Diário dos ermos',
      subtitulo: total == 1
          ? '1 Hex explorado nesta sessão'
          : '$total Hex explorados nesta sessão',
      blocos: [if (hoje.isNotEmpty) blocoHoje, blocoDiario],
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
      if (hoje.isNotEmpty) blocoHoje,
      if (diario.isNotEmpty) blocoDiario,
    ],
  );
}

String _maiuscula(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

String _comPonto(String t) {
  final s = t.trimRight();
  return s.endsWith('.') || s.endsWith('!') || s.endsWith('?') ? s : '$s.';
}
