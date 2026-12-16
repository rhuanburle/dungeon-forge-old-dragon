import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Baixa bytes como arquivo pelo navegador.
void baixarArquivo(String nome, List<int> bytes, String tipo) {
  final blob = web.Blob(
    [Uint8List.fromList(bytes).toJS].toJS,
    web.BlobPropertyBag(type: tipo),
  );
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = nome;
  web.document.body!.append(a);
  a.click();
  a.remove();
  // Safari às vezes cancela o download se a URL some na hora.
  Future.delayed(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
}
