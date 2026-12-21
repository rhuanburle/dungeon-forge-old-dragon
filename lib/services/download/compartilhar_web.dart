import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'baixar.dart';
import 'compartilhar_comum.dart';

/// No celular, entrega pela folha de compartilhar do sistema: no Safari do
/// iPhone e no app instalado, o download de um blob não chega ao jogador.
/// No computador (ou sem `navigator.share` para arquivos), baixa.
///
/// [depoisDoToque] marca a segunda tentativa, feita no toque do aviso: se
/// o navegador recusar de novo, o arquivo desce como download.
Future<Entrega> compartilharOuBaixar(
  String nome,
  Uint8List bytes,
  String tipo, {
  bool depoisDoToque = false,
}) async {
  final navegador = web.window.navigator;
  final toque = web.window.matchMedia('(pointer: coarse)').matches;
  if (toque &&
      (navegador as JSObject).has('share') &&
      (navegador as JSObject).has('canShare')) {
    final arquivo = web.File(
      [bytes.toJS].toJS,
      nome,
      web.FilePropertyBag(type: tipo),
    );
    final dados = web.ShareData(files: [arquivo].toJS, title: nome);
    if (navegador.canShare(dados)) {
      try {
        // Chamado antes de qualquer espera: o toque que pediu ainda vale.
        await navegador.share(dados).toDart;
        return Entrega.compartilhado;
      } catch (erro) {
        final entrega = entregaDoErro(erro, depoisDoToque: depoisDoToque);
        if (entrega != null) return entrega;
        debugPrint('Compartilhar falhou, vai como download: $erro');
      }
    }
  }
  baixarArquivo(nome, bytes, tipo);
  return Entrega.baixado;
}

/// O que fazer com a recusa de `navigator.share`, pelo `name` do
/// DOMException. Nulo: baixar o arquivo.
@visibleForTesting
Entrega? entregaDoErro(Object erro, {required bool depoisDoToque}) {
  return switch (_nomeDoErro(erro)) {
    'AbortError' => Entrega.cancelado,
    // Outra folha de compartilhar já está aberta: a primeira entrega.
    'InvalidStateError' => Entrega.cancelado,
    'NotAllowedError' when !depoisDoToque => Entrega.pedeOutroToque,
    _ => null,
  };
}

String? _nomeDoErro(Object erro) {
  try {
    final nome = (erro as JSObject)['name'];
    return nome.isA<JSString>() ? (nome as JSString).toDart : null;
  } catch (_) {
    // Não era um objeto do navegador (um erro do próprio Dart).
    return null;
  }
}
