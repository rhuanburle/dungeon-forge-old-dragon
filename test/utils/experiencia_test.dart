// test/utils/experiencia_test.dart
//
// Tabela 9.4 – Experiência por Dado de Vida (LB1 p. 150) e os exemplos
// da mesma página.

import 'package:test/test.dart';
import 'package:dungeon_forge/utils/experiencia.dart';

void main() {
  group('xpDoMonstro', () {
    test('linhas da tabela, de menos de 1 DV a 10 DV', () {
      const base = [5, 15, 35, 75, 125, 175, 270, 420, 650, 925, 1250];
      for (var dv = 0; dv <= 10; dv++) {
        expect(xpDoMonstro(dv), base[dv], reason: '$dv DV');
      }
    });

    test('cada habilidade especial soma o bônus da linha', () {
      const bonus = [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 75];
      for (var dv = 0; dv <= 10; dv++) {
        expect(
          xpDoMonstro(dv, habilidades: 1) - xpDoMonstro(dv),
          bonus[dv],
          reason: '$dv DV',
        );
      }
    });

    test('exemplo: 2 DV e 2 habilidades especiais dão 65 XP', () {
      expect(xpDoMonstro(2, habilidades: 2), 65);
    });

    test('acima de 10 DV: 350 por DV a mais, bônus de 75', () {
      expect(xpDoMonstro(12), 1950);
      expect(xpDoMonstro(12, habilidades: 3), 2175);
    });

    test('DV negativo ou habilidades negativas são erro', () {
      expect(() => xpDoMonstro(-1), throwsArgumentError);
      expect(() => xpDoMonstro(1, habilidades: -1), throwsArgumentError);
    });
  });

  group('xpDoPersonagem', () {
    test('nível conta como DV; magia conta como habilidade', () {
      expect(xpDoPersonagem(5, conjuraMagias: true), 205);
      expect(xpDoPersonagem(5), 175);
    });

    test('nível 0 é erro', () {
      expect(() => xpDoPersonagem(0), throwsArgumentError);
    });
  });
}
