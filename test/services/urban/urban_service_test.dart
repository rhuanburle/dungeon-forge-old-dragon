import 'package:dungeon_forge/services/urban/urban_service.dart';
import 'package:dungeon_forge/tables/urban/evento_tables.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:test/test.dart';

import 'dados_fixos.dart';

UrbanService servico(DadosFixos dados) => UrbanService(roller: dados);

void main() {
  group('gerarLocalidade — Dados & Tabelas, pp. 93–95', () {
    test('p. 94: Assentamento joga cada coluna com 1d6', () {
      final d = DadosFixos([4, 7, 5, 2, 1, 6]);
      final l =
          servico(d).gerarLocalidade(tipo: TipoLocalidade.assentamento)
              as LocalidadePequena;
      expect(d.pedidos, ['1d6', '1d10', '1d6', '1d6', '1d6', '1d6']);
      expect(l.tipo, 'Assentamento');
      expect(l.populacao.valor, '40+1d10');
      expect(l.habitantes, 47);
      expect(l.atividade.valor, 'Agrícola');
      expect(l.especialidade!.valor, 'Pecuária (gado, cavalo, cabra, ovelha)');
      expect(l.governo.valor, 'Comuna/Conselho');
      expect(l.alinhamento.valor, 'Caótico');
      expect(l.titulo, 'Assentamento');
      expect(l.campos().first.key, 'População, 1d6: 4');
      expect(d.esgotado, isTrue);
    });

    test('p. 93: grupo pequeno aleatório 1d10 = 10 → Vila (p. 95)', () {
      final d = DadosFixos([10, 6, 20, 1, 3, 2, 5]);
      final l = servico(d).gerarLocalidade() as LocalidadePequena;
      expect(l.sorteioTipo!.rolagem, '1d10: 10');
      expect(l.tipo, 'Vila');
      expect(l.habitantes, 970);
      expect(l.atividade.valor, 'Extrativista');
      expect(l.especialidade!.valor, 'Madeireiras e carpintaria de base');
      expect(l.governo.valor, 'Burgo/Líder Escolhido: Burgomestre');
      expect(l.alinhamento.valor, 'Caótico');
    });

    test('p. 95: Aldeia com Manufatura usa a coluna Manufatura', () {
      final d = DadosFixos([1, 50, 6, 4, 4, 1]);
      final l =
          servico(d).gerarLocalidade(tipo: TipoLocalidade.aldeia)
              as LocalidadePequena;
      expect(l.habitantes, 250);
      expect(l.atividade.valor, 'Manufatura');
      expect(l.especialidade!.valor, 'Cerâmica e olaria');
      expect(l.governo.valor, 'Domínio/Senhor Local (Sir/Lady)');
    });

    test('p. 94: Povoado 100+1d20', () {
      final d = DadosFixos([3, 20, 1, 1, 1, 1]);
      final l =
          servico(d).gerarLocalidade(tipo: TipoLocalidade.povoado)
              as LocalidadePequena;
      expect(d.pedidos[1], '1d20');
      expect(l.habitantes, 120);
      expect(l.atividade.valor, 'Extrativista');
    });
  });

  group('gerarLocalidade — Gotejamento de Dados, pp. 88–93', () {
    test('cidade usa 7d6', () {
      final d = DadosFixos([6, 6, 5, 3, 3, 3, 1]);
      final c =
          servico(d).gerarLocalidade(tipo: TipoLocalidade.cidade)
              as CidadeGotejada;
      expect(d.pedidos, List.filled(7, '1d6'));
      expect(c.dados, [6, 6, 5, 3, 3, 3, 1]);
    });

    test('pp. 89–93: exemplo completo com duas 6 e uma trinca', () {
      final c = UrbanService().montarCidade([6, 6, 5, 3, 3, 3, 1]);
      // (3+3+3+1)+1 = 11 × 10.000 (dois 6)
      expect(c.habitantes, 110000);
      expect(c.tipo, 'Metrópole');
      expect(c.distritos.map((x) => x.status), [5, 4, 3, 2, 2, 2, 1, 2]);
      expect(c.distritos.first.tema, contains('Castelo'));
      expect(c.distritos[2].tema, 'Distrito do Mercado');
      expect(c.distritos[6].tema, 'Distrito Residencial Pobre');
      expect(c.distritos.last.dado, isNull); // > 50 mil habitantes
      expect(c.atividade, 'Serviços'); // dado diferente 6
      expect(c.resultadoMaisRepetido, 3);
      // p. 92: Especialidade = maior número que se repete (6, duas vezes).
      expect(c.resultadoEspecialidade, 6);
      expect(
        c.especialidade,
        'Atividades Financeiras (bancos, pregões e cunhagem)',
      );
      expect(c.estatutoPolitico, 'Domínio');
      expect(c.combinacao, 'uma trinca');
      expect(c.alinhamento, 'Neutro');
      expect(c.muralhas, contains('parcial'));
      expect(c.portoes, 2);
      expect(c.esgoto, isTrue);
      expect(c.campos(), isNotEmpty);
    });

    test('p. 92: Duas Trincas → Cidade-Estado; empate de repetição', () {
      final c = UrbanService().montarCidade([1, 1, 1, 4, 4, 4, 5]);
      expect(c.estatutoPolitico, 'Cidade-Estado');
      expect(c.resultadoMaisRepetido, 4); // empate: o mais alto
      expect(c.atividade, 'Agrícola');
      expect(c.especialidade, 'Culturas exóticas (fumo, cânhamo, café)');
      expect(c.habitantes, 8000); // (1+1+1)+1 × 2.000
      expect(c.tipo, 'Cidade');
      expect(c.portoes, 2);
    });

    test('p. 92: Quina → Cidade Livre; Quadra → Burgo', () {
      expect(
        UrbanService().montarCidade([2, 2, 2, 2, 2, 4, 6]).estatutoPolitico,
        'Cidade Livre',
      );
      expect(
        UrbanService().montarCidade([5, 5, 5, 5, 1, 2, 3]).estatutoPolitico,
        'Burgo',
      );
    });

    test('p. 92–93: muralhas por pares/ímpares e esgoto sem 6', () {
      final c = UrbanService().montarCidade([6, 6, 6, 1, 2, 4, 4]);
      expect(c.muralhas, 'Sim, há uma muralha.');
      expect(c.esgoto, isFalse); // 6 é o que mais se repete
      expect(c.habitantes, 80000); // (1+2)+1 × 20.000
    });

    test('p. 90: seis resultados 6 multiplicam por 100', () {
      final c = UrbanService().montarCidade([6, 6, 6, 6, 6, 6, 2]);
      expect(c.habitantes, 300);
      expect(c.notas.first, contains('6 resultados 6'));
    });

    test('p. 90: sete resultados 6 não têm população definida', () {
      final c = UrbanService().montarCidade(List.filled(7, 6));
      expect(c.habitantes, isNull);
      expect(c.calculoHabitantes, contains('280 mil'));
    });
  });

  group('gerarNpc — Tabela 1.2, p. 16', () {
    DadosFixos fixos(List<int> r) =>
        DadosFixos(r, depois: DiceRoller.withSeed(0));
    test('p. 16: 01 Condenado não desdobra', () {
      final d = fixos([1]);
      final n = servico(d).gerarNpc();
      expect(n.classeSocial.valor, 'Condenado');
      expect(n.ocupacao, isNull);
      expect(n.oficio, 'Condenado');
      expect(n.titulo, endsWith(', condenado'));
    });
    test('p. 16: Homem Livre 30 → Trabalhador Livre', () {
      final d = fixos([50, 30]);
      final n = servico(d).gerarNpc();
      expect(d.pedidos, ['1d100', '1d100']);
      expect(n.classeSocial.valor, 'Homem Livre');
      expect(n.ocupacao!.valor, 'Trabalhador Livre');
      expect(n.campos()[1].key, 'Ocupação, 1d100: 30');
    });
    test('p. 16: Clero e Nobreza', () {
      expect(
        servico(fixos([99, 5])).gerarNpc().oficio,
        'Sacerdotes não Ordenados',
      );
      expect(
        servico(fixos([100, 100])).gerarNpc().oficio,
        'Membro da Família Real',
      );
    });
    test('depois da ocupação, raça 1d8 (A3.1), sexo, nome e traços', () {
      // Homem Livre/Soldado; humano (5), feminino (2), Ma+cia; aparência
      // 1d6 ×3 e personalidade 1d6 ×3 (Livro I).
      final d = DadosFixos([50, 85, 5, 2, 6, 6, 1, 2, 3, 2, 1, 1]);
      final n = servico(d).gerarNpc();
      expect(d.esgotado, isTrue);
      expect(d.pedidos.sublist(2, 4), ['1d8', '1d2']);
      expect(n.titulo, 'Macia, soldado');
      expect(n.pessoa!.historico, isNull);
      final campos = Map.fromEntries(n.campos());
      expect(
        campos['Raça e sexo, Tabela A3.1, 1d8: 5, 1d2: 2'],
        'Humano, feminino',
      );
      expect(campos.values, contains('alto, calvo, pálido'));
      expect(campos.values, contains('distraído, gentil, otimista'));
    });
  });

  group('Rumores e Sussurros, pp. 19–21 e 31', () {
    test('p. 19: rumor 3 com 1d6 = 2 é falso', () {
      final r = servico(DadosFixos([3, 2])).gerarRumor();
      expect(r.rumor.valor, contains('esgotos'));
      expect(r.falso, isTrue);
      expect(servico(DadosFixos([1, 3])).gerarRumor().falso, isFalse);
    });
    test('p. 31: 1d4 rumores por noite', () {
      final d = DadosFixos([2, 1, 1, 2, 6]);
      expect(servico(d).gerarRumoresDaNoite(), hasLength(2));
      expect(d.esgotado, isTrue);
    });
    test('p. 31: os rumores da noite não se repetem', () {
      // 1d4 = 2; rumor 1, verdade 1; rumor 1 de novo → rola 2, verdade 6.
      final d = DadosFixos([2, 1, 1, 1, 2, 6]);
      final rumores = servico(d).gerarRumoresDaNoite();
      expect(rumores.map((r) => r.rumor.resultado), [1, 2]);
      expect(d.esgotado, isTrue);
    });
    test('pp. 20–21: Sussurro com 10 pistas (1d12)', () {
      final d = DadosFixos([1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
      final s = servico(d).gerarSussurro();
      expect(d.pedidos, List.filled(10, '1d12'));
      expect(s.sujeito.valor, 'O conselheiro mais antigo');
      expect(s.faccao1.valor, 'O Conselho Real/Ministros do Rei');
      expect(s.acao.valor, 'Roubar documentos');
      expect(s.alvo.valor, 'Um diplomata estrangeiro');
      expect(s.faccao2.valor, 'A Igreja de…');
      expect(s.motivo.valor, 'Corrupção revelada');
      expect(s.reviravolta.valor, 'Houve um incêndio inesperado');
      expect(s.consequencia.valor, 'O povo vai se rebelar');
      expect(s.fonte.valor, 'Um sargento durante a folga');
      expect(s.origem.valor, 'Um julgamento injusto');
      expect(
        s.fraseInicial,
        startsWith(
          '“Dizem que alguém do Conselho Real (ou dos ministros do rei) '
          'planeja algo contra alguém da Igreja de… Ninguém',
        ),
      );
      expect(
        s.fraseCompleta,
        '“Dizem que o conselheiro mais antigo do Conselho Real (ou dos '
        'ministros do rei) planeja roubar documentos de um diplomata '
        'estrangeiro da Igreja de…, por conta de uma corrupção revelada, mas '
        'houve um incêndio inesperado, o que pode levar a uma revolta do '
        'povo. Segundo um sargento de folga, tudo começou por causa de '
        'um julgamento injusto.”',
      );
      expect(s.lacunas, ['Pista 5, facção: igreja de qual divindade?']);
      expect(s.campos(), hasLength(14));
    });
  });

  group('Quadro de Anúncios — Tabela 2.7, pp. 31–33', () {
    test('p. 32: 1d4 = 4, 1d20 = 10 → pirata, 5.000 PO', () {
      final d = DadosFixos([4, 10]);
      final a = servico(d).gerarAnuncio();
      expect(d.pedidos, ['1d4', '1d20']);
      expect(a.coluna, ColunaQuadroAnuncios.procuraSe);
      expect(a.anuncio.valor, startsWith('Pirata de renome'));
    });
    test('p. 32: coluna escolhida não joga 1d4', () {
      final d = DadosFixos([11]);
      final a = servico(
        d,
      ).gerarAnuncio(coluna: ColunaQuadroAnuncios.decretosLocais);
      expect(a.dadoColuna, isNull);
      expect(a.anuncio.valor, 'Execução em praça pública amanhã');
    });
    test('p. 31: quadro com 1d4+1 anúncios', () {
      final d = DadosFixos([1, 1, 19, 2, 1]);
      final q = servico(d).gerarQuadroDeAnuncios();
      expect(q.anuncios, hasLength(2));
      expect(q.anuncios.first.anuncio.valor, 'Compro ouro!');
    });
  });

  group('gerarConstrucao — pp. 55–57', () {
    test('p. 55: Status 3, procura 4 em 1d6 falha', () {
      final c = servico(
        DadosFixos([4]),
      ).gerarConstrucao(status: StatusDistrito.status3, procurar: true);
      expect(c.encontrada, isFalse);
      expect(c.andares, isNull);
    });
    test('pp. 55–57: ocupada, com coisas especiais e quantidades', () {
      final d = DadosFixos([3, 2, 5, 3, 6, 2, 6, 6, 5]);
      final c = servico(
        d,
      ).gerarConstrucao(status: StatusDistrito.status3, procurar: true);
      expect(c.encontrada, isTrue);
      expect(c.ocupada, isTrue);
      expect(c.ocupantes!.valor, '2d4 bandidos escondidos no prédio');
      expect(c.andares!.valor, 'Dois andares');
      expect(c.antesDoAbandono!.valor, 'Prédio Público');
      expect(c.estadoGeral!.valor, startsWith('Destruído'));
      expect(
        c.coisasEspeciais!.valor,
        startsWith('Esconderijo de contrabandistas'),
      );
      expect(c.quantidades.single.toString(), '2d4 = 5');
      expect(d.esgotado, isTrue);
    });
    test('p. 57: cada quantidade aparece dentro da própria linha', () {
      final d = DadosFixos([3, 2, 2, 3, 6, 2, 6, 3, 3, 14, 9, 4, 2]);
      final c = servico(
        d,
      ).gerarConstrucao(status: StatusDistrito.status3, procurar: true);
      expect(d.esgotado, isTrue);
      String valor(String rotulo) =>
          c.campos().firstWhere((e) => e.key.startsWith(rotulo)).value;
      expect(
        valor('Ocupantes'),
        '1d4 (3) famílias de sem-teto com 3d8 (14) pessoas',
      );
      expect(
        valor('Coisas especiais'),
        endsWith('2d8 (9) PC, 1d6 (4) PP e 1d4 (2) PO'),
      );
      expect(c.campos().map((e) => e.key), isNot(contains('Quantidades')));
    });
    test('p. 56: Status 5, ocupação 2 → desocupada; ninho 2d10', () {
      final d = DadosFixos([2, 1, 2, 4, 1, 13]);
      final c = servico(d).gerarConstrucao(status: StatusDistrito.status5);
      expect(c.ocupada, isFalse);
      expect(c.ocupantes, isNull);
      expect(c.coisasEncontradas!.valor, 'Ninho com 2d10 Ratos');
      expect(c.quantidades.single.total, 13);
      expect(c.titulo, 'Residência');
    });
  });

  group('gerarEncontro — Eventos Urbanos, pp. 58–67', () {
    test('p. 59 e p. 63: Status 2, 2d6 = 3 Drama, 1d20 = 11 Briga', () {
      final d = DadosFixos([3, 11, 3]);
      final e = servico(d).gerarEncontro(status: StatusDistrito.status2);
      expect(d.pedidos, ['2d6', '1d20', '1d4']);
      expect(e.tipo, 'Drama');
      expect(e.evento!.titulo, 'Briga');
      expect(e.texto, contains('destroem barris no meio da rua'));
      expect(e.texto, isNot(contains('[')));
      expect(e.variacoes.single.toString(), '1d4: 3 → barris');
      expect(e.reiniciaTrajeto, isTrue);
    });
    test('p. 58: chance de evento em 1d10 por Status', () {
      final nada = servico(
        DadosFixos([2]),
      ).gerarEncontro(status: StatusDistrito.status5, testarChance: true);
      expect(nada.ocorreu, isFalse);
      expect(nada.evento, isNull);
      final d = DadosFixos([5, 12, 4]);
      final e = servico(
        d,
      ).gerarEncontro(status: StatusDistrito.status1, testarChance: true);
      expect(e.ocorreu, isTrue);
      expect(e.tipo, 'Estranho');
      expect(e.evento!.titulo, 'Estátua');
    });
    test('p. 66–67: noite, crime, Status 3: 1d20+5', () {
      final d = DadosFixos([1, 2, 4]);
      final e = servico(d).gerarEncontro(
        status: StatusDistrito.status3,
        periodo: PeriodoDoDia.noite,
      );
      expect(d.pedidos, ['1d6', '1d20', '1d4']);
      expect(e.numeroEvento, 7);
      expect(e.evento!.titulo, 'Corrupção');
      expect(
        e.texto,
        contains('aceitam moedas de ouro para fazer vista grossa'),
      );
      expect(e.rolagemEvento, '1d20+5: 2 → 7');
    });
    test('p. 66: noite, Status 5, resultado menor que 1 cancela', () {
      final e = servico(DadosFixos([4, 5])).gerarEncontro(
        status: StatusDistrito.status5,
        periodo: PeriodoDoDia.noite,
      );
      expect(e.ocorreu, isFalse);
      expect(e.evento, isNull);
      expect(e.notas.single, contains('cancelado'));
    });
    test('p. 68: noite, Status 1: 1d20+20 = 30 → 30. Morte', () {
      final e = servico(DadosFixos([1, 10])).gerarEncontro(
        status: StatusDistrito.status1,
        periodo: PeriodoDoDia.noite,
      );
      expect(e.numeroEvento, 30);
      expect(e.evento!.titulo, 'Morte');
      expect(e.notas, isEmpty);
    });
    test('p. 68: noite, Status 1: 1d20 = 20 → 40. Desespero', () {
      final e = servico(DadosFixos([4, 20])).gerarEncontro(
        status: StatusDistrito.status1,
        periodo: PeriodoDoDia.noite,
      );
      expect(e.numeroEvento, 40);
      expect(e.evento!.titulo, 'Desespero');
    });
    test('p. 68: noite, Status 2: 1d20+10 = 28 → Execução; 38 com 1d4', () {
      final e = servico(DadosFixos([3, 18])).gerarEncontro(
        status: StatusDistrito.status2,
        periodo: PeriodoDoDia.noite,
      );
      expect(e.numeroEvento, 28);
      expect(e.evento!.titulo, 'Execução');
      final r = servico(DadosFixos([3, 18, 4])).gerarEncontro(
        status: StatusDistrito.status1,
        periodo: PeriodoDoDia.noite,
      );
      expect(r.numeroEvento, 38);
      expect(r.texto, contains('brigam por ratos mortos'));
    });
    test('p. 66: noite, cada Status cai dentro da lista de 1 a 40', () {
      final faixas = {1: (21, 40), 2: (11, 30), 3: (6, 25), 4: (-4, 15)};
      for (final MapEntry(key: st, value: (lo, hi)) in faixas.entries) {
        for (var d20 = 1; d20 <= 20; d20++) {
          final e = servico(DadosFixos([1, d20, 1])).gerarEncontro(
            status: StatusDistrito.deValor(st),
            periodo: PeriodoDoDia.noite,
          );
          final total = d20 + modificadorEventoNoturnoPorStatus[st]!;
          expect(total, inInclusiveRange(lo, hi));
          if (total < 1) {
            expect(e.ocorreu, isFalse);
          } else {
            expect(e.numeroEvento, total);
            expect(e.evento, isNotNull);
          }
        }
      }
    });
    test('p. 66: noite sem crime usa a Tabela 3.1', () {
      final d = DadosFixos([5, 7, 1, 1]);
      final e = servico(d).gerarEncontro(
        status: StatusDistrito.status3,
        periodo: PeriodoDoDia.noite,
      );
      expect(e.tipo, 'Cotidiano');
      expect(e.evento!.titulo, 'Carregadores');
      expect(e.texto, contains('rua estreita com uma caixa'));
    });
    test('p. 66: noite sem crime nunca vira Crime (2d6 de novo)', () {
      // Status 2: 2d6 = 4 é Crime; joga de novo: 7 Cotidiano.
      final d = DadosFixos([6, 4, 7, 1, 1]);
      final e = servico(d).gerarEncontro(
        status: StatusDistrito.status2,
        periodo: PeriodoDoDia.noite,
      );
      expect(d.pedidos, ['1d6', '2d6', '2d6', '1d20', '1d4']);
      expect(e.tipo, 'Cotidiano');
      expect(e.notas.single, contains('(4)'));
      for (var seed = 0; seed < 400; seed++) {
        final r = UrbanService(roller: DiceRoller.withSeed(seed)).gerarEncontro(
          status: StatusDistrito.values[seed % 5],
          periodo: PeriodoDoDia.noite,
        );
        if (r.dadoCrimeNoturno! > chanceCrimeNoturnoEm1d6) {
          expect(r.tipo, isNot(contains('Crime')));
          expect(r.notas.join(), isNot(contains('Enfrentar')));
        }
      }
    });
    test('p. 66: crime noturno na lista diurna de Crime (p. 64)', () {
      final e = servico(DadosFixos([2, 9])).gerarEncontro(
        status: StatusDistrito.status4,
        periodo: PeriodoDoDia.noite,
        crimeNoturnoNaListaDiurna: true,
      );
      expect(e.tipo, 'Crime');
      expect(e.evento!.titulo, 'Vingança');
      expect(e.notas.single, contains('LB3 p. 183'));
    });
  });

  group('gerarGaleria — Tabelas 2.13–2.15, pp. 51–55', () {
    test('p. 54: Marco 9 → Marcos Especiais 1 + Característica 1', () {
      final d = DadosFixos([8, 9, 1, 1]);
      final g = servico(d).gerarGaleria();
      expect(d.pedidos, ['2d6', '1d10', '1d10', '1d10']);
      expect(g.resultado, 'Marco');
      expect(g.cadeia.map((s) => s.valor), [
        'Jogue 1d10 em Marcos Especiais',
        'Entrada de Masmorra…',
      ]);
      expect(g.marcoCompleto, 'Entrada de Masmorra abandonada há muito tempo');
    });
    test('p. 54: Marco sem "…" não joga Característica', () {
      final g = servico(DadosFixos([8, 1])).gerarGaleria();
      expect(g.caracteristica, isNull);
      expect(g.titulo, 'Entroncamento de Túneis');
    });
    test('p. 54: Achados encadeados até Valiosos 3d8 PC', () {
      final d = DadosFixos([5, 10, 9, 1, 12]);
      final g = servico(d).gerarGaleria();
      expect(g.cadeia.last.valor, '3d8 PC');
      expect(g.quantidades.single.toString(), '3d8 = 12');
      expect(d.pedidos.last, '3d8');
    });
    test('p. 54: Evento 6 Corrente de Ar Repentina', () {
      final g = servico(DadosFixos([3, 6])).gerarGaleria();
      expect(g.titulo, 'Corrente de Ar Repentina');
    });
    test('p. 55: Encontro heroico/mediano usa 1d10 e rola quantidade', () {
      final d = DadosFixos([6, 10, 2]);
      final g = servico(d).gerarGaleria(
        nivel: NivelDoGrupo.heroico,
        dificuldade: DificuldadeEncontro.mediano,
      );
      expect(d.pedidos, ['2d6', '1d10', '1d3']);
      expect(g.encontro!.encontro.valor, 'Verme da Carcaça (1d3)');
      expect(g.encontro!.quantidade!.total, 2);
    });
    test('p. 51: Perdido! não desdobra', () {
      final g = servico(DadosFixos([7])).gerarGaleria();
      expect(g.resultado, 'Perdido!');
      expect(g.cadeia, isEmpty);
    });
    test('p. 52: Perdido! deixa o grupo perdido até um Acesso novo', () {
      final perdido = servico(DadosFixos([7])).gerarGaleria();
      expect(perdido.perdidosDepois, isTrue);
      final marco = servico(DadosFixos([8, 1])).gerarGaleria(perdidos: true);
      expect(marco.perdidosDepois, isTrue);
      expect(Map.fromEntries(marco.campos())['Perdidos'], contains('p. 52'));
      final acesso = servico(DadosFixos([4])).gerarGaleria(perdidos: true);
      expect(acesso.perdidosDepois, isFalse);
      String reconhecimento(ReconhecimentoGaleria g) => g
          .campos()
          .firstWhere((c) => c.key.startsWith('Reconhecimento'))
          .value;
      expect(reconhecimento(acesso), contains('sem Atalho'));
      expect(
        Map.fromEntries(acesso.campos())['Perdidos'],
        'Não mais: acharam um acesso novo.',
      );
      final normal = servico(DadosFixos([4])).gerarGaleria();
      expect(reconhecimento(normal), contains('ganhou um Atalho'));
    });
    test('p. 52: perdido, Fim do Túnel não manda voltar à entrada', () {
      final g = servico(DadosFixos([3, 3])).gerarGaleria(perdidos: true);
      final regras = Map.fromEntries(g.campos())['Regras especiais']!;
      expect(regras, isNot(contains('Voltem')));
      expect(regras, contains('rolem outro turno de Reconhecimento'));
      final porta = servico(DadosFixos([3, 5])).gerarGaleria(perdidos: true);
      expect(
        Map.fromEntries(porta.campos())['Regras especiais'],
        isNot(contains('Voltem')),
      );
    });
    test('p. 50: Enxurrada perde o grupo e afoga 1-2 em 1d6 (LB1 p. 69)', () {
      final g = servico(DadosFixos([3, 7, 1, 1])).gerarGaleria();
      expect(g.perdidosDepois, isTrue);
      expect(
        Map.fromEntries(g.campos())['Enxurrada'],
        contains('1-2 chances em 1d6 de se afogar'),
      );
    });
    test('p. 53/55: desafiador usa 1d12; 2d20+10 bandidos', () {
      final d = DadosFixos([5, 15]);
      final e = servico(d).gerarEncontroEsgoto(
        nivel: NivelDoGrupo.avancado,
        dificuldade: DificuldadeEncontro.desafiador,
      );
      expect(d.pedidos, ['1d12', '2d20']);
      expect(e.quantidade!.total, 25);
      expect(e.encontro.rolagem, '1d12: 5');
    });
    test('p. 53: fácil usa 1d6; encontro solitário', () {
      final d = DadosFixos([4]);
      final e = servico(
        d,
      ).gerarEncontroEsgoto(dificuldade: DificuldadeEncontro.facil);
      expect(d.pedidos, ['1d6']);
      expect(e.encontro.valor, 'Mosca Gigante');
      expect(e.solitario, isTrue);
    });
  });

  test('p. 48: telhado Status 4, 1d6 = 5 → Telhado de Cerâmica', () {
    final t = servico(
      DadosFixos([5]),
    ).gerarTelhado(status: StatusDistrito.status4);
    expect(t.titulo, 'Telhado de Cerâmica');
    expect(t.descricao, contains('telhado inclinado'));
  });

  test('enums têm rótulos para a interface', () {
    expect(StatusDistrito.status3.rotulo, 'Status 3 – Distrito Comum');
    for (final valores in <List<Enum>>[
      TipoLocalidade.values,
      PeriodoDoDia.values,
      NivelDoGrupo.values,
      DificuldadeEncontro.values,
      ColunaQuadroAnuncios.values,
    ]) {
      for (final v in valores) {
        expect((v as dynamic).rotulo as String, isNotEmpty);
      }
    }
  });

  test('geradores com sementes aleatórias nunca falham', () {
    for (var seed = 0; seed < 300; seed++) {
      final s = UrbanService(roller: DiceRoller.withSeed(seed));
      final resultados = <ResultadoUrbano>[
        for (final t in TipoLocalidade.values) s.gerarLocalidade(tipo: t),
        s.gerarNpc(),
        s.gerarRumor(),
        s.gerarSussurro(),
        s.gerarAnuncio(),
        s.gerarQuadroDeAnuncios(),
        for (final st in StatusDistrito.values) ...[
          s.gerarConstrucao(status: st, procurar: seed.isEven),
          s.gerarTelhado(status: st),
          for (final p in PeriodoDoDia.values)
            s.gerarEncontro(status: st, periodo: p, testarChance: seed.isOdd),
        ],
        for (final n in NivelDoGrupo.values)
          for (final dif in DificuldadeEncontro.values)
            s.gerarGaleria(nivel: n, dificuldade: dif),
      ];
      for (final r in resultados) {
        expect(r.titulo, isNotEmpty);
        expect(r.campos(), isNotEmpty);
      }
    }
  });
}
