// Itens mágicos do Livro II, Tabelas 8.2 a 8.11 (LB2 pp. 104–123).

import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:dungeon_forge/utils/itens_magicos_lb2.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scripted_dice.dart';

void main() {
  ItemMagicoLb2 rolar(
    ItemMagicoLb2 Function(DiceRoller) sorteio,
    List<int> valores,
  ) {
    final dados = ScriptedDice(valores);
    final item = sorteio(dados);
    expect(dados.remaining, 0, reason: 'sobrou dado: ${dados.calls}');
    return item;
  }

  Map<String, String> detalhes(ItemMagicoLb2 i) => Map.fromEntries(i.detalhes);

  test('toda tabela cobre 1 a 100, em faixas crescentes', () {
    ItensMagicosLb2.limites.forEach((nome, limites) {
      expect(limites, isNotEmpty, reason: nome);
      for (var i = 1; i < limites.length; i++) {
        expect(limites[i] > limites[i - 1], isTrue, reason: '$nome: $limites');
      }
      expect(limites.first >= 1, isTrue, reason: nome);
      expect(limites.last, 100, reason: nome);
    });
  });

  group('Tabela 8.2, Itens Mágicos (p.104)', () {
    test('coluna Qualquer Item Mágico', () {
      const casos = {
        1: TipoDeItemMagico.espada,
        20: TipoDeItemMagico.espada,
        21: TipoDeItemMagico.outraArma,
        30: TipoDeItemMagico.outraArma,
        31: TipoDeItemMagico.armadura,
        41: TipoDeItemMagico.pocao,
        65: TipoDeItemMagico.pocao,
        66: TipoDeItemMagico.pergaminho,
        86: TipoDeItemMagico.anel,
        91: TipoDeItemMagico.haste,
        95: TipoDeItemMagico.haste,
        96: TipoDeItemMagico.geral,
        100: TipoDeItemMagico.geral,
      };
      casos.forEach(
        (d, tipo) => expect(
          ItensMagicosLb2.tipoNaTabela82(MagicItemCategory.any, d),
          tipo,
          reason: '$d',
        ),
      );
    });

    test('coluna Qualquer Não Arma', () {
      const casos = {
        1: TipoDeItemMagico.armadura,
        14: TipoDeItemMagico.armadura,
        15: TipoDeItemMagico.pocao,
        50: TipoDeItemMagico.pocao,
        51: TipoDeItemMagico.pergaminho,
        85: TipoDeItemMagico.pergaminho,
        86: TipoDeItemMagico.anel,
        91: TipoDeItemMagico.haste,
        96: TipoDeItemMagico.geral,
      };
      casos.forEach(
        (d, tipo) => expect(
          ItensMagicosLb2.tipoNaTabela82(MagicItemCategory.anyNotWeapon, d),
          tipo,
          reason: '$d',
        ),
      );
    });

    test('coluna Apenas Arma', () {
      final c = MagicItemCategory.weapon;
      expect(ItensMagicosLb2.tipoNaTabela82(c, 65), TipoDeItemMagico.espada);
      expect(ItensMagicosLb2.tipoNaTabela82(c, 66), TipoDeItemMagico.outraArma);
      expect(
        ItensMagicosLb2.tipoNaTabela82(c, 100),
        TipoDeItemMagico.outraArma,
      );
    });

    test('poção e pergaminho vão direto às suas tabelas', () {
      expect(
        rolar((d) => ItensMagicosLb2.sortear(MagicItemCategory.potion, d), [
          16,
        ]).nome,
        'Poção de Cura',
      );
      expect(
        rolar((d) => ItensMagicosLb2.sortear(MagicItemCategory.scroll, d), [
          100,
        ]).nome,
        'Mapa do Tesouro (tipo M)',
      );
    });

    test('Qualquer: 1d100 na 8.2 e depois na tabela do tipo', () {
      final item = rolar(
        (d) => ItensMagicosLb2.sortear(MagicItemCategory.any, d),
        [20, 79, 64, 59],
      );
      expect(item.tipo, TipoDeItemMagico.espada);
      expect(item.nome, 'Espada Longa +1');
    });
  });

  group('Tabela 8.3, Espadas Mágicas (p.105)', () {
    test('tipo, bônus e sem talento', () {
      final e = rolar(ItensMagicosLb2.espada, [79, 64, 59]);
      expect(e.nome, 'Espada Longa +1');
      expect(e.detalhes, isEmpty);
      expect(e.texto, 'Espada Longa +1');
    });

    test('talento vai nos detalhes', () {
      final e = rolar(ItensMagicosLb2.espada, [80, 65, 90]);
      expect(e.nome, 'Espada Curta +2');
      expect(detalhes(e), {'Talento': 'Flamejante'});
      expect(e.texto, 'Espada Curta +2 (talento: Flamejante)');
    });

    test('amaldiçoadas: -2 em 01-03 e -1 em 04-10', () {
      expect(
        rolar(ItensMagicosLb2.espada, [94, 3, 1]).nome,
        'Cimitarra -2 Amaldiçoada (Caótica)',
      );
      expect(
        rolar(ItensMagicosLb2.espada, [100, 10, 1]).nome,
        'Montante -1 Amaldiçoado (Caótico)',
      );
      expect(
        rolar(ItensMagicosLb2.espada, [99, 11, 1]).nome,
        'Espada Bastarda +1',
      );
    });

    test('+3, +4 e +5 somam 5, 10 e 20 ao dado do talento', () {
      // 59 sem bônus seria Nenhum Talento.
      expect(detalhes(rolar(ItensMagicosLb2.espada, [1, 85, 59])), {
        'Talento': 'Matadora de orcs',
      });
      expect(detalhes(rolar(ItensMagicosLb2.espada, [1, 95, 59])), {
        'Talento': 'Matadora de usuários de magia',
      });
      expect(detalhes(rolar(ItensMagicosLb2.espada, [1, 100, 79])), {
        'Talento': 'Vorpal',
      });
    });

    test('00 no talento: inteligente, e o dado de novo dá o outro talento', () {
      // O exemplo do livro (p.107): 100 e depois 72, matadora de gigantes.
      final e = rolar(ItensMagicosLb2.espada, [1, 70, 100, 72, 1, 1]);
      expect(e.nome, 'Espada Longa +2');
      expect(detalhes(e)['Talento'], 'Inteligente, Matadora de gigantes');
    });

    test('inteligente sem outro talento', () {
      final e = rolar(ItensMagicosLb2.espada, [1, 70, 100, 30, 1, 1]);
      expect(detalhes(e)['Talento'], 'Inteligente');
    });
  });

  group('Tabela 8.5, Armas Mágicas (pp.109–111)', () {
    test('flechas com quantidade', () {
      final a = rolar(ItensMagicosLb2.arma, [1, 8, 11, 90]);
      expect(a.nome, 'Flecha de Guerra +1');
      expect(detalhes(a), {'Unidades': '14'});
    });

    test('funda com munição', () {
      final a = rolar(ItensMagicosLb2.arma, [8, 6, 75, 1]);
      expect(a.nome, 'Funda +2');
      expect(detalhes(a), {'Munição': '10 unidades'});
    });

    test('amaldiçoada, com o gênero da arma', () {
      expect(
        rolar(ItensMagicosLb2.arma, [4, 3, 1]).nome,
        'Arco Curto -2 Amaldiçoado (Caótico)',
      );
      expect(
        rolar(ItensMagicosLb2.arma, [41, 10, 1]).nome,
        'Maça -1 Amaldiçoada (Caótica)',
      );
    });

    test('91-00 é o talento especial do tipo da arma (p.110)', () {
      final adaga = rolar(ItensMagicosLb2.arma, [10, 74, 91, 4]);
      expect(adaga.nome, 'Adaga +1');
      expect(detalhes(adaga), {'Talento': 'Flamejante'});

      final pique = rolar(ItensMagicosLb2.arma, [96, 11, 100, 3]);
      expect(detalhes(pique), {'Talento': 'Vigilante'});

      final clava = rolar(ItensMagicosLb2.arma, [99, 11, 100, 2]);
      expect(detalhes(clava), {'Talento': 'Curadora'});

      final martelo = rolar(ItensMagicosLb2.arma, [86, 11, 100, 3]);
      expect(detalhes(martelo), {'Talento': 'Voo'});

      final besta = rolar(ItensMagicosLb2.arma, [7, 11, 100, 3]);
      expect(detalhes(besta), {'Talento': 'Penetrante'});

      final lanca = rolar(ItensMagicosLb2.arma, [26, 11, 100, 1]);
      expect(detalhes(lanca), {'Talento': 'Retorno'});
    });

    test('+3 soma 5 ao dado do talento', () {
      final a = rolar(ItensMagicosLb2.arma, [20, 95, 86, 2]);
      expect(a.nome, 'Alabarda +3');
      expect(detalhes(a), {'Talento': 'Defensora'});
    });

    test('machado matador: 1d4 para o inimigo (p.111)', () {
      final a = rolar(ItensMagicosLb2.arma, [51, 80, 95, 4, 3]);
      expect(a.nome, 'Machado +2');
      expect(detalhes(a), {'Talento': 'Matador de gigantes'});
    });

    test('machado de arremesso com Arremesso ganha Retorno (p.111)', () {
      final a = rolar(ItensMagicosLb2.arma, [61, 11, 91, 3]);
      expect(a.nome, 'Machado de Arremesso +1');
      expect(detalhes(a), {'Talento': 'Retorno'});
    });
  });

  group('Tabela 8.6, Armaduras Mágicas (p.112)', () {
    test('tipo, bônus e talento', () {
      final a = rolar(ItensMagicosLb2.armadura, [1, 11, 96]);
      expect(a.nome, 'Escudo +1');
      expect(detalhes(a), {'Talento': 'Curadora'});
      expect(
        rolar(ItensMagicosLb2.armadura, [56, 75, 93]).nome,
        'Cota de Malha +2',
      );
    });

    test('amaldiçoadas', () {
      expect(
        rolar(ItensMagicosLb2.armadura, [86, 4, 1]).nome,
        'Armadura de Placas -1 Amaldiçoada (Caótica)',
      );
      expect(
        rolar(ItensMagicosLb2.armadura, [40, 1, 1]).nome,
        'Escudo -2 Amaldiçoado (Caótico)',
      );
    });

    test('+3 soma 5 ao talento', () {
      final a = rolar(ItensMagicosLb2.armadura, [100, 95, 95]);
      expect(a.nome, 'Armadura Completa +3');
      expect(detalhes(a), {'Talento': 'Projéteis'});
    });
  });

  group('Tabela 8.7, Poções (p.114)', () {
    test('faixas', () {
      const casos = {
        5: 'Poção Amaldiçoada (Caótica)',
        6: 'Poção Placebo (Caótica)',
        15: 'Poção Placebo (Caótica)',
        50: 'Poção de Cura',
        66: 'Poção da Diminuição',
        76: 'Veneno',
        77: 'Antídoto',
        88: 'Poção da Percepção Extrassensorial',
        96: 'Poção de Respirar na Água',
        100: 'Poção do Salto',
      };
      casos.forEach(
        (d, nome) =>
            expect(rolar(ItensMagicosLb2.pocao, [d]).nome, nome, reason: '$d'),
      );
    });

    test('Poção de Controle: 1d6 dá a versão (p.114)', () {
      expect(
        rolar(ItensMagicosLb2.pocao, [51, 3]).nome,
        'Poção de Controle de Animais',
      );
      expect(
        rolar(ItensMagicosLb2.pocao, [64, 5]).nome,
        'Poção de Controle de Plantas',
      );
      expect(
        rolar(ItensMagicosLb2.pocao, [60, 6]).nome,
        'Poção de Controle de Humanos',
      );
    });
  });

  test('Tabela 8.8, Pergaminhos (p.116)', () {
    const casos = {
      15: 'Pergaminho Amaldiçoado (Caótico)',
      16: 'Pergaminho Arcano (1 círculo)',
      50: 'Pergaminho Arcano (9 círculos)',
      65: 'Pergaminho Divino (7 círculos)',
      66: 'Pergaminho de Proteção (Caos)',
      74: 'Pergaminho de Proteção (Licantropos)',
      75: 'Pergaminho de Proteção (Elementais)',
      76: 'Mapa do Tesouro (tipo A)',
      99: 'Mapa do Tesouro (tipo H)',
      100: 'Mapa do Tesouro (tipo M)',
    };
    casos.forEach(
      (d, nome) => expect(
        rolar(ItensMagicosLb2.pergaminho, [d]).nome,
        nome,
        reason: '$d',
      ),
    );
  });

  group('Tabela 8.9, Anéis (p.118)', () {
    test('faixas', () {
      const casos = {
        15: 'Anel Amaldiçoado (Caótico)',
        45: 'Anel de Proteção +1',
        69: 'Anel de Proteção +4',
        73: 'Anel do Controle de Humanos',
        // O livro imprime 88-89 e "91-91": o 90 fica com o anel seguinte.
        90: 'Anel da Anti-Ilusão',
        91: 'Anel da Anti-Ilusão',
        99: 'Anel da Visão de Raio X',
        100: 'Anel do Desejo',
      };
      casos.forEach(
        (d, nome) =>
            expect(rolar(ItensMagicosLb2.anel, [d]).nome, nome, reason: '$d'),
      );
    });

    test('Armazenar Magias: 1d6 magias, 1 em 1d6 divinas (p.118)', () {
      final divino = rolar(ItensMagicosLb2.anel, [88, 4, 1]);
      expect(divino.nome, 'Anel de Armazenar Magias');
      expect(detalhes(divino), {'Magias guardadas': '4 divinas'});
      final arcano = rolar(ItensMagicosLb2.anel, [89, 1, 2]);
      expect(detalhes(arcano), {'Magias guardadas': '1 arcana'});
    });
  });

  group('Tabela 8.10, Hastes Mágicas (p.120)', () {
    test('varinhas com 2d10 cargas, cajados 3d10, bastões 1d10', () {
      final v = rolar(ItensMagicosLb2.haste, [16, 7]);
      expect(v.nome, 'Varinha de Detecção de Inimigos');
      expect(detalhes(v), {'Cargas': '7'});
      expect(v.texto, 'Varinha de Detecção de Inimigos (cargas: 7)');

      expect(detalhes(rolar(ItensMagicosLb2.haste, [89, 30])), {
        'Cargas': '30',
      });
      final bastao = rolar(ItensMagicosLb2.haste, [97, 10]);
      expect(bastao.nome, 'Bastão do Governante');
      expect(detalhes(bastao), {'Cargas': '10'});
    });

    test('cajado da cura e da serpente não têm cargas (p.121)', () {
      expect(rolar(ItensMagicosLb2.haste, [87]).detalhes, isEmpty);
      expect(rolar(ItensMagicosLb2.haste, [92]).nome, 'Cajado da Serpente');
    });

    test('bastão do cancelamento tem uma carga (p.121)', () {
      final b = rolar(ItensMagicosLb2.haste, [100]);
      expect(b.nome, 'Bastão do Cancelamento');
      expect(detalhes(b), {'Cargas': '1'});
    });

    test('amaldiçoada: joga de novo ignorando 01-15 (p.120)', () {
      final v = rolar(ItensMagicosLb2.haste, [1, 5, 52, 9]);
      expect(v.nome, 'Varinha do Medo Amaldiçoada (Caótica)');
      expect(detalhes(v), {'Cargas': '9'});
      expect(
        rolar(ItensMagicosLb2.haste, [15, 95, 20]).nome,
        'Cajado do Controle Amaldiçoado (Caótico)',
      );
    });
  });

  test('Tabela 8.11, Itens Mágicos Gerais (p.123)', () {
    const casos = {
      1: 'Livro dos Grandes Feitos',
      8: 'Bestiário: o Livro dos Monstros',
      41: 'Elmo da Mudança de Alinhamento (Caótico)',
      61: 'Sacola Devoradora (Caótico)',
      85: 'Baralho das Maravilhas (Caótico)',
      92: 'Baralho da Navegação Planar',
      100: 'Tapete Voador',
    };
    casos.forEach(
      (d, nome) =>
          expect(rolar(ItensMagicosLb2.geral, [d]).nome, nome, reason: '$d'),
    );
  });

  test('a ficha traz o tipo, os detalhes e a página', () {
    final v = rolar(ItensMagicosLb2.haste, [16, 7]);
    expect(v.titulo, 'Varinha de Detecção de Inimigos');
    expect(Map.fromEntries(v.campos()), {
      'Tipo': 'Haste mágica',
      'Cargas': '7',
      'Fonte': 'LB2 Tabela 8.10, p.120',
    });
  });

  test('muitas sementes rolam sem erro em todas as colunas', () {
    for (var s = 0; s < 300; s++) {
      final dados = DiceRoller.withSeed(s);
      for (final c in MagicItemCategory.values) {
        expect(ItensMagicosLb2.sortear(c, dados).nome, isNotEmpty);
      }
    }
  });
}
