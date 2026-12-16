import 'package:dungeon_forge/models/documento.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o ajuste de plural roda uma vez só, e não de novo ao reabrir', () {
    final c = Campo('Duração', '1 meses');
    expect(c.valor, '1 mes');
    final reaberto = Campo.fromJson(c.toJson());
    expect(reaberto.valor, '1 mes');
    expect(Campo.fromJson(reaberto.toJson()).valor, '1 mes');
  });
}
