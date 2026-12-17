import 'package:dungeon_forge/services/urban/urban_service.dart';
import 'package:dungeon_forge/tables/urban/evento_tables.dart';
import 'package:dungeon_forge/tables/urban/localidade_tables.dart';
import 'package:dungeon_forge/tables/urban/rumor_tables.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:test/test.dart';

import 'dados_fixos.dart';

UrbanService servico(DadosFixos dados) => UrbanService(roller: dados);

/// Erros de concordância que a frase do Sussurro não pode ter.
final _contracaoErrada = RegExp(
  r'\b(da|do|das|dos|de|à|ao|aos|às) (a|o|as|os|A|O|As|Os|Um|Uma)\b'
  r'|\bda (um|uma)\b|\bde (o|a|os|as)\b|\ba (o|a|os|as)\b',
);
final _caixaAlta = RegExp(r'\b[A-ZÀ-Ú]{3,}\b');

void _checarFrase(String f) {
  expect(f, isNot(contains('[')), reason: f);
  expect(f, isNot(contains(']')), reason: f);
  expect(f, isNot(contains('—')), reason: f);
  expect(f, isNot(contains('….')), reason: f);
  expect(f, isNot(contains('pode fazer com que')), reason: f);
  expect(RegExp(r'\bpode\b').allMatches(f).length, lessThan(2), reason: f);
  expect(_contracaoErrada.hasMatch(f), isFalse, reason: f);
  expect(_caixaAlta.hasMatch(f), isFalse, reason: f);
  expect(f, isNot(contains('contra de')), reason: f);
  expect(f, isNot(contains('planeja subornar contra')), reason: f);
}

