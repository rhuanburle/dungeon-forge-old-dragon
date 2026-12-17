import 'package:flutter_test/flutter_test.dart';

import 'package:dungeon_forge/presentation/features/solo_dragon/solo_documento.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_sessao.dart';
import 'package:dungeon_forge/services/relogio_turnos.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';

/// Joga até desvendar o mistério (LB2 p.167).
SessaoSolo _ateOMisterio(int seed) {
  final s = SessaoSolo(SoloDragonService.withSeed(seed));
  for (int i = 0; i < 2000 && !s.misterioDesvendado; i++) {
    s.avancar();
  }
  return s;
}

void main() {
  group('@test solo dragon session flow', () {
    test('every chamber is investigated on entry (LB2 p.166)', () {
      final s = SessaoSolo(SoloDragonService.withSeed(5));
      for (int i = 0; i < 40 && s.podeSeguir; i++) {
        final sala = s.avancar()!;
        if (sala.isChamber && !s.misterioDesvendado) {
          expect(sala.investigation, isNotNull, reason: 'sala ${i + 1}');
        }
        if (!sala.isChamber) expect(sala.investigation, isNull);
      }
    });

    test('100 sessions reach the final chamber and end', () {
      for (int seed = 0; seed < 100; seed++) {
        final s = _ateOMisterio(seed);
        expect(s.misterioDesvendado, isTrue, reason: 'seed $seed');
        expect(s.podeSeguir, isFalse);
        expect(s.avancar(), isNull);
        expect(s.investigar(), isNull);

        final fim = s.abrirCamaraFinal()!;
        expect(fim.subText, isNotEmpty);
        expect(s.terminada, isTrue);
        expect(s.avancar(), isNull);
        expect(s.passarTurno(), isNull);
        expect(s.abrirCamaraFinal(), same(fim));

        final textos = [
          for (final e in s.diario) e.texto,
          sessaoParaDocumento(s).toMarkdown(),
        ];
        for (final t in textos) {
          expect(t, isNot(contains('null')), reason: 'seed $seed');
          expect(
            t.replaceAll('...', ''),
            isNot(contains('..')),
            reason: 'seed $seed: $t',
          );
          expect(t, isNot(contains('Jogue na coluna ao lado')));
          expect(t, isNot(contains('1d3 caixões')));
          expect(t, isNot(contains('por a ')));
          expect(t, isNot(contains('por o ')));
        }
      }
    });

    test('final chamber is not available before the mystery', () {
      final s = SessaoSolo(SoloDragonService.withSeed(1));
      expect(s.abrirCamaraFinal(), isNull);
      expect(s.camaraFinal, isNull);
    });

    test('turns cannot pass before entering the dungeon', () {
      final s = SessaoSolo(SoloDragonService.withSeed(1));
      expect(s.podePassarTurno, isFalse);
      expect(s.passarTurno(), isNull);
      expect(s.turnos, 0);
      s.avancar();
      expect(s.passarTurno(), 'Nada se move.');
    });

    test(
      'torches or noise raise wandering monsters to 1-2 in 1d6 (LB1 p.72)',
      () {
        // 1º turno não rola; 2º turno rola 1d6 = 2.
        final comLuz =
            SessaoSolo(SoloDragonService.scripted(_entrada([2, 1, 1])))
              ..avancar()
              ..mudarBarulho(true);
        comLuz.passarTurno();
        final errante = comLuz.passarTurno();
        expect(errante, contains('Monstro errante'));
        // O errante traz a página do Livro III, como o encontro do cômodo.
        expect(errante, contains('Ficha: Livro III'));

        final semLuz = SessaoSolo(SoloDragonService.scripted(_entrada([2])))
          ..avancar();
        semLuz.passarTurno();
        expect(semLuz.passarTurno(), contains('Nada se move'));
      },
    );

    test(
      'the turn clock puts out the torch and asks for rest (LB1 p.72-73)',
      () {
        final s = SessaoSolo(SoloDragonService.withSeed(3))
          ..avancar()
          ..acender(FonteDeLuz.tocha);
        expect(s.diario.first.texto, contains('6 turnos'));
        final textos = [for (var i = 0; i < 6; i++) s.passarTurno()!];
        expect(textos[4], contains('5 turnos sem descanso'));
        expect(textos[5], contains('A tocha apaga.'));
        expect(textos[5], contains('exausto'));
        expect(s.relogio.exausto, isTrue);
        s.passarTurno(descanso: true);
        expect(s.diario.first.titulo, 'Turno 7, descanso');
        expect(s.relogio.exausto, isFalse);
      },
    );

    test('undo brings back the clock and the journal', () {
      final s = SessaoSolo(SoloDragonService.withSeed(3))..avancar();
      expect(s.podeDesfazer, isFalse);
      final diario = s.diario.length;
      s
        ..acender(FonteDeLuz.lamparina)
        ..passarTurno();
      expect(s.relogio.turno, 1);
      expect(s.diario.length, diario + 2);
      s.desfazer();
      expect(s.relogio.turno, 0);
      expect(s.relogio.luzes.single.restam, 24);
      expect(s.diario.length, diario + 1);
      s.desfazer();
      expect(s.relogio.luzes, isEmpty);
      expect(s.diario.length, diario);
      expect(s.podeDesfazer, isFalse);
    });

    test('mystery sentence uses contractions and articles', () {
      final q = RumorBoard.fromRumors(const [
        RumorEntry(
          createdBy: 'a Arak-Takna',
          purpose: 'Invocar',
          target: 'líder religioso.',
        ),
        RumorEntry(
          createdBy: 'o próprio Orcus',
          purpose: 'Vigiar',
          target: 'espada.',
        ),
        RumorEntry(createdBy: 'um Rei', purpose: 'Enviar', target: 'Orcus.'),
      ]);
      q.eliminate(ColumnId.a, 1);
      q.eliminate(ColumnId.a, 2);
      q.eliminate(ColumnId.b, 1);
      q.eliminate(ColumnId.b, 2);
      q.eliminate(ColumnId.c, 0);
      q.eliminate(ColumnId.c, 2);
      expect(
        fraseDoMisterio(q),
        'A masmorra foi criada pela Arak-Takna para invocar uma espada.',
      );
      expect(porQuem('o próprio Orcus'), 'pelo próprio Orcus');
      expect(comArtigo('Orcus'), 'Orcus');
    });

    test('result 7 of A5.3 reads as a free choice (LB2 p.161)', () {
      final m = DungeonSetup(
        type: 'Sua Escolha',
        entrance: 'Escolha Livremente',
        typeRoll: 7,
        rumorBoard: _QuadroVazio.quadro,
      );
      expect(textoEntrada(m), startsWith('Tipo e entrada à sua escolha'));
      expect(tipoDaMasmorra(m), 'à sua escolha');
      expect(nomeDaEntrada(m), 'Entrada à sua escolha');
    });

    test('helpers start with 3 PV and are not exported in a full party', () {
      final s = SessaoSolo(SoloDragonService.withSeed(2))..novoAjudante();
      expect(s.ajudantes.single.hp, 3);
      expect(
        sessaoParaDocumento(s).blocos.map((b) => b.titulo),
        contains('Ajudantes'),
      );
      s.composicao = SoloPartyComposition.fullParty;
      expect(
        sessaoParaDocumento(s).blocos.map((b) => b.titulo),
        isNot(contains('Ajudantes')),
      );
    });

    test('a new dungeon drops fallen helpers and heals the rest', () {
      final s = SessaoSolo(SoloDragonService.withSeed(2))
        ..novoAjudante()
        ..novoAjudante()
        ..trocarPostura(1)
        ..ferir(4);
      expect(s.ajudantes.map((h) => h.hp), [0, 2]);
      s.novaAventura();
      expect(s.ajudantes.map((h) => h.hp), [3]);
    });

    test('treasure and trap texts read cleanly', () {
      const t = TreasureResult(roll: 7, type: 'Peças de Ouro', checks: []);
      expect(textoTesouro(t), '2d6: 7. Nada de valor.');
      const c = TreasureCheck(
        column: 'Peças de Ouro',
        chanceIn6: 3,
        roll: 1,
        success: true,
        reward: '4 PO',
        quantityDice: '1d6',
        amount: 4,
      );
      expect(
        textoTesouroCheck(c),
        'Peças de Ouro: 3 em 1d6, saiu 1. 1d6: 4 PO.',
      );
    });
  });
}

/// Rolagens para montar a masmorra (9×2 dos rumores + 2d6 = 7) e entrar
/// num cômodo de porta branca (tipo 2d6 + portas 13), seguidas de [resto].
List<int> _entrada(List<int> resto) => [
  // Rumores sem trecho repetido: linhas 11, 22 e 33.
  for (final d in [1, 2, 3]) ...List.filled(6, d),
  3, 4, // A5.3: 7
  1, 1, // A5.4: 2, escada que sobe
  1, 3, // portas 13 (branca)
  ...resto,
];

class _QuadroVazio {
  static final quadro = RumorBoard.fromRumors(const [
    RumorEntry(createdBy: 'um Rei', purpose: 'Vigiar', target: 'lich.'),
    RumorEntry(createdBy: 'um Rei', purpose: 'Vigiar', target: 'lich.'),
    RumorEntry(createdBy: 'um Rei', purpose: 'Vigiar', target: 'lich.'),
  ]);
}
