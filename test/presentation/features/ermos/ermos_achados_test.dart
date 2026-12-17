import 'package:flutter_test/flutter_test.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_documento.dart';

void main() {
  final gerador = GeradorDeAchados();

  group('Fichas dos achados', () {
    test('todo tipo de descoberta vira ficha em todo terreno', () {
      for (final terreno in HexTerrain.values) {
        for (final tipo in DiscoveryType.values) {
          for (var i = 0; i < 5; i++) {
            final a = gerador.gerar(tipo, terreno);
            expect(a.tipo, tipo);
            expect(a.terreno, terreno);
            expect(a.titulo, isNotEmpty);
            expect(a.resumo, isNotEmpty);
            expect(a.blocos, isNotEmpty);
            for (final b in a.blocos) {
              for (final c in b.campos) {
                expect(c.rotulo, isNot(startsWith('•')));
                expect(c.valor.trim(), isNotEmpty, reason: c.rotulo);
              }
            }
          }
        }
      }
    });

    test('perigo natural mostra pontos de jornada (Guia Ermos p. 77)', () {
      final p = gerador.servico.describeNaturalDanger(
        NaturalDangerType.altitude,
        terrain: HexTerrain.mountain,
      );
      final a = gerador.perigo(p, HexTerrain.mountain);
      expect(a.marcadores.single, ('+2', 'pontos de jornada'));
      expect(
        a.blocos.first.campos.map((c) => c.rotulo),
        contains('Contramedidas'),
      );
    });

    test('tribo traz especiais e religiosos (Guia Ermos p. 61)', () {
      final t = gerador.servico.generateTribeWithRoll(HexTerrain.forest, 2);
      expect(t.type, 'Goblin');
      var achou = false;
      for (var i = 0; i < 50 && !achou; i++) {
        final a = gerador.covil(HexTerrain.forest);
        if (!a.titulo.startsWith('Tribo de')) continue;
        achou = true;
        final rotulos = a.blocos.last.campos.map((c) => c.rotulo).toList();
        expect(rotulos, contains('Membros'));
        expect(rotulos, contains('Soldados'));
      }
    });

    test('tribo não mostra especial zerado (Guia Ermos p. 61)', () {
      for (final terreno in HexTerrain.values) {
        for (var roll = 1; roll <= 6; roll++) {
          for (var i = 0; i < 20; i++) {
            final t = gerador.servico.generateTribeWithRoll(terreno, roll);
            expect(
              t.specialDescription,
              isNot(matches(RegExp(r': 0\b'))),
              reason: t.type,
            );
          }
        }
      }
    });

    test('covil com título no singular (Guia Ermos p. 55)', () {
      const singulares = {
        'Masmorra',
        'Caverna',
        'Toca',
        'Ninho',
        'Acampamento',
      };
      for (var i = 0; i < 60; i++) {
        final a = gerador.covil(HexTerrain.forest);
        if (a.titulo.startsWith('Tribo')) continue;
        expect(singulares, contains(a.titulo));
      }
      expect(gerador.servico.lairTypeAndOccupation(3, 1).$1, LairType.burrows);
    });

    test('habitantes da ilha ganham a linha Ficha (Guia Ermos p. 66)', () {
      final a = GeradorDeAchados.comFichas(
        Achado(
          tipo: DiscoveryType.riversRoadsIslands,
          titulo: 'Ilha',
          resumo: 'Terra firme no meio da água.',
          imagem: '',
          terreno: HexTerrain.ocean,
          blocos: [
            Bloco('Ilha', campos: [Campo('Habitantes', 'Banshee')]),
          ],
        ),
      );
      expect(a.blocos.single.campos.map((c) => c.rotulo), contains('Ficha'));
    });

    test(
      'Teste de Explorar mostra o 1d6 e, havendo achado, o dado do tipo',
      () {
        var comAchado = 0;
        for (var i = 0; i < 300; i++) {
          final h = gerador.explorar(
            numero: i + 1,
            terreno: HexTerrain.plain,
            selvagem: i.isEven,
            comRio: false,
          );
          expect(h.teste.lados, 6);
          expect(h.teste.texto, matches(RegExp(r'^1d6: [1-6]$')));
          if (h.teste.valor == 1) {
            comAchado++;
            expect(h.tipo!.lados, h.selvagem ? 6 : 8);
            expect(h.achado, isNotNull);
          } else {
            expect(h.tipo, isNull);
            expect(h.achado, isNull);
          }
        }
        expect(comAchado, greaterThan(0));
      },
    );

    test('seguir o rio usa a coluna Continuação (Guia Ermos p. 63)', () {
      final r = gerador.servico.generateRiversRoadsIslandsWithRolls(
        isOcean: false,
        hasRiver: false,
        typeRoll: 6,
        directionRoll: 3,
      );
      final a = gerador.curso(r, HexTerrain.plain);
      expect(a.curso, RiversRoadsIslandsType.river);
      expect(a.resumo, contains('lado 4 para o lado 2'));
      gerador.seguir(a);
      gerador.seguir(a);
      // Se o rio desaguar num lago no primeiro trecho, não há segundo.
      expect(a.trechos, hasLength(a.encerrado ? inInclusiveRange(1, 2) : 2));
      expect(artigoDoCurso(a), 'o rio');
    });

    test('depois que o curso acaba, não há mais o que seguir '
        '(Guia Ermos p. 63-64)', () {
      final r = gerador.servico.generateRiversRoadsIslandsWithRolls(
        isOcean: false,
        hasRiver: false,
        typeRoll: 1,
        directionRoll: 1,
      );
      final a = gerador.curso(r, HexTerrain.hill);
      for (var i = 0; i < 500 && !a.encerrado; i++) {
        gerador.seguir(a);
      }
      expect(a.encerrado, isTrue);
      final n = a.trechos.length;
      expect(a.trechos.last, contains('termina'));
      expect(gerador.seguir(a), isNull);
      expect(a.trechos, hasLength(n));
    });

    test('fichas sem rótulo repetido, sem "(tabela" e sem "(a)"', () {
      for (final terreno in HexTerrain.values) {
        for (final tipo in DiscoveryType.values) {
          for (var i = 0; i < 20; i++) {
            final a = gerador.gerar(tipo, terreno);
            final textos = [a.titulo, a.resumo];
            for (final b in a.blocos) {
              final rotulos = b.campos.map((c) => c.rotulo).toList();
              expect(
                rotulos.toSet().length,
                rotulos.length,
                reason: '${a.titulo}: $rotulos',
              );
              textos.addAll(b.campos.map((c) => c.valor));
              textos.addAll(b.paragrafos);
            }
            for (final t in textos) {
              expect(t, isNot(contains('(tabela')), reason: t);
              expect(t, isNot(contains('Tabela 4.')), reason: t);
              expect(t, isNot(contains('(a)')), reason: t);
              expect(t, isNot(contains('..')), reason: t);
              expect(
                t,
                isNot(
                  matches(
                    RegExp(
                      r'(^|[^\d+\-.])1 (anos|séculos|décadas|andares|salas|'
                      r'metros|rumores|ovos|filhotes|membros|soldados|'
                      r'passagens|câmaras|níveis|subterrâneos)\b',
                    ),
                  ),
                ),
                reason: t,
              );
            }
          }
        }
      }
    });

    test('preposição do terreno', () {
      expect(noTerreno(HexTerrain.ocean), 'no oceano');
      expect(noTerreno(HexTerrain.forest), 'na floresta');
      expect(noTerreno(HexTerrain.swamp), 'no pântano');
    });

    test('ilha não tem curso para seguir', () {
      final r = gerador.servico.generateRiversRoadsIslandsWithRolls(
        isOcean: true,
        hasRiver: false,
        typeRoll: 4,
        directionRoll: 1,
      );
      expect(gerador.curso(r, HexTerrain.ocean).curso, isNull);
    });
  });

  group('Documento dos ermos', () {
    test('achado e diário vão para o Markdown', () {
      final h = HexExplorado(
        numero: 3,
        terreno: HexTerrain.swamp,
        selvagem: true,
        teste: const Rolagem('Teste de Explorar', 6, 1),
        tipo: const Rolagem('Tabela 4.3', 6, 6),
        achado: gerador.gerar(DiscoveryType.naturalDangers, HexTerrain.swamp),
      );
      final doc = ermosParaDocumento(h.achado, [h]);
      final md = doc.toMarkdown();
      expect(doc.titulo, h.achado!.titulo);
      expect(md, contains('## Diário'));
      expect(
        md,
        contains(
          'Hex 3, Pântano: Teste de Explorar 1d6: 1, Tabela 4.3 1d6: 6.',
        ),
      );
    });

    test('sem achado, o documento é só o diário', () {
      const h = HexExplorado(
        numero: 1,
        terreno: HexTerrain.desert,
        selvagem: false,
        teste: Rolagem('Teste de Explorar', 6, 5),
      );
      final doc = ermosParaDocumento(null, [h]);
      expect(doc.titulo, 'Diário dos ermos');
      expect(doc.toMarkdown(), contains('Nada encontrado'));
    });

    test('documento conta todos os Hex, não só os do diário', () {
      const h = HexExplorado(
        numero: 30,
        terreno: HexTerrain.desert,
        selvagem: false,
        teste: Rolagem('Teste de Explorar', 6, 5),
      );
      final doc = ermosParaDocumento(null, [h], explorados: 30);
      expect(doc.subtitulo, '30 Hex explorados nesta sessão');
      expect(
        doc.toMarkdown(),
        contains('Os 29 primeiros Hex da sessão ficaram fora do diário'),
      );
    });

    test('trechos seguidos entram no documento', () {
      final r = gerador.servico.generateRiversRoadsIslandsWithRolls(
        isOcean: false,
        hasRiver: false,
        typeRoll: 1,
        directionRoll: 1,
      );
      final a = gerador.curso(r, HexTerrain.hill);
      gerador.seguir(a);
      final md = ermosParaDocumento(a, const []).toMarkdown();
      expect(md, contains('## Seguindo a estrada'));
      expect(md, contains('Hex 2: '));
    });
  });
}
