// Roda só no navegador: flutter test --platform chrome test/web
@TestOn('browser')
library;

import 'package:dungeon_forge/services/download/compartilhar_comum.dart';
import 'package:dungeon_forge/services/download/compartilhar_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

void main() {
  test('o erro do navegador é lido pelo nome, não pelo texto', () {
    expect(
      entregaDoErro(web.DOMException('', 'AbortError'), depoisDoToque: false),
      Entrega.cancelado,
    );
    expect(
      entregaDoErro(
        web.DOMException('', 'NotAllowedError'),
        depoisDoToque: false,
      ),
      Entrega.pedeOutroToque,
    );
    // Depois do toque, outra recusa não pede mais toque: vira download.
    expect(
      entregaDoErro(
        web.DOMException('', 'NotAllowedError'),
        depoisDoToque: true,
      ),
      isNull,
    );
    // Outra folha já aberta (toque duplo): não baixa por cima.
    expect(
      entregaDoErro(
        web.DOMException('', 'InvalidStateError'),
        depoisDoToque: false,
      ),
      Entrega.cancelado,
    );
    expect(
      entregaDoErro(web.DOMException('', 'DataError'), depoisDoToque: false),
      isNull,
    );
    expect(entregaDoErro(StateError('x'), depoisDoToque: false), isNull);
  });
}
