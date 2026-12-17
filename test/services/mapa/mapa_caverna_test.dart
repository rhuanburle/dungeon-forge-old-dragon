import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool conectado(MapaMasmorra m) {
    final inicio = m.piso.first;
    final visto = {inicio};
    final fila = [inicio];
    while (fila.isNotEmpty) {
      final c = fila.removeLast();
      final x = c % m.largura, y = c ~/ m.largura;
      for (final (vx, vy) in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]) {
        if (m.temPiso(vx, vy) && visto.add(vy * m.largura + vx)) {
          fila.add(vy * m.largura + vx);
        }
      }
    }
    return visto.length == m.piso.length;
  }

  group('Caverna (Guia Ermos p. 57-58)', () {
    test('metros viram quadrados de 1,5 m', () {
      expect(quadradosDe(1), 1);
      expect(quadradosDe(3), 2);
      expect(quadradosDe(12), 8);
      expect(quadradosDe(20), 13);
    });

    test('toda câmara sorteada entra na planta, ligada às outras', () {
      for (var semente = 1; semente <= 60; semente++) {
        final servico = ExplorationService(dados: DiceRoller.withSeed(semente));
        final c = servico.generateCave();
        expect(c.planta, isNotEmpty);
        expect(c.planta.first.pai, isNull);
        for (var i = 1; i < c.planta.length; i++) {
          expect(
            c.planta[i].pai,
            lessThan(i),
            reason: 'a câmara sai de uma já aberta',
          );
        }
        final m = gerarCaverna(c.planta, semente: semente);
        expect(m.salas, hasLength(c.planta.length));
        expect(m.portas, isEmpty);
        expect(m.escada, isNotNull);
        expect(conectado(m), isTrue, reason: 'semente $semente');
      }
    });

    test('o número de cada câmara fica no chão, não na rocha', () {
      for (var semente = 1; semente <= 40; semente++) {
        final c = ExplorationService(
          dados: DiceRoller.withSeed(semente),
        ).generateCave();
        final m = gerarCaverna(c.planta, semente: semente);
        for (final s in m.salas) {
          expect(
            m.temPiso(s.centroX.floor(), s.centroY.floor()),
            isTrue,
            reason: 'semente $semente, câmara ${s.numero}',
          );
        }
      }
    });

    test('câmara larga tem o tamanho sorteado em metros (Tabela 4.17)', () {
      const camaras = [
        CamaraPlanta(
          pai: null,
          forma: FormaCamara.larga,
          largura: 15,
          comprimento: 18,
        ),
        CamaraPlanta(pai: 0, forma: FormaCamara.curvaEsquerda),
        CamaraPlanta(
          pai: 1,
          forma: FormaCamara.pequena,
          largura: 3,
          comprimento: 6,
        ),
      ];
      final m = gerarCaverna(camaras, semente: 9);
      expect(m.salas[0].largura, 10);
      expect(m.salas[0].altura, 12);
      // A curva é uma passagem de 1 quadrado que dobra: ocupa duas linhas e duas colunas.
      expect(m.salas[1].largura, greaterThan(1));
      expect(m.salas[1].altura, greaterThan(1));
      expect(m.salas[2].largura, 2);
      expect(m.salas[2].altura, 4);
    });

    test('a receita refaz a mesma caverna', () {
      final c = ExplorationService(
        dados: DiceRoller.withSeed(4),
      ).generateCave();
      final r = ReceitaMapa(
        salas: c.planta.length,
        porte: 'Média',
        secretas: const [],
        semente: 77,
        camaras: c.planta,
      );
      final volta = ReceitaMapa.fromJson(r.toJson());
      expect(volta.caverna, isTrue);
      expect(gerarMapaDe(volta).piso, gerarMapaDe(r).piso);
    });
  });

  group('Masmorra dos Ermos (Tabela 4.15, Guia Ermos p. 57)', () {
    test('uma planta por nível, com a porta secreta na sala certa', () {
      final plantas = plantasDaMasmorra(
        'Nível 1, Sala 1: Grande salão; conteúdo: Vazio; ocorrência: Fonte de água\n'
        'Nível 1, Sala 2: Corredor reto; conteúdo: Vazio; ocorrência: Porta secreta\n'
        'Nível 2, Sala 1: Sala quadrada normal; conteúdo: Armadilha; ocorrência: Alarme dispara',
        () => 5,
      );
      expect(plantas, hasLength(2));
      expect(plantas[0].salas, 2);
      expect(plantas[0].secretas, [2]);
      expect(plantas[0].tamanhos, [(7, 9), (1, 6)]);
      expect(plantas[1].salas, 1);
      final m = gerarMapaDe(plantas[0]);
      expect(m.salas, hasLength(2));
      final salao = m.salas.first;
      expect({salao.largura, salao.altura}, {7, 9});
    });

    test('salas de tamanho fixo continuam ligadas', () {
      for (var semente = 1; semente <= 40; semente++) {
        final tamanhos = [
          for (var i = 0; i < 12; i++)
            tamanhosDaTabela415.values.elementAt((i + semente) % 6),
        ];
        final m = gerarMapa(salas: 12, semente: semente, tamanhos: tamanhos);
        expect(m.salas, hasLength(12));
        expect(conectado(m), isTrue, reason: 'semente $semente');
      }
    });
  });
}
