import 'dart:typed_data';

import 'baixar.dart';
import 'compartilhar_comum.dart';

/// Fora do navegador não há folha de compartilhar; usado nos testes.
Future<Entrega> compartilharOuBaixar(
  String nome,
  Uint8List bytes,
  String tipo, {
  bool depoisDoToque = false,
}) async {
  baixarArquivo(nome, bytes, tipo);
  return Entrega.baixado;
}
