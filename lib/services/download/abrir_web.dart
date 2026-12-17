import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Pede um arquivo ao navegador e devolve o texto dele, ou nulo se o
/// jogador desistir. [tipos] vai no accept do seletor (ex.: '.json').
Future<String?> abrirArquivoTexto(String tipos) {
  final pronto = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = tipos;
  input.onchange = (web.Event _) {
    final arquivo = input.files?.item(0);
    if (arquivo == null) {
      pronto.complete(null);
      return;
    }
    arquivo.text().toDart.then(
      (t) => pronto.complete(t.toDart),
      onError: pronto.completeError,
    );
  }.toJS;
  input.oncancel = (web.Event _) {
    if (!pronto.isCompleted) pronto.complete(null);
  }.toJS;
  input.click();
  return pronto.future;
}
