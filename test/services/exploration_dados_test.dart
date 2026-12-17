import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Um achado de cada tipo das tabelas dos Ermos, em JSON, para comparar.
String _rodada(int semente) {
  final g = GeradorDeAchados(
    ExplorationService(dados: DiceRoller.withSeed(semente)),
  );
  return [
    for (final tipo in DiscoveryType.values)
      g.gerar(tipo, HexTerrain.forest).toJson(),
  ].join('\n');
}

void main() {
  test('a mesma semente repete os Ermos inteiros', () {
    final a = _rodada(7);
    final b = _rodada(7);
    final c = _rodada(8);
    expect(a, b);
    expect(a == c, isFalse);
  });

  test('o Teste de Explorar usa os dados do serviço', () {
    HexExplorado explorar(int semente) =>
        GeradorDeAchados(
          ExplorationService(dados: DiceRoller.withSeed(semente)),
        ).explorar(
          numero: 1,
          terreno: HexTerrain.forest,
          selvagem: true,
          comRio: false,
        );
    for (var semente = 0; semente < 20; semente++) {
      expect(
        explorar(semente).toJson(),
        explorar(semente).toJson(),
        reason: 'semente $semente',
      );
    }
  });
}
