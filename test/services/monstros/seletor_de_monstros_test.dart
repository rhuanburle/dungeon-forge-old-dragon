// Listas de monstros do LB3 (Apêndice XIV, pp. 220–227) e o seletor por
// DV, habitat e conceito.

import 'package:dungeon_forge/data/listas_lb3.dart';
import 'package:dungeon_forge/data/monstros_lb3.dart';
import 'package:dungeon_forge/services/monstros/seletor_de_monstros.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../utils/scripted_dice.dart';

MonstroDoLb3 _m(String nome) => monstrosDoLb3.firstWhere((m) => m.nome == nome);

Set<String> _nomes(FiltroDeMonstros f) => {
  for (final m in monstrosQueServem(f)) m.nome,
};

void main() {
  group('listas', () {
    final bases = {for (final m in monstrosDoLb3) m.base};

    test('quantos em cada faixa de DV (pp. 220–222)', () {
      expect(
        {for (final e in monstrosPorDv.entries) e.key: e.value.length},
        {
          FaixaDeDv.menosDeUm: 12,
          FaixaDeDv.um: 19,
          FaixaDeDv.dois: 28,
          FaixaDeDv.tres: 21,
          FaixaDeDv.quatro: 25,
          FaixaDeDv.cinco: 19,
          FaixaDeDv.seis: 20,
          FaixaDeDv.sete: 15,
          FaixaDeDv.oito: 17,
          FaixaDeDv.nove: 12,
          FaixaDeDv.dezOuMais: 43,
        },
      );
    });

    test('toda criatura das listas por DV tem página e conceito', () {
      for (final m in monstrosDoLb3) {
        expect(paginasLb3[m.base], isNotNull, reason: m.nome);
        expect(m.conceitos, isNotEmpty, reason: m.nome);
      }
    });

    test('os nomes de habitat e conceito estão nas listas por DV', () {
      for (final lista in [
        ...monstrosPorHabitat.values,
        ...monstrosPorConceito.values,
      ]) {
        for (final nome in lista) {
          expect(bases, contains(nome));
        }
        expect(lista.toSet(), hasLength(lista.length), reason: 'repetido');
      }
      for (final nome in paginasLb3.keys) {
        expect(bases, contains(nome), reason: 'página sem criatura');
      }
    });

    test('nome base tira idade, tamanho e cabeças', () {
      expect(nomeBaseLb3('Dragão Branco Jovem'), 'Dragão Branco');
      expect(nomeBaseLb3('Dragão de Ossos Velho'), 'Dragão de Ossos');
      expect(nomeBaseLb3('Elemental do Ar Menor'), 'Elemental do Ar');
      expect(nomeBaseLb3('Hidra (10 a 12 cabeças)'), 'Hidra');
      expect(nomeBaseLb3('Urso Pardo'), 'Urso Pardo');
    });

    test('páginas batem com o índice das tabelas de encontro', () {
      var conferidas = 0;
      for (final m in monstrosDoLb3) {
        final e = entradaLb3(m.nome);
        if (e == null) continue;
        conferidas++;
        expect(e.pagina, m.pagina, reason: m.nome);
      }
      expect(conferidas, greaterThan(100));
    });

    test('o Espectro está em 6 e 7 DV, uma vez só no índice', () {
      final espectros = monstrosDoLb3.where((m) => m.nome == 'Espectro');
      expect(espectros.single.faixas, [FaixaDeDv.seis, FaixaDeDv.sete]);
    });

    test('exemplos de cada lista', () {
      expect(_m('Dragão Branco Jovem').faixas, [FaixaDeDv.tres]);
      expect(_m('Dragão Branco Jovem').habitats, {
        HabitatLb3.geleiras,
        HabitatLb3.planicies,
      });
      expect(_m('Dragão Branco Jovem').pagina, 48);
      expect(_m('Golem de Gelo').conceitos, {ConceitoLb3.construto});
      expect(_m('Velociraptor').conceitos, {
        ConceitoLb3.animal,
        ConceitoLb3.dinossauros,
      });
      expect(_m('Velociraptor').habitats, isEmpty);
      expect(_m('Hidra (7 cabeças)').habitats, {HabitatLb3.pantanos});
      expect(_m('Licantropo, Homem-Urso').habitats, {
        HabitatLb3.florestas,
        HabitatLb3.geleiras,
      });
      expect(_m('Licantropo, Homem-Urso').pagina, 126);
    });
  });

  group('filtro', () {
    test('DV e conceito', () {
      expect(
        _nomes(
          const FiltroDeMonstros(
            faixa: FaixaDeDv.dezOuMais,
            conceito: ConceitoLb3.gigantes,
          ),
        ),
        {
          'Ciclope',
          'Ettin',
          'Gigante da Colina',
          'Gigante da Montanha',
          'Gigante da Tempestade',
          'Gigante do Fogo',
          'Gigante do Gelo',
        },
      );
    });

    test('habitat junta os de qualquer habitat, se pedir', () {
      const so = FiltroDeMonstros(
        habitat: HabitatLb3.oceanos,
        comOsDeQualquerHabitat: false,
      );
      expect(_nomes(so), {
        'Baleia Assassina',
        'Baleia Cachalote',
        'Tubarão',
        'Criatura Abissal',
        'Polvo Gigante',
        'Povo do Mar',
        'Sahuagin',
      });
      const comQualquer = FiltroDeMonstros(
        habitat: HabitatLb3.oceanos,
        faixa: FaixaDeDv.dois,
      );
      expect(_nomes(comQualquer), {
        'Cavalo de Tração',
        'Cavalo de Montaria',
        'Cavalo de Guerra',
        'Golem de Madeira',
        'Homúnculo',
        'Sahuagin',
        'Sombra',
        'Zumbi',
      });
      expect(comQualquer.descricao, '2 DV, Oceanos (e qualquer habitat)');
    });

    test('lista agrupa por faixa e cita a página', () {
      final l = ListaDeMonstros(
        const FiltroDeMonstros(conceito: ConceitoLb3.gosma),
      );
      expect(l.titulo, '4 monstros');
      final c = Map.fromEntries(l.campos());
      expect(c['3 DV'], 'Limo Cinzento (p. 128)');
      expect(c['4 DV'], 'Cubo Gelatinoso (p. 37)');
      expect(c['5 DV'], 'Gosma Ocre (p. 104)');
      expect(c['10 DV ou mais'], 'Pudim Negro (p. 148)');
    });

    test('nada serve: a lista diz e o sorteio dá nulo', () {
      const f = FiltroDeMonstros(
        faixa: FaixaDeDv.menosDeUm,
        conceito: ConceitoLb3.dragao,
      );
      expect(ListaDeMonstros(f).titulo, 'Nenhum monstro');
      expect(SeletorDeMonstros(ScriptedDice([])).sortear(f), isNull);
    });
  });

  test('sorteio entre os que servem, com o dado que cobre', () {
    // Gosmas: 4, no 1d4. 2 → Cubo Gelatinoso (ordem das faixas).
    final d = ScriptedDice([2]);
    final s = SeletorDeMonstros(
      d,
    ).sortear(const FiltroDeMonstros(conceito: ConceitoLb3.gosma))!;
    expect(s.monstro.nome, 'Cubo Gelatinoso');
    expect(d.calls, ['1d4']);
    final c = Map.fromEntries(s.campos());
    expect(c['Ficha'], 'Livro III, p. 37');
    expect(c['Sorteio'], '2 de 4 (Gosma)');
    // O índice das tabelas de encontro traz quantidade e XP.
    expect(c['Quantidade'], '1 vagando, sem covil');
    expect(c['XP'], '150 cada');
  });
}
