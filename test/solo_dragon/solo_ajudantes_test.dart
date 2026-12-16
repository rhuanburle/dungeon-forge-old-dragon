import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/presentation/features/solo_dragon/solo_sessao.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

void main() {
  test('ajudante novo não repete o nome de quem ficou', () {
    final s = SessaoSolo(SoloDragonService.withSeed(7));
    s.ajudantes.clear();
    s.novoAjudante();
    s.novoAjudante();
    s.novoAjudante();
    s.dispensar(0);
    s.novoAjudante();
    final nomes = s.ajudantes.map((a) => a.name).toList();
    expect(nomes.toSet().length, nomes.length, reason: '$nomes');
    expect(nomes, contains('Ajudante 1'));
  });

  test('nova masmorra conta uma aventura a mais', () {
    final s = SessaoSolo(SoloDragonService.withSeed(7));
    final antes = s.aventura;
    s.novaAventura();
    expect(s.aventura, antes + 1);
  });
}
