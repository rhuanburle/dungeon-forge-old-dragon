import 'package:dungeon_forge/tables/urban/construcao_tables.dart';
import 'package:dungeon_forge/tables/urban/evento_tables.dart';
import 'package:dungeon_forge/tables/urban/galeria_tables.dart';
import 'package:dungeon_forge/tables/urban/localidade_tables.dart';
import 'package:dungeon_forge/tables/urban/npc_tables.dart';
import 'package:dungeon_forge/tables/urban/rumor_tables.dart';
import 'package:dungeon_forge/tables/urban/tabela_urbana.dart';
import 'package:test/test.dart';

/// Todas as tabelas com dado fixo (notação XdY).
final Map<String, TabelaUrbana<Object?>> tabelas = {
  for (final a in tabelaAtividadeEconomica)
    a.especialidades.nome: a.especialidades,
  economiaGotejamento.nome: economiaGotejamento,
  for (final t in tabelaEspecialidadeCidade.values) t.nome: t,
  alinhamentoGotejamento.nome: alinhamentoGotejamento,
  grupoUrbanoPequeno.nome: grupoUrbanoPequeno,
  tabelaAssentamentos.nome: tabelaAssentamentos,
  tabelaPovoado.nome: tabelaPovoado,
  tabelaAldeia.nome: tabelaAldeia,
  tabelaVila.nome: tabelaVila,
  tabelaClasseSocial.nome: tabelaClasseSocial,
  for (final t in desdobramentoClasseSocial.values) t.nome: t,
  exemplosRumorTradicional.nome: exemplosRumorTradicional,
  for (final t in [
    sussurroSujeito,
    sussurroFaccao,
    sussurroAcao,
    sussurroAlvo,
    sussurroMotivo,
    sussurroReviravolta,
    sussurroConsequencia,
    sussurroFonte,
    sussurroOrigem,
  ])
    t.nome: t,
  colunaQuadroAnuncios.nome: colunaQuadroAnuncios,
  for (final t in tabelaQuadroAnuncios.values) t.nome: t,
  for (final t in [
    construcaoOcupantes,
    construcaoAndares,
    construcaoAntesDoAbandono,
    construcaoEstadoGeral,
    construcaoCoisasEncontradas,
    construcaoCoisasEspeciais,
  ])
    t.nome: t,
  for (final t in tabelaTelhadosPorStatus.values) t.nome: t,
  tabelaReconhecimentoGalerias.nome: tabelaReconhecimentoGalerias,
  for (final t in [
    galeriaMarcos,
    galeriaMarcosEspeciais,
    galeriaCaracteristica,
    galeriaEventos,
    galeriaAchadosSemValor,
    galeriaAchadosUteis,
    galeriaAchadosValiosos,
    encontrosEsgotoIniciante,
    encontrosEsgotoHeroico,
    encontrosEsgotoAvancado,
  ])
    t.nome: t,
  for (final t in tabelaTipoEventoDiurno.values) t.nome: t,
  for (final t in listasEventosDiurnos.values) t.nome: t,
};

(int, int) faixaDoDado(String dado) {
  final m = RegExp(r'^(\d+)d(\d+)$').firstMatch(dado)!;
  final n = int.parse(m[1]!);
  return (n, n * int.parse(m[2]!));
}

