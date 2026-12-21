import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Volta uma entrada no histórico do navegador, como o botão voltar.
bool voltarNoHistorico() {
  web.window.history.back();
  return true;
}

/// Número que o Flutter grava em cada entrada do histórico que ele empilha
/// (`serialCount`). Um link aberto agora ainda não tem número (ou tem 0);
/// a página recarregada guarda o número da entrada.
int? numeroDaEntrada() {
  final estado = web.window.history.state?.dartify();
  if (estado is Map && estado['serialCount'] is num) {
    return (estado['serialCount'] as num).toInt();
  }
  return null;
}
