// services/mesa/doencas_e_venenos.dart
//
// Doenças e venenos (Livro II, p. 99 e 100): contágio, jogada de proteção
// e o que cada um faz com a vítima.

import '../../models/ficha.dart';
import '../../utils/dice_roller.dart';

/// Livro I, p. 49: 1d20 igual ou abaixo do valor da JP passa; 1 sempre
/// passa.
class JogadaDeProtecao {
  final int alvo;
  final int dado;
  const JogadaDeProtecao(this.alvo, this.dado);

  bool get sucesso => dado == 1 || dado <= alvo;

  String get rotulo => 'JPC $alvo, 1d20: $dado';
}

String _meio(int n) => n.isEven ? '${n ~/ 2}' : '${n ~/ 2},5';

// ---------------------------------------------------------------------------
// Doenças
// ---------------------------------------------------------------------------

enum Doenca {
  febreDoEsgoto('Febre do esgoto', 'Baixa: JPC evita o contágio', true),
  coleraDoLixo('Cólera do lixo', 'Baixa: JPC evita o contágio', true),
  licantropia('Licantropia', 'Alta: sem jogada de proteção', false),
  podridaoDaMumia('Podridão da múmia', 'Alta: sem jogada de proteção', false);

  final String rotulo;
  final String virulencia;

  /// Passa por mordida, com chance em 1d6 a cada uma.
  final bool porMordida;
  const Doenca(this.rotulo, this.virulencia, this.porMordida);

  /// De onde vem, em poucas palavras.
  String get origem => switch (this) {
    febreDoEsgoto => 'Ratos e ratos gigantes, água suja.',
    coleraDoLixo => 'Bichos e insetos do lixo, sobretudo otyughs.',
    licantropia =>
      'Ataques físicos de um licantropo que tirem metade ou mais dos PV.',
    podridaoDaMumia => 'Contato com uma múmia.',
  };
}

class ContagioDeDoenca implements Ficha {
  final Doenca doenca;

  /// Os 1d6 das mordidas, até a que contagia (febre), ou o único 1d6 com
  /// chance igual ao número de mordidas (cólera).
  final List<int> dadosDasMordidas;
  final int mordidas;
  final JogadaDeProtecao? jpc;
  final bool contagiado;

  /// Dias de doença (febre: 1d6; cólera: 1d4+2) ou o prazo da licantropia
  /// (2d12).
  final int? dias;

  /// Cólera: 2d4 de Constituição perdidos.
  final int? perda;

  /// Febre: 1 em 1d6 de morrer.
  final int? dadoDaMorte;

  const ContagioDeDoenca({
    required this.doenca,
    this.dadosDasMordidas = const [],
    this.mordidas = 0,
    this.jpc,
    required this.contagiado,
    this.dias,
    this.perda,
    this.dadoDaMorte,
  });

  @override
  String get titulo =>
      '${doenca.rotulo}: ${contagiado ? 'contagiado' : 'escapou'}';

  @override
  List<MapEntry<String, String>> campos() {
    final exposto = switch (doenca) {
      Doenca.febreDoEsgoto => dadosDasMordidas.contains(1),
      Doenca.coleraDoLixo => dadosDasMordidas.first <= mordidas,
      _ => true,
    };
    return [
      MapEntry('Virulência', doenca.virulencia),
      if (doenca == Doenca.febreDoEsgoto)
        MapEntry(
          '$mordidas ${mordidas == 1 ? 'mordida' : 'mordidas'}, 1 em 1d6 '
          'cada: ${dadosDasMordidas.join(', ')}',
          exposto ? 'Uma pegou.' : 'Nenhuma pegou.',
        ),
      if (doenca == Doenca.coleraDoLixo)
        MapEntry(
          '$mordidas ${mordidas == 1 ? 'mordida' : 'mordidas'}, '
          '1–${mordidas.clamp(1, 6)} em 1d6: ${dadosDasMordidas.first}',
          exposto ? 'Pegou.' : 'Não pegou.',
        ),
      if (jpc case final j?)
        MapEntry(j.rotulo, j.sucesso ? 'Passa e evita a doença.' : 'Falha.'),
      ...switch (doenca) {
        Doenca.febreDoEsgoto when contagiado => [
          MapEntry('Duração, 1d6', 'Fica com Constituição 1 por $dias dias.'),
          MapEntry(
            'Morte, 1 em 1d6: $dadoDaMorte',
            dadoDaMorte == 1 ? 'Morre da febre.' : 'Sobrevive.',
          ),
        ],
        Doenca.coleraDoLixo when contagiado => [
          MapEntry(
            'Duração, 2d4 e 1d4+2',
            'Perde $perda de Constituição por até $dias dias, com diarreia '
                'forte.',
          ),
        ],
        Doenca.licantropia => [
          MapEntry(
            'Prazo, 2d12: $dias',
            'Humano: vira licantropo do mesmo tipo em $dias dias, com '
                'sintomas depois de ${_meio(dias!)}. Não humano: morre em '
                'até $dias dias.',
          ),
          const MapEntry(
            'Cura',
            'Curar Doenças, ou a morte do licantropo que passou a doença.',
          ),
        ],
        Doenca.podridaoDaMumia => [
          const MapEntry(
            'Efeito',
            'O corpo apodrece. Cura mágica de PV não funciona; a não mágica '
                'rende só 10% do normal.',
          ),
          const MapEntry('Cura', 'Curar Doenças.'),
        ],
        _ => const <MapEntry<String, String>>[],
      },
    ];
  }
}