void main() {
  group('Cobertura: todo resultado do dado aponta para uma entrada', () {
    for (final entrada in tabelas.entries) {
      final t = entrada.value;
      test('${t.nome} (p. ${t.pagina}, ${t.dado})', () {
        final (min, max) = faixaDoDado(t.dado);
        expect(t.minimo, min);
        expect(t.maximo, max);
        for (var r = min; r <= max; r++) {
          expect(
            t.faixas.where((f) => f.contem(r)),
            hasLength(1),
            reason: 'resultado $r',
          );
          expect(t.consultar(r), isNotNull);
        }
        expect(() => t.consultar(min - 1), throwsRangeError);
        expect(() => t.consultar(max + 1), throwsRangeError);
      });
    }

    test('Eventos Noturnos (pp. 67–68) cobrem 1–40', () {
      expect(eventosNoturnos.minimo, 1);
      expect(eventosNoturnos.maximo, 40);
      for (var r = 1; r <= 40; r++) {
        expect(eventosNoturnos.consultar(r).titulo, isNotEmpty);
      }
    });

    test('Tabela 3.1 (p. 59) e Telhados (p. 48) existem para Status 1–5', () {
      expect(tabelaTipoEventoDiurno.keys, unorderedEquals([1, 2, 3, 4, 5]));
      expect(tabelaTelhadosPorStatus.keys, unorderedEquals([1, 2, 3, 4, 5]));
      expect(chanceEventoEm1d10PorStatus, {5: 1, 4: 2, 3: 3, 2: 4, 1: 5});
      expect(chanceProcurarConstrucaoEm1d6, {5: 1, 4: 2, 3: 3, 2: 4, 1: 5});
      expect(chanceOcupacaoConstrucaoEm1d6, {5: 1, 4: 2, 3: 3, 2: 4, 1: 5});
    });

    test('Colchetes de variação dos eventos (pp. 60–67) têm 4 opções', () {
      final colchete = RegExp(r'\[1d4 – (.*?)\]');
      final todos = [
        for (final l in listasEventosDiurnos.values)
          for (final f in l.faixas) f.valor,
        for (final f in eventosNoturnos.faixas) f.valor,
      ];
      for (final e in todos) {
        expect(
          '['.allMatches(e.texto).length,
          colchete.allMatches(e.texto).length,
          reason: e.titulo,
        );
        for (final m in colchete.allMatches(e.texto)) {
          expect(m[1]!.split('|'), hasLength(4), reason: e.titulo);
        }
      }
    });
  });

  group('Tabela 1.1 Atividade Econômica, p. 13', () {
    test('p. 13: Extrativista 4 = Pesca (fluvial e marítima)', () {
      expect(
        atividadeExtrativista.especialidades.consultar(4),
        'Pesca (fluvial e marítima)',
      );
    });
    test('p. 13: Serviços 6 = Atividades Financeiras', () {
      expect(
        atividadeServicos.especialidades.consultar(6),
        'Atividades Financeiras (bancos, pregões e cunhagem)',
      );
      expect(atividadeServicos.disponivelEm, ['Cidades', 'Metrópoles']);
    });
  });

  group('Gotejamento de Dados e Tabela 5.1, pp. 89–92', () {
    test('p. 91: dado diferente 1 Agrícola, 2–3 Manufatura, 4–6 Serviços', () {
      expect(economiaGotejamento.consultar(1), 'Agrícola');
      expect(economiaGotejamento.consultar(3), 'Manufatura');
      expect(economiaGotejamento.consultar(4), 'Serviços');
    });
    test('p. 91: Tabela 5.1 Manufatura 5 = Vidrarias', () {
      expect(
        tabelaEspecialidadeCidade['Manufatura']!.consultar(5),
        'Vidrarias',
      );
    });
    test('p. 92: alinhamento 1–2 Caótico, 3–4 Neutro, 5–6 Ordeiro', () {
      expect(alinhamentoGotejamento.consultar(2), 'Caótico');
      expect(alinhamentoGotejamento.consultar(3), 'Neutro');
      expect(alinhamentoGotejamento.consultar(6), 'Ordeiro');
    });
    test('pp. 89–90: multiplicadores de habitantes por quantidade de 6', () {
      expect(multiplicadorHabitantesPorSeis, {
        0: 2000,
        1: 5000,
        2: 10000,
        3: 20000,
        4: 30000,
        5: 50000,
        6: 100,
      });
    });
  });

  group('Tabelas 5.2–5.5 Grupos Urbanos Pequenos, pp. 93–95', () {
    test('p. 93: 1d10 1–4 Assentamento, 5–7 Povoado, 8–9 Aldeia, 10 Vila', () {
      expect(grupoUrbanoPequeno.consultar(4), 'Assentamento');
      expect(grupoUrbanoPequeno.consultar(5), 'Povoado');
      expect(grupoUrbanoPequeno.consultar(9), 'Aldeia');
      expect(grupoUrbanoPequeno.consultar(10), 'Vila');
    });
    test('p. 94: Tabela 5.2 Assentamentos linha 4', () {
      final l = tabelaAssentamentos.consultar(4);
      expect(l.populacao, '40+1d10');
      expect(l.atividade, 'Extrativista');
      expect(l.especialidadeExtrativista, 'Salinas Pesca (fluvial e marítima)');
      expect(l.governo, 'Comuna/Líder Escolhido');
      expect(l.alinhamento, 'Neutro');
      expect(l.especialidadeManufatura, isNull);
    });
    test('p. 94: Tabela 5.3 Povoado linha 3 = 100+1d20, Agrícola', () {
      final l = tabelaPovoado.consultar(3);
      expect(l.populacao, '100+1d20');
      expect(l.atividade, 'Agrícola');
    });
    test('p. 95: Tabela 5.4 Aldeia linha 6 = 450+1d20, Manufatura', () {
      final l = tabelaAldeia.consultar(6);
      expect(l.populacao, '450+1d20');
      expect(l.atividade, 'Manufatura');
      expect(l.especialidadeManufatura, 'Joalheria e ourivesaria');
      expect(l.governo, 'Domínio/Senhor Local (Sir/Lady)');
    });
    test('p. 95: Tabela 5.5 Vila linha 2 = Burgomestre, Ordeiro', () {
      final l = tabelaVila.consultar(2);
      expect(l.populacao, '600+1d100');
      expect(l.governo, 'Burgo/Líder Escolhido: Burgomestre');
      expect(l.alinhamento, 'Ordeiro');
    });
  });

  group('Tabela 1.2 Classe Social, p. 16', () {
    test('p. 16: 01 Condenado, 2–98 Homem Livre, 99 Clero, 100 Nobreza', () {
      expect(tabelaClasseSocial.consultar(1), 'Condenado');
      expect(tabelaClasseSocial.consultar(2), 'Homem Livre');
      expect(tabelaClasseSocial.consultar(98), 'Homem Livre');
      expect(tabelaClasseSocial.consultar(99), 'Membro do Clero');
      expect(tabelaClasseSocial.consultar(100), 'Nobreza');
      expect(desdobramentoClasseSocial.containsKey('Condenado'), isFalse);
    });
    test('p. 16: Homens Livres 26–79 Trabalhador Livre, 100 Aventureiros', () {
      expect(tabelaHomensLivres.consultar(25), 'Agricultor');
      expect(tabelaHomensLivres.consultar(26), 'Trabalhador Livre');
      expect(tabelaHomensLivres.consultar(79), 'Trabalhador Livre');
      expect(tabelaHomensLivres.consultar(80), 'Soldado');
      expect(tabelaHomensLivres.consultar(99), 'Funcionários da Coroa');
      expect(tabelaHomensLivres.consultar(100), 'Aventureiros de Carreira');
    });
    test('p. 16: Clero 100 Alto Clero; Nobreza 98–99 Alta Nobreza', () {
      expect(tabelaClero.consultar(10), 'Sacerdotes não Ordenados');
      expect(tabelaClero.consultar(100), 'Alto Clero');
      expect(tabelaNobreza.consultar(97), 'Baixa Nobreza (Barão/Baroneza)');
      expect(tabelaNobreza.consultar(98), 'Alta Nobreza (Duque/Duquesa)');
      expect(tabelaNobreza.consultar(100), 'Membro da Família Real');
    });
  });

  group('Rumores, Tabela 2.1 Sussurros e Tabela 2.7 Quadro', () {
    test('p. 19: quatro exemplos de Rumor Tradicional', () {
      expect(
        exemplosRumorTradicional.consultar(3),
        'Um monstro foi visto rondando os esgotos da cidade.',
      );
      expect(chanceRumorFalsoEm1d6, 2);
    });
    test('p. 21: Tabela 2.1 entradas 1 e 12 de cada pista', () {
      expect(sussurroSujeito.consultar(1), 'O conselheiro mais antigo');
      expect(sussurroFaccao.consultar(12), 'A Guilda dos…');
      expect(sussurroAcao.consultar(9), 'Sequestrar herdeiros');
      expect(sussurroAlvo.consultar(12), 'Um Líder Religioso');
      expect(sussurroMotivo.consultar(7), 'Contrabando de…');
      expect(sussurroReviravolta.consultar(7), 'Houve um incêndio inesperado');
      expect(
        sussurroConsequencia.consultar(10),
        'O exército/guarda pode se dividir',
      );
      expect(sussurroFonte.consultar(6), 'Um mendigo “invisível”');
      expect(sussurroOrigem.consultar(12), 'Um banquete envenenado');
    });
    test('pp. 32–33: Tabela 2.7 colunas e entradas', () {
      expect(colunaQuadroAnuncios.consultar(4), 'Procura-se');
      expect(tabelaQuadroAnuncios[1]!.consultar(19), 'Compro ouro!');
      expect(
        tabelaQuadroAnuncios[2]!.consultar(18),
        'Precisa-se de aventureiros para caçar trolls',
      );
      expect(
        tabelaQuadroAnuncios[3]!.consultar(11),
        'Execução pública anunciada para amanhã',
      );
      expect(
        tabelaQuadroAnuncios[4]!.consultar(10),
        'Pirata famoso com grande recompensa. 5.000 PO',
      );
    });
  });

  group('Tabela 2.16 Gerando Construções Abandonadas, p. 57', () {
    test('p. 57: entradas por coluna', () {
      expect(
        construcaoOcupantes.consultar(5),
        '2d4 bandidos escondidos no prédio',
      );
      expect(construcaoAndares.consultar(6), 'Três andares mais um subsolo');
      expect(construcaoAntesDoAbandono.consultar(1), 'Cortiço de residências');
      expect(construcaoAntesDoAbandono.consultar(4), 'Residência');
      expect(construcaoEstadoGeral.consultar(4), startsWith('Regular:'));
      expect(construcaoCoisasEncontradas.consultar(6), jogueCoisasEspeciais);
      expect(
        construcaoCoisasEspeciais.consultar(6),
        startsWith('O estoque secreto de contrabandistas'),
      );
    });
  });

  group('Galerias & Esgotos e Telhados, pp. 48–55', () {
    test('p. 48: telhados por Status', () {
      expect(
        tabelaTelhadosPorStatus[1]!.consultar(4),
        'Telhado de Junco/Palha',
      );
      expect(tabelaTelhadosPorStatus[2]!.consultar(6), 'Terraço de Pedra');
      expect(
        tabelaTelhadosPorStatus[3]!.consultar(4),
        'Telhado de Ardósia/Pedra',
      );
      expect(tabelaTelhadosPorStatus[4]!.consultar(5), 'Telhado de Cerâmica');
      expect(
        tabelaTelhadosPorStatus[5]!.consultar(2),
        'Telhado de Ardósia/Pedra',
      );
      for (final t in tabelaTelhadosPorStatus.values) {
        for (final f in t.faixas) {
          expect(descricaoTelhado.containsKey(f.valor), isTrue);
        }
      }
    });
    test('p. 51: Tabela 2.13 2/7/12 Perdido!, 8 Marco, 6 Encontro', () {
      for (final r in [2, 7, 12]) {
        expect(tabelaReconhecimentoGalerias.consultar(r).resultado, 'Perdido!');
      }
      expect(tabelaReconhecimentoGalerias.consultar(3).resultado, 'Evento');
      expect(tabelaReconhecimentoGalerias.consultar(4).resultado, 'Acesso');
      expect(tabelaReconhecimentoGalerias.consultar(5).resultado, 'Achado');
      expect(tabelaReconhecimentoGalerias.consultar(6).resultado, 'Encontro');
      expect(tabelaReconhecimentoGalerias.consultar(8).resultado, 'Marco');
      expect(tabelaReconhecimentoGalerias.consultar(9).resultado, 'Achado');
      expect(tabelaReconhecimentoGalerias.consultar(10).resultado, 'Acesso');
      expect(tabelaReconhecimentoGalerias.consultar(11).resultado, 'Evento');
    });
    test('p. 54: Tabela 2.14 Desdobramento de Galerias', () {
      expect(galeriaMarcos.consultar(9), jogueMarcosEspeciais);
      expect(
        galeriaMarcosEspeciais.consultar(5),
        'Porão de Construção abandonada',
      );
      expect(galeriaCaracteristica.consultar(7), '…trancado com cadeado');
      expect(galeriaEventos.consultar(7).evento, 'Enxurrada!');
      expect(galeriaEventos.consultar(4).evento, 'Acesso Bloqueado com Barras');
      expect(galeriaAchadosSemValor.consultar(10), jogueAchadosUteis);
      expect(galeriaAchadosUteis.consultar(9), jogueAchadosValiosos);
      expect(
        galeriaAchadosValiosos.consultar(8),
        'Item Mágico Qualquer. LB2 Tabela 8.2',
      );
    });
    test('p. 55: Tabela 2.15 Encontros no Esgoto', () {
      expect(encontrosEsgotoIniciante.consultar(10), 'Stirge (2d3)');
      expect(encontrosEsgotoHeroico.consultar(11), 'Otyugh (1d2)');
      expect(encontrosEsgotoAvancado.consultar(5), 'Bandidos (2d20+10)');
      expect(encontrosEsgotoAvancado.consultar(12), 'Elemental da Água');
      expect(ladosPorDificuldadeEsgoto, {
        'Fácil': 6,
        'Mediano': 10,
        'Desafiador': 12,
      });
    });
  });

  group('Eventos Urbanos, pp. 58–67', () {
    test('p. 59: Tabela 3.1 por Status', () {
      expect(tabelaTipoEventoDiurno[5]!.consultar(2), 'Crime');
      expect(tabelaTipoEventoDiurno[4]!.consultar(9), 'Cotidiano');
      expect(tabelaTipoEventoDiurno[3]!.consultar(5), 'Cotidiano');
      expect(tabelaTipoEventoDiurno[2]!.consultar(3), 'Drama');
      expect(tabelaTipoEventoDiurno[2]!.consultar(11), 'Cotidiano');
      expect(tabelaTipoEventoDiurno[1]!.consultar(8), 'Crime');
      for (final t in tabelaTipoEventoDiurno.values) {
        expect(t.consultar(12), 'Estranho');
      }
    });
    test('pp. 60–61: Cotidiano 1 Carregadores, 20 Sinos', () {
      expect(eventosCotidiano.consultar(1).titulo, 'Carregadores');
      expect(eventosCotidiano.consultar(1).reiniciaTrajeto, isTrue);
      expect(eventosCotidiano.consultar(2).reiniciaTrajeto, isFalse);
      expect(eventosCotidiano.consultar(20).titulo, 'Sinos');
    });
    test('pp. 61–62: Pessoas 1 Arnaldus, 20 Odelina', () {
      expect(eventosPessoas.consultar(1).titulo, 'Arnaldus, o Teimoso');
      expect(eventosPessoas.consultar(20).titulo, 'Odelina da Pomba');
    });
    test('pp. 62–64: Drama 1 Desabamento, 20 Inundação', () {
      expect(eventosDrama.consultar(1).titulo, 'Desabamento');
      expect(eventosDrama.consultar(20).titulo, 'Inundação');
    });
    test('pp. 64–65: Crime 9 Vingança, 20 Interceptação', () {
      expect(eventosCrime.consultar(9).titulo, 'Vingança');
      expect(eventosCrime.consultar(20).titulo, 'Interceptação');
    });
    test('pp. 65–66: Estranho 1 Névoa, 20 Lanterna', () {
      expect(eventosEstranho.consultar(1).titulo, 'Névoa');
      expect(eventosEstranho.consultar(20).titulo, 'Lanterna');
    });
    test('pp. 66–67: Noturnos, modificadores e entradas', () {
      expect(modificadorEventoNoturnoPorStatus, {
        5: -10,
        4: -5,
        3: 5,
        2: 10,
        1: 20,
      });
      expect(chanceCrimeNoturnoEm1d6, 4);
      expect(eventosNoturnos.consultar(1).titulo, 'Seita');
      expect(eventosNoturnos.consultar(25).titulo, 'Incêndio');
      expect(eventosNoturnos.consultar(25).reiniciaTrajeto, isTrue);
    });
    test('p. 68: Noturnos 26 a 40', () {
      expect(
        [for (var r = 26; r <= 40; r++) eventosNoturnos.consultar(r).titulo],
        [
          'Corpo',
          'Escravo',
          'Execução',
          'Execução',
          'Morte',
          'Massacre',
          'Mercado',
          'Tributo',
          'Ruína',
          'Fome',
          'Parto',
          'Execução',
          'Restos',
          'Doença',
          'Desespero',
        ],
      );
      expect(eventosNoturnos.consultar(34).reiniciaTrajeto, isTrue);
      expect(eventosNoturnos.consultar(31).texto, endsWith('oito crianças.'));
      expect(eventosNoturnos.consultar(32).texto, contains('[1d4 – 1. ossos'));
    });
  });
}
