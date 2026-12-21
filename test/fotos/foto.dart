import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Testes de "foto": a saída de um gerador com sementes fixas fica guardada
/// em `test/fotos/<nome>.txt`, e o teste falha se ela mudar.
///
/// Servem para refatorar sem mudar o resultado. Quando a mudança é de
/// propósito (uma regra corrigida, um traçado novo), grave as fotos de novo:
///
/// ```bash
/// ATUALIZAR_FOTOS=1 flutter test test/fotos
/// ```
///
/// e confira o diff dos `.txt` antes do commit.
void conferirFoto(String nome, String texto) {
  final arquivo = File('test/fotos/$nome.txt');
  if (Platform.environment['ATUALIZAR_FOTOS'] == '1') {
    arquivo.writeAsStringSync(texto);
    return;
  }
  expect(
    arquivo.existsSync(),
    isTrue,
    reason: 'Falta a foto ${arquivo.path}. Grave com ATUALIZAR_FOTOS=1.',
  );
  final guardado = arquivo.readAsStringSync().split('\n');
  final agora = texto.split('\n');
  // Aponta a primeira linha diferente em vez de despejar os dois textos.
  for (var i = 0; i < guardado.length && i < agora.length; i++) {
    if (guardado[i] != agora[i]) {
      fail(
        'A foto $nome mudou na linha ${i + 1}.\n'
        'Antes: ${guardado[i]}\n'
        'Agora: ${agora[i]}\n'
        'Se a mudança é de propósito, grave de novo com ATUALIZAR_FOTOS=1.',
      );
    }
  }
  expect(
    agora.length,
    guardado.length,
    reason: 'A foto $nome mudou de tamanho.',
  );
}

/// Resumo curto (FNV-1a de 32 bits) de um texto longo, para a foto não
/// guardar milhares de células.
String resumo(Iterable<Object?> partes) {
  var h = 0x811c9dc5;
  for (final p in partes) {
    for (final c in '$p;'.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
  }
  return h.toRadixString(16).padLeft(8, '0');
}