class GeradorDeDoencas {
  final DiceRoller _dados;
  GeradorDeDoencas([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Rola o contágio de [doenca]. [mordidas] só vale para a febre e a
  /// cólera; [jpc] é o valor da JPC da vítima.
  ContagioDeDoenca contagio(
    Doenca doenca, {
    int mordidas = 1,
    required int jpc,
  }) {
    // Virulência alta: não há jogada de proteção.
    if (doenca == Doenca.licantropia) {
      return ContagioDeDoenca(
        doenca: doenca,
        contagiado: true,
        dias: _dados.rollDice(2, 12),
      );
    }
    if (doenca == Doenca.podridaoDaMumia) {
      return ContagioDeDoenca(doenca: doenca, contagiado: true);
    }
    final dadosDasMordidas = <int>[];
    bool exposto;
    if (doenca == Doenca.febreDoEsgoto) {
      // Não cumulativa: um 1d6 por mordida, até uma pegar.
      exposto = false;
      for (var i = 0; i < mordidas && !exposto; i++) {
        final d = _dados.rollDice(1, 6);
        dadosDasMordidas.add(d);
        exposto = d == 1;
      }
    } else {
      // Cumulativa: cada mordida soma 1 à chance.
      final d = _dados.rollDice(1, 6);
      dadosDasMordidas.add(d);
      exposto = d <= mordidas;
    }
    if (!exposto) {
      return ContagioDeDoenca(
        doenca: doenca,
        dadosDasMordidas: dadosDasMordidas,
        mordidas: mordidas,
        contagiado: false,
      );
    }
    final jp = JogadaDeProtecao(jpc, _dados.rollDice(1, 20));
    if (jp.sucesso) {
      return ContagioDeDoenca(
        doenca: doenca,
        dadosDasMordidas: dadosDasMordidas,
        mordidas: mordidas,
        jpc: jp,
        contagiado: false,
      );
    }
    if (doenca == Doenca.febreDoEsgoto) {
      return ContagioDeDoenca(
        doenca: doenca,
        dadosDasMordidas: dadosDasMordidas,
        mordidas: mordidas,
        jpc: jp,
        contagiado: true,
        dias: _dados.rollDice(1, 6),
        dadoDaMorte: _dados.rollDice(1, 6),
      );
    }
    final perda = _dados.rollDice(2, 4);
    return ContagioDeDoenca(
      doenca: doenca,
      dadosDasMordidas: dadosDasMordidas,
      mordidas: mordidas,
      jpc: jp,
      contagiado: true,
      perda: perda,
      dias: _dados.rollDice(1, 4) + 2,
    );
  }
}

// ---------------------------------------------------------------------------
// Venenos
// ---------------------------------------------------------------------------

enum Veneno {
  mortal('Mortal', null, null),
  deCriatura('Não mortal, de criatura', null, null),
  paralisante('Paralisante (preparado)', 'DES', 'Destreza'),
  sonifero('Sonífero (preparado)', 'INT', 'Inteligência'),
  alucinogeno('Alucinógeno (preparado)', 'SAB', 'Sabedoria'),
  deformante('Deformante (preparado)', 'CAR', 'Carisma');

  final String rotulo;

  /// Atributo que o veneno preparado drena, por sigla e por extenso.
  final String? atributo;
  final String? nomeDoAtributo;
  const Veneno(this.rotulo, this.atributo, this.nomeDoAtributo);

  bool get preparado => atributo != null;

  String get efeito => switch (this) {
    mortal => 'Quem falha na JPC morre.',
    deCriatura => '1d6 de dano por DV da criatura; metade com a JPC.',
    paralisante => 'Paralisa: a vítima cai sem conseguir se mexer.',
    sonifero => 'Sono profundo, como um coma.',
    alucinogeno => 'A vítima perde o contato com o real e vê coisas.',
    deformante => 'Incha e deforma o corpo e o rosto.',
  };
}

class Envenenamento implements Ficha {
  final Veneno veneno;
  final JogadaDeProtecao jpc;
  final int dv;
  final int? dano;
  final bool superdose;

  /// 1–3 em 1d6 de morrer, na superdose.
  final int? dadoDaSuperdose;

  /// Valor do atributo antes de cada turno e os 1d6 de cada turno.
  final int atributo;
  final List<int> perdas;

  const Envenenamento({
    required this.veneno,
    required this.jpc,
    this.dv = 1,
    this.dano,
    this.superdose = false,
    this.dadoDaSuperdose,
    this.atributo = 10,
    this.perdas = const [],
  });

  bool get morreu =>
      !jpc.sucesso &&
      (veneno == Veneno.mortal ||
          (dadoDaSuperdose != null && dadoDaSuperdose! <= 3));

  @override
  String get titulo {
    if (veneno == Veneno.deCriatura) return '$dano de dano';
    if (morreu) return '${veneno.rotulo}: a vítima morre';
    if (jpc.sucesso || veneno == Veneno.mortal) {
      return '${veneno.rotulo}: a vítima resiste';
    }
    final n = perdas.length;
    if (n == 0) return '${veneno.nomeDoAtributo} já estava em 3';
    return '${veneno.nomeDoAtributo} 3 em $n ${n == 1 ? 'turno' : 'turnos'}';
  }

  @override
  List<MapEntry<String, String>> campos() {
    var valor = atributo;
    return [
      MapEntry('Efeito', veneno.efeito),
      MapEntry(
        jpc.rotulo,
        jpc.sucesso
            ? (veneno == Veneno.deCriatura
                  ? 'Passa: metade do dano.'
                  : 'Passa: nenhum efeito.')
            : 'Falha.',
      ),
      if (veneno == Veneno.deCriatura)
        MapEntry(
          '${dv}d6',
          jpc.sucesso ? '$dano de dano (metade).' : '$dano de dano.',
        ),
      if (dadoDaSuperdose case final s?)
        MapEntry(
          'Superdose, morre com 1–3 em 1d6: $s',
          s <= 3 ? 'Morre.' : 'Sobrevive.',
        ),
      for (var i = 0; i < perdas.length; i++)
        MapEntry(
          'Turno ${i + 1}, 1d6: ${perdas[i]}',
          '${veneno.atributo} $valor → ${valor = (valor - perdas[i]).clamp(3, 99)}',
        ),
      if (perdas.isNotEmpty)
        const MapEntry(
          'Antídoto',
          'Um antídoto ou uma magia param a perda a qualquer momento.',
        ),
    ];
  }
}

/// Custo e risco de preparar uma dose (Livro II, p. 100).
class DoseDeVeneno implements Ficha {
  final int dadoDoCusto;
  final bool superdose;
  final int dadoDaManipulacao;

  const DoseDeVeneno(
    this.dadoDoCusto,
    this.dadoDaManipulacao, {
    this.superdose = false,
  });

  int get custo => dadoDoCusto * 10 * (superdose ? 3 : 1);
  bool get seEnvenenou => dadoDaManipulacao <= 2;

  @override
  String get titulo => '${superdose ? 'Superdose' : 'Dose'}: $custo PO';

  @override
  List<MapEntry<String, String>> campos() => [
    MapEntry(
      '2d6 × 10 PO${superdose ? ', vezes 3' : ''}: $dadoDoCusto',
      '$custo PO. Perde a força 24 horas depois de exposta ao ar e à luz.',
    ),
    MapEntry(
      'Quem prepara, 1–2 em 1d6: $dadoDaManipulacao',
      seEnvenenou ? 'Envenena a si mesmo por engano.' : 'Sem acidente.',
    ),
  ];
}

class GeradorDeVenenos {
  final DiceRoller _dados;
  GeradorDeVenenos([DiceRoller? dados]) : _dados = dados ?? DiceRoller();

  /// Rola a JPC da vítima e o efeito. [dv] é o da criatura venenosa;
  /// [atributo], o valor que o veneno preparado drena.
  Envenenamento envenenar(
    Veneno veneno, {
    required int jpc,
    int dv = 1,
    int atributo = 10,
    bool superdose = false,
  }) {
    final jp = JogadaDeProtecao(jpc, _dados.rollDice(1, 20));
    if (veneno == Veneno.deCriatura) {
      final total = _dados.rollDice(dv, 6);
      return Envenenamento(
        veneno: veneno,
        jpc: jp,
        dv: dv,
        dano: jp.sucesso ? total ~/ 2 : total,
      );
    }
    if (jp.sucesso || !veneno.preparado) {
      return Envenenamento(veneno: veneno, jpc: jp);
    }
    int? morte;
    if (superdose) {
      morte = _dados.rollDice(1, 6);
      if (morte <= 3) {
        return Envenenamento(
          veneno: veneno,
          jpc: jp,
          superdose: true,
          dadoDaSuperdose: morte,
        );
      }
    }
    // Um 1d6 por turno até o atributo chegar a 3.
    final perdas = <int>[];
    var valor = atributo;
    while (valor > 3) {
      final p = _dados.rollDice(1, 6);
      perdas.add(p);
      valor -= p;
    }
    return Envenenamento(
      veneno: veneno,
      jpc: jp,
      superdose: superdose,
      dadoDaSuperdose: morte,
      atributo: atributo,
      perdas: perdas,
    );
  }

  DoseDeVeneno preparar({bool superdose = false}) => DoseDeVeneno(
    _dados.rollDice(2, 6),
    _dados.rollDice(1, 6),
    superdose: superdose,
  );
}
