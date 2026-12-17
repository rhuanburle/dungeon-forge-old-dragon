import 'package:dungeon_forge/presentation/shared/mapa/mapa_pintor.dart';
import 'package:dungeon_forge/services/exportacao.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('o PDF não passa de 4096 pixels de lado, nem em 100 salas', () {
    for (final porte in ['Pequena', 'Média', 'Grande']) {
      for (final salas in [5, 24, 50, 100]) {
        final m = gerarMapa(salas: salas, porte: porte, semente: salas * 31);
        final ppq = Exportacao.pixelsNoPdf(m);
        expect(ppq, lessThanOrEqualTo(40));
        expect(m.largura * ppq, lessThanOrEqualTo(4096), reason: '$porte $salas');
        expect(m.altura * ppq, lessThanOrEqualTo(4096), reason: '$porte $salas');
      }
    }
    // Masmorra pequena continua com 40 pixels por quadrado.
    expect(Exportacao.pixelsNoPdf(gerarMapa(salas: 5, semente: 1)), 40);
  });

  testWidgets('a imagem da mesa virtual não marca a porta secreta (LB1 p. 148)',
      (tester) async {
    final comSecreta = gerarMapa(salas: 8, salasComPortaSecreta: {3}, semente: 5);
    final semSecreta = gerarMapa(salas: 8, semente: 5);
    expect(semSecreta.portas.any((p) => p.tipo == TipoPorta.secreta), isFalse);

    await tester.runAsync(() async {
      final mestre = await mapaPng(comSecreta, pixels: 20);
      final jogadores = await mapaPng(comSecreta, pixels: 20, paraJogadores: true);
      // O "S" só aparece na imagem do Mestre.
      expect(jogadores, isNot(equals(mestre)));
      // Sem porta secreta, a dos jogadores só perde a grade pontilhada,
      // que a mesa virtual já desenha.
      final semGrade = await mapaPng(semSecreta, pixels: 20, grade: false);
      expect(
        await mapaPng(semSecreta, pixels: 20, paraJogadores: true),
        equals(semGrade),
      );
      expect(await mapaPng(semSecreta, pixels: 20), isNot(equals(semGrade)));
    });
  });
}