void main() {
  group('Sussurro em texto corrido (pp. 20–22)', () {
    test('todas as combinações de sujeito, facções, ação e alvo', () {
      for (var a = 1; a <= 12; a++) {
        for (var b = 1; b <= 12; b++) {
          for (var c = 1; c <= 12; c++) {
            // Pistas 1+2 (a,b), 3+4+5 (a,b,c) e o resto girando.
            _checarFrase(fraseSussurro([a, b, a, b, c, c, a, b, c, a]));
            _checarFrase(fraseSussurro([c, a, b, c, a, b, c, a, b, c]));
          }
          _checarFrase(fraseSussurroInicial(a, b));
        }
      }
    });

    test('contrações com o alvo', () {
      expect(
        contrairPreposicao('de', 'o mestre dos ladrões'),
        'do mestre dos ladrões',
      );
      expect(
        contrairPreposicao('de', 'um capitão pirata'),
        'de um capitão pirata',
      );
      expect(
        contrairPreposicao('a', 'os cobradores de impostos'),
        'aos cobradores de impostos',
      );
      expect(
        contrairPreposicao('contra', 'o herdeiro legítimo'),
        'contra o herdeiro legítimo',
      );
      expect(contrairPreposicao('', 'um militar famoso'), 'um militar famoso');
      expect(
        fraseSussurro([2, 3, 10, 2, 11, 1, 1, 5, 1, 3]),
        '“Dizem que o mestre de uma guilda da Guilda dos Mercadores planeja '
        'infiltrar espiões junto aos cobradores de impostos dos estivadores '
        'das docas, por conta de dívidas impagáveis, mas um informante '
        'traiu, o que pode levar ao incêndio de um bairro inteiro. Segundo '
        'um taverneiro que ouviu demais, tudo começou por causa de um navio '
        'afundado.”',
      );
    });

    test('a reviravolta é o que pode levar à consequência (p. 20)', () {
      for (var c = 1; c <= 12; c++) {
        final f = fraseSussurro([1, 1, 1, 1, 1, 1, 1, c, 1, 1]);
        expect(f, matches(RegExp(r', o que pode levar (a|à|ao) ')), reason: f);
        expect(f, isNot(contains('se ninguém agir')), reason: f);
      }
    });

    test('as formas da frase têm 12 entradas por pista', () {
      for (final l in [
        sussurroSujeitoNaFrase,
        sussurroFaccaoComDe,
        sussurroAlvoNaFrase,
        sussurroMotivoNaFrase,
        sussurroReviravoltaNaFrase,
        sussurroConsequenciaNaFrase,
        sussurroFonteNaFrase,
        sussurroOrigemNaFrase,
      ]) {
        expect(l, hasLength(12));
      }
      expect(sussurroAcaoNaFrase, hasLength(12));
    });

    test('facção com "…" pede para o Mestre completar', () {
      final s = servico(
        DadosFixos([1, 4, 1, 1, 12, 7, 1, 1, 1, 1]),
      ).gerarSussurro();
      expect(s.lacunas, [
        'Pista 2, facção: culto secreto de quem?',
        'Pista 5, facção: guilda de qual ofício?',
        'Pista 6, motivo: contrabando de quê?',
      ]);
      expect(
        s.campos().map((c) => c.key),
        contains('Complete com nomes da sua cidade'),
      );
    });
  });

  group('Gotejamento: dado fora da folha e Especialidade (pp. 88–93)', () {
    test('p. 88: dado fora é eliminado; empate de paridade sem muralha', () {
      // Fora o dado 7 (1): ficam 6, 6, 5, 3, 3, 3 → 2 pares e 4 ímpares.
      final c = UrbanService().montarCidade([
        6,
        6,
        5,
        3,
        3,
        3,
        1,
      ], dadoForaDaFolha: 7);
      expect(c.distritos.where((d) => d.dado != null), hasLength(6));
      expect(c.distritos.map((d) => d.numero), isNot(contains(7)));
      expect(c.portoes, 4); // menor na folha (3) + 1
      expect(c.habitantes, 100000); // (3+3+3)+1 × 10.000
      expect(c.notas.first, contains('caiu fora da folha'));
      final empate = UrbanService().montarCidade([
        2,
        4,
        6,
        1,
        3,
        5,
        5,
      ], dadoForaDaFolha: 7);
      expect(empate.pares, 3);
      expect(empate.impares, 3);
      expect(empate.muralhas, 'Não há uma muralha na cidade.');
    });

    test('p. 92: dado diferente fora ainda decide a Economia', () {
      final c = UrbanService().montarCidade([
        1,
        5,
        5,
        4,
        4,
        3,
        2,
      ], dadoForaDaFolha: 1);
      expect(c.atividade, 'Agrícola');
      expect(c.distritos.any((d) => d.dadoDiferente), isFalse);
      expect(c.notas.first, contains('dado diferente'));
    });

    test('p. 92: Especialidade é o maior número que se repete', () {
      final c = UrbanService().montarCidade([2, 1, 1, 1, 6, 6, 3]);
      expect(c.resultadoMaisRepetido, 1); // alinhamento: o que mais repete
      expect(c.resultadoEspecialidade, 6);
      expect(c.especialidade, 'Joalheria e ourivesaria');
      expect(c.alinhamento, 'Caótico');
    });

    test('sem repetição (só com dado fora): usa o maior e avisa', () {
      final c = UrbanService().montarCidade([
        6,
        1,
        2,
        3,
        4,
        5,
        6,
      ], dadoForaDaFolha: 7);
      expect(c.resultadoEspecialidade, 6);
      expect(c.notas.join(), contains('Nenhum resultado se repete'));
    });

    test('todas as 7d6 com e sem dado fora não falham', () {
      final s = UrbanService();
      for (var n = 0; n < 279936; n += 7) {
        var x = n;
        final d = List<int>.generate(7, (_) {
          final v = x % 6 + 1;
          x ~/= 6;
          return v;
        });
        final c = s.montarCidade(d, dadoForaDaFolha: n % 8 == 0 ? null : n % 8);
        final st = [
          for (final x in c.distritos)
            if (x.dado != null) x.status,
        ];
        expect(st.where((v) => v == 5), hasLength(1));
        expect(st.where((v) => v == 1), hasLength(1));
      }
    });

    test('Domínio: governo pelo tipo de cidade; descrição dos Status', () {
      final cidade = UrbanService().montarCidade([1, 1, 4, 4, 5, 5, 2]);
      expect(cidade.estatutoPolitico, 'Domínio');
      expect(cidade.tipo, 'Cidade');
      expect(cidade.governoTipico, 'Duque ou Duquesa');
      final campos = Map.fromEntries(cidade.campos());
      expect(campos['Status 1 – Imundície e Perigo'], contains('gangues'));
      expect(campos['Status 5 – Distrito Nobre'], contains('guarda'));
    });
  });

  group('Textos próprios com o sentido do livro', () {
    test('Status 1: a cidade desistiu, sem regra nova da guarda (p. 11)', () {
      expect(descricaoStatusDistrito[1], isNot(contains('guarda')));
      expect(descricaoStatusDistrito[1], contains('gangues'));
    });

    test('Crime 2, Emboscada: seis bandidos ao todo (p. 64)', () {
      final e = eventosCrime.consultar(2);
      expect(e.titulo, 'Emboscada');
      expect(e.texto, contains('seis bandidos'));
      expect(e.texto, contains('Um deles é um bandido campeão'));
    });

    test('Quadro 1.15: troca armas usadas por mantimentos (p. 32)', () {
      expect(
        tabelaQuadroAnuncios[1]!.consultar(15),
        'Troco armas usadas por mantimentos',
      );
    });
  });

  group('Galerias: nível da água (pp. 49–54)', () {
    test('Evento 1 sobe a água; Cintura gasta 2 turnos', () {
      final g = servico(
        DadosFixos([3, 1]),
      ).gerarGaleria(nivelDaAgua: NivelDaAgua.cintura);
      expect(g.nivelDaAguaDepois, NivelDaAgua.pescoco);
      expect(g.turnos, 2);
      final campos = Map.fromEntries(g.campos());
      expect(campos['Nível da água'], 'Cintura para Pescoço');
      expect(campos['Reconhecimento, 2d6: 3'], 'Evento');
    });

    test('Evento 9 desce; no Seco fica Seco', () {
      final g = servico(
        DadosFixos([11, 9]),
      ).gerarGaleria(nivelDaAgua: NivelDaAgua.seco);
      expect(g.nivelDaAguaDepois, NivelDaAgua.seco);
    });

    test('p. 50: subir do Pescoço vira Enxurrada, termina num marco seco', () {
      final d = DadosFixos([3, 2, 2, 1]);
      final g = servico(d).gerarGaleria(nivelDaAgua: NivelDaAgua.pescoco);
      expect(d.pedidos, ['2d6', '1d10', '1d2', '1d10']);
      expect(g.enxurrada!.turnos, 2);
      expect(g.enxurrada!.marco.descricao, 'Entroncamento de Túneis');
      expect(g.nivelDaAguaDepois, NivelDaAgua.seco);
      expect(g.turnos, 4);
    });

    test('Evento 7 Enxurrada! sempre resolve a enxurrada', () {
      final g = servico(
        DadosFixos([3, 7, 1, 3, 5]),
      ).gerarGaleria(nivelDaAgua: NivelDaAgua.tibia);
      expect(g.enxurrada!.marco.descricao, 'Poço repleto de lixo e lodo seco');
      expect(g.nivelDaAguaDepois, NivelDaAgua.seco);
    });

    test('texto já resolvido não manda "ver abaixo" nem "jogar"', () {
      for (var seed = 0; seed < 300; seed++) {
        final s = UrbanService(roller: DiceRoller.withSeed(seed));
        final g = s.gerarGaleria(
          nivelDaAgua: NivelDaAgua.values[seed % 5],
          nivel: NivelDoGrupo.values[seed % 3],
        );
        for (final c in g.campos()) {
          expect(c.value, isNot(contains('abaixo')), reason: c.value);
          expect(c.value, isNot(startsWith('Jogue')), reason: c.value);
          expect(c.key, isNot(contains(') (')), reason: c.key);
        }
      }
    });

    test('marco feminino concorda com a característica', () {
      final g = servico(DadosFixos([8, 10, 4, 3])).gerarGaleria();
      expect(g.marcoCompleto, 'Ruínas Ancestrais finamente decoradas');
    });
  });

  group('Rótulos da interface', () {
    test('Quadro: "Anúncios úteis, 1d4+1" e colunas em caixa de frase', () {
      final q = servico(
        DadosFixos([2, 1, 3, 2, 5, 3, 7]),
      ).gerarQuadroDeAnuncios();
      final campos = q.campos();
      expect(campos.first.key, 'Anúncios úteis, 1d4+1');
      expect(campos.first.value, '3');
      expect(campos[1].key, 'Serviços oferecidos, 1d20: 3');
    });

    test('Evento sem número repetido e sem "Reinicie: Não"', () {
      final e = servico(
        DadosFixos([7, 2, 1]),
      ).gerarEncontro(status: StatusDistrito.status3);
      final campos = Map.fromEntries(e.campos());
      expect(campos['Evento, 1d20: 2'], startsWith('Padeiro: o padeiro'));
      expect(campos.keys, isNot(contains('Trajeto')));
    });

    test('variação no começo de frase ganha maiúscula', () {
      final e = servico(
        DadosFixos([7, 12, 2]),
      ).gerarEncontro(status: StatusDistrito.status3);
      expect(e.texto, contains('fumaça. Sopa derramada se espalha'));
      expect(e.variacoes.single.escolha, 'sopa derramada');
    });

    test('nenhum rótulo com parênteses duplos', () {
      for (var seed = 0; seed < 100; seed++) {
        final s = UrbanService(roller: DiceRoller.withSeed(seed));
        final rs = <ResultadoUrbano>[
          s.gerarLocalidade(tipo: TipoLocalidade.cidade),
          s.gerarLocalidade(),
          s.gerarNpc(),
          s.gerarSussurro(),
          s.gerarQuadroDeAnuncios(),
          s.gerarConstrucao(status: StatusDistrito.status1, procurar: true),
          s.gerarEncontro(status: StatusDistrito.status2, testarChance: true),
          s.gerarGaleria(),
          s.gerarTelhado(status: StatusDistrito.status4),
        ];
        for (final r in rs) {
          for (final c in r.campos()) {
            expect(c.key, isNot(contains(') (')), reason: c.key);
            expect(c.key, isNot(matches(RegExp(r'\(\d+d\d+'))), reason: c.key);
          }
        }
      }
    });
  });
}
