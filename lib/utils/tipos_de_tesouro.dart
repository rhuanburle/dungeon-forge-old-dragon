// utils/tipos_de_tesouro.dart

import '../enums/table_enums.dart';
import 'dice_roller.dart';
import 'formula.dart';
import 'gem_resolver.dart';
import 'magic_item_resolver.dart';
import 'money_format.dart';
import 'valuable_object_resolver.dart';

/// Tipos de tesouro A a V pela Tabela 9.5 – Tesouros (OD2 Livro I,
/// pp. 154-155; o Livro III a republica no final). A a O são tesouros de
/// covil; P a V, tesouros individuais, que cada criatura carrega.
///
/// Cada peça tem uma chance "X em 1d6" (6 = sempre está) e uma quantidade.
/// Se todas as chances falharem, não há tesouro (p. 155).
class TiposDeTesouro {
  TiposDeTesouro._();

  /// As letras da tabela, na ordem.
  static final List<String> letras = _tabela.keys.toList(growable: false);

  /// Coluna Tesouro Rápido: o valor médio, para o Mestre escolher sem
  /// rolar. Nulo em N e O, que só têm poções.
  static String? rapido(String letra) => _tipo(letra).rapido;

  /// Tesouro Rápido de um código inteiro, somado: "B+C" dá "2.050 PO",
  /// "Gx2" dá "28.000 PO". Nulo se algum tipo não tem tesouro rápido em
  /// peças de ouro (N, O e P).
  static String? rapidoDoCodigo(String codigo) {
    var soma = 0;
    for (final t in _ler(codigo)) {
      final r = t.rapido;
      if (r == null || !r.endsWith(' PO')) return null;
      soma += int.parse(r.replaceAll(RegExp(r'\D'), ''));
    }
    return formatMoedas(soma, 'PO');
  }

  /// Rola um código de tesouro como o Livro III escreve, sem parênteses:
  /// "P", "Tx2", "B+C", "L+T", "Ux2, Fx2". O código inteiro é rolado
  /// [vezes] vezes, uma por criatura, e tudo é somado.
  ///
  /// Devolve "Nenhum" quando nada saiu, ou as peças na ordem da tabela:
  /// "3.000 PO + 200 PC + 2 Gemas: … + Itens mágicos: …". Com [livroII],
  /// os itens mágicos saem das Tabelas 8.2 a 8.11 do LB2.
  static String sortear(
    String codigo, {
    int vezes = 1,
    DiceRoller? dice,
    bool livroII = false,
  }) {
    final roller = dice ?? DiceRoller();
    final tipos = _ler(codigo);
    final soma = _Soma(livroII);
    for (var i = 0; i < vezes; i++) {
      for (final t in tipos) {
        soma.rolar(t, roller);
      }
    }
    return soma.texto(roller);
  }

  /// Um equipamento pela Tabela 9.6 (LB1 p. 156): 2d6 no tipo, depois 2d6
  /// na coluna do tipo. Quantidades entre parênteses já vêm roladas.
  static String equipamento(DiceRoller dice) {
    final coluna = switch (dice.rollDice(2, 6)) {
      2 || 3 || 12 => _raros,
      4 || 5 || 10 || 11 => _incomuns,
      _ => _comuns,
    };
    final item = coluna[dice.rollDice(2, 6) - 2];
    return Formula.trocarNoTexto(item, (f) => '${f.rolar(dice)}');
  }

  static _Tipo _tipo(String letra) =>
      _tabela[letra.toUpperCase()] ??
      (throw ArgumentError.value(letra, 'letra', 'fora da Tabela 9.5'));

  static final RegExp _parte = RegExp(r'^([A-Za-z])\s*(?:[x×]\s*(\d+))?$');

  /// "Ux2, Fx2" → [U, U, F, F].
  static List<_Tipo> _ler(String codigo) {
    final partes = codigo.split(RegExp(r'[+,]'));
    final tipos = <_Tipo>[];
    for (final bruta in partes) {
      final m = _parte.firstMatch(bruta.trim());
      final tipo = m == null ? null : _tabela[m[1]!.toUpperCase()];
      if (tipo == null) {
        throw FormatException('Código de tesouro inválido', codigo);
      }
      tipos.addAll(List.filled(int.parse(m![2] ?? '1'), tipo));
    }
    return tipos;
  }

  // Tabela 9.6, linhas 2 a 12 de cada coluna.
  static const List<String> _comuns = [
    'Símbolo Divino',
    'Saco de Dormir',
    'Ração de Viagem (1d4)',
    'Pederneira',
    'Corda de Cânhamo (15m)',
    'Tochas (1d4)',
    'Mochila',
    'Odre',
    'Saco de Estopa',
    'Traje de Exploração',
    'Ferramenta de Ladrão',
  ];
  static const List<String> _incomuns = [
    'Aljava (1d6 flechas)',
    'Martelo',
    'Óleo',
    'Água Benta',
    'Pá ou Picareta',
    'Arpéu',
    'Lamparina',
    'Vela (1d4)',
    'Cravos ou Ganchos (1d4)',
    'Traje de Inverno',
    'Lanterna Furta-Fogo',
  ];
  static const List<String> _raros = [
    'Porta Mapas',
    'Pena e Tinta',
    'Corrente',
    'Algema',
    'Giz',
    'Caixa Pequena',
    'Coberta de Inverno',
    'Espelho',
    'Cadeado',
    'Traje Nobre',
    'Rede',
  ];

  static const _qualquer = MagicItemCategory.any;
  static const _naoArma = MagicItemCategory.anyNotWeapon;
  static const _arma = MagicItemCategory.weapon;
  static const _pocao = MagicItemCategory.potion;
  static const _pergaminho = MagicItemCategory.scroll;

  static const Map<String, _Tipo> _tabela = {
    // Tesouros de covil (p. 154).
    'A': _Tipo('12.000 PO', [
      _Parcela.po(2, '2d6x1000'),
      _Parcela.pp(2, '1d6x1000'),
      _Parcela.pc(1, '1d6x1000'),
      _Parcela.gemas(3, '6d6'),
      _Parcela.objetos(3, '6d6'),
      _Parcela.magicos(2, [('3', _qualquer)]),
    ]),
    'B': _Tipo('1.400 PO', [
      _Parcela.po(1, '1d3x1000'),
      _Parcela.pp(1, '1d6x1000'),
      _Parcela.pc(3, '1d8x1000'),
      _Parcela.gemas(1, '1d6'),
      _Parcela.objetos(1, '1d6'),
      _Parcela.magicos(1, [('1', _arma)]),
    ]),
    'C': _Tipo('650 PO', [
      _Parcela.pp(2, '1d4x1000'),
      _Parcela.pc(2, '1d12x1000'),
      _Parcela.gemas(1, '1d4'),
      _Parcela.objetos(1, '1d4'),
      _Parcela.magicos(1, [('2', _qualquer)]),
    ]),
    'D': _Tipo('3.400 PO', [
      _Parcela.po(3, '1d6x1000'),
      _Parcela.pp(1, '1d12x1000'),
      _Parcela.pc(1, '1d8x1000'),
      _Parcela.gemas(2, '1d8'),
      _Parcela.objetos(2, '1d8'),
      _Parcela.magicos(1, [('2', _qualquer), ('1', _pocao)]),
    ]),
    'E': _Tipo('1.800 PO', [
      _Parcela.po(1, '1d8x1000'),
      _Parcela.pp(2, '1d12x1000'),
      _Parcela.pc(1, '1d10x1000'),
      _Parcela.gemas(1, '1d10'),
      _Parcela.objetos(1, '1d10'),
      _Parcela.magicos(1, [('3', _qualquer), ('1', _pergaminho)]),
    ]),
    'F': _Tipo('4.000 PO', [
      _Parcela.po(2, '1d12x1000'),
      _Parcela.pp(1, '2d10x1000'),
      _Parcela.gemas(1, '2d12'),
      _Parcela.objetos(1, '1d12'),
      _Parcela.magicos(2, [('3', _naoArma), ('1', _pocao), ('1', _pergaminho)]),
    ]),
    'G': _Tipo('14.000 PO', [
      _Parcela.po(3, '10d4x1000'),
      _Parcela.gemas(1, '3d6'),
      _Parcela.objetos(1, '1d10'),
      _Parcela.magicos(2, [('4', _qualquer), ('1', _pergaminho)]),
    ]),
    'H': _Tipo('27.000 PO', [
      _Parcela.po(3, '10d6x1000'),
      _Parcela.pp(3, '1d10x1000'),
      _Parcela.pc(1, '3d8x1000'),
      _Parcela.gemas(3, '1d10'),
      _Parcela.objetos(3, '10d4'),
      _Parcela.magicos(1, [
        ('4', _qualquer),
        ('1', _pocao),
        ('1', _pergaminho),
      ]),
    ]),
    'I': _Tipo('2.800 PO', [
      _Parcela.gemas(3, '2d6'),
      _Parcela.objetos(3, '2d6'),
      _Parcela.magicos(1, [('1', _qualquer)]),
    ]),
    'J': _Tipo('25 PO', [
      _Parcela.pp(1, '1d3x1000'),
      _Parcela.pc(1, '1d4x1000'),
    ]),
    'K': _Tipo('15 PO', [_Parcela.pp(1, '1d2x1000')]),
    'L': _Tipo('200 PO', [_Parcela.gemas(3, '1d4')]),
    'M': _Tipo('40.000 PO', [
      _Parcela.po(5, '8d10x1000'),
      _Parcela.pp(3, '10d6x1000'),
      _Parcela.gemas(3, '5d4'),
      _Parcela.objetos(2, '2d6'),
    ]),
    'N': _Tipo(null, [
      _Parcela.magicos(2, [('2d4', _pocao)]),
    ]),
    'O': _Tipo(null, [
      _Parcela.magicos(3, [('1d4', _pocao)]),
    ]),
    // Tesouros individuais (p. 155).
    'P': _Tipo('1 PP', [_Parcela.pc(6, '3d8')]),
    'Q': _Tipo('1 PO', [_Parcela.pp(6, '3d6')]),
    'R': _Tipo('3 PO', [_Parcela.po(6, '1d6'), _Parcela.equipamentos(2, '1')]),
    'S': _Tipo('5 PO', [_Parcela.po(6, '2d4'), _Parcela.equipamentos(2, '1')]),
    'T': _Tipo('17 PO', [
      _Parcela.po(6, '1d6x5'),
      _Parcela.equipamentos(2, '2'),
    ]),
    'U': _Tipo('90 PO', [
      _Parcela.po(1, '1d10'),
      _Parcela.pp(1, '1d10'),
      _Parcela.pc(1, '1d10'),
      _Parcela.equipamentos(1, '1d4'),
      _Parcela.objetos(1, '1'),
      _Parcela.magicos(1, [('1', _qualquer)]),
    ]),
    'V': _Tipo('175 PO', [
      _Parcela.po(2, '1d10'),
      _Parcela.pp(2, '1d10'),
      _Parcela.equipamentos(1, '1d6'),
      _Parcela.objetos(1, '1d4'),
      _Parcela.magicos(2, [('1', _qualquer)]),
    ]),
  };
}

class _Tipo {
  final String? rapido;
  final List<_Parcela> parcelas;

  const _Tipo(this.rapido, this.parcelas);
}

enum _Peca { po, pp, pc, gemas, objetos, equipamentos, magicos }

/// Uma célula da Tabela 9.5: chance em 1d6 e quantidade.
class _Parcela {
  final _Peca peca;

  /// "X em 1d6"; 6 = sempre está.
  final int chance;
  final String quantidade;

  /// Só nos itens mágicos: quantos e de qual coluna da Tabela A1.1.
  final List<(String, MagicItemCategory)> itens;

  const _Parcela.po(this.chance, this.quantidade)
    : peca = _Peca.po,
      itens = const [];
  const _Parcela.pp(this.chance, this.quantidade)
    : peca = _Peca.pp,
      itens = const [];
  const _Parcela.pc(this.chance, this.quantidade)
    : peca = _Peca.pc,
      itens = const [];
  const _Parcela.gemas(this.chance, this.quantidade)
    : peca = _Peca.gemas,
      itens = const [];
  const _Parcela.objetos(this.chance, this.quantidade)
    : peca = _Peca.objetos,
      itens = const [];
  const _Parcela.equipamentos(this.chance, this.quantidade)
    : peca = _Peca.equipamentos,
      itens = const [];
  const _Parcela.magicos(this.chance, this.itens)
    : peca = _Peca.magicos,
      quantidade = '';
}

/// O que já saiu, somado entre criaturas. Gemas e objetos ficam contados
/// e só são sorteados no fim, numa lista só.
class _Soma {
  final bool livroII;
  _Soma(this.livroII);

  int po = 0, pp = 0, pc = 0, gemas = 0, objetos = 0;
  final equipamentos = <String>[];
  final magicos = <String>[];

  void rolar(_Tipo tipo, DiceRoller dice) {
    for (final p in tipo.parcelas) {
      if (p.chance < 6 && dice.rollDice(1, 6) > p.chance) continue;
      if (p.peca == _Peca.magicos) {
        for (final (qtd, categoria) in p.itens) {
          final n = Formula.parse(qtd).rolar(dice);
          for (var i = 0; i < n; i++) {
            magicos.add(
              MagicItemResolver.resolveCategory(
                categoria,
                dice: dice,
                livroII: livroII,
              ),
            );
          }
        }
        continue;
      }
      final n = Formula.parse(p.quantidade).rolar(dice);
      switch (p.peca) {
        case _Peca.po:
          po += n;
        case _Peca.pp:
          pp += n;
        case _Peca.pc:
          pc += n;
        case _Peca.gemas:
          gemas += n;
        case _Peca.objetos:
          objetos += n;
        case _Peca.equipamentos:
          for (var i = 0; i < n; i++) {
            equipamentos.add(TiposDeTesouro.equipamento(dice));
          }
        case _Peca.magicos:
          break;
      }
    }
  }

  String texto(DiceRoller dice) {
    final partes = [
      if (po > 0) formatMoedas(po, 'PO'),
      if (pp > 0) formatMoedas(pp, 'PP'),
      if (pc > 0) formatMoedas(pc, 'PC'),
      if (gemas > 0)
        '${GemResolver.countLabel(gemas)}: '
            '${GemResolver.resolve(gemas, dice: dice)}',
      if (objetos > 0)
        '${ValuableObjectResolver.countLabel(objetos)}: '
            '${ValuableObjectResolver.resolve(objetos, dice: dice)}',
      if (equipamentos.isNotEmpty) 'Equipamento: ${equipamentos.join(', ')}',
      if (magicos.isNotEmpty)
        '${magicos.length == 1 ? 'Item mágico' : 'Itens mágicos'}: '
            '${magicos.join(', ')}',
    ];
    return partes.isEmpty ? 'Nenhum' : partes.join(' + ');
  }
}
