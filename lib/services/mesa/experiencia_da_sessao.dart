// services/mesa/experiencia_da_sessao.dart
//
// XP de uma aventura: monstros derrotados pela Tabela 9.4 (Livro I, p. 150)
// e 1 XP por PO de tesouro trazido em segurança (p. 149).

import '../../models/ficha.dart';
import '../../utils/experiencia.dart';

/// Um tipo de inimigo derrotado, com quantos foram.
class InimigoDerrotado {
  final int quantidade;

  /// Dados de vida (0 = menos de 1 DV) ou, num personagem do Mestre, nível.
  final int dv;
  final int habilidades;

  /// Personagem do Mestre: o nível vale como DV e lançar magias conta como
  /// uma habilidade especial.
  final bool personagemDoMestre;
  final bool conjuraMagias;

  const InimigoDerrotado({
    this.quantidade = 1,
    this.dv = 1,
    this.habilidades = 0,
    this.personagemDoMestre = false,
    this.conjuraMagias = false,
  });

  InimigoDerrotado copiar({
    int? quantidade,
    int? dv,
    int? habilidades,
    bool? personagemDoMestre,
    bool? conjuraMagias,
  }) => InimigoDerrotado(
    quantidade: quantidade ?? this.quantidade,
    dv: dv ?? this.dv,
    habilidades: habilidades ?? this.habilidades,
    personagemDoMestre: personagemDoMestre ?? this.personagemDoMestre,
    conjuraMagias: conjuraMagias ?? this.conjuraMagias,
  );

  /// XP de um só.
  int get xpDeCada => personagemDoMestre
      ? xpDoPersonagem(
          dv < 1 ? 1 : dv,
          conjuraMagias: conjuraMagias,
          habilidades: habilidades,
        )
      : xpDoMonstro(dv, habilidades: habilidades);

  int get xp => xpDeCada * quantidade;

  String get descricao {
    final quem = personagemDoMestre
        ? 'personagem do Mestre de ${dv < 1 ? 1 : dv}º nível'
              '${conjuraMagias ? ' que lança magias' : ''}'
        : 'monstro de ${dv == 0 ? 'menos de 1 DV' : '$dv DV'}';
    final hab = switch (habilidades) {
      0 => '',
      1 => ', 1 habilidade especial',
      _ => ', $habilidades habilidades especiais',
    };
    return '$quantidade × $quem$hab';
  }
}

class XpDaAventura implements Ficha {
  final List<InimigoDerrotado> inimigos;

  /// PO de tesouro trazidas em segurança de volta à civilização.
  final int tesouro;

  /// Quantos personagens dividem o XP.
  final int personagens;

  const XpDaAventura({
    this.inimigos = const [],
    this.tesouro = 0,
    this.personagens = 4,
  });

  int get xpDosInimigos => inimigos.fold(0, (s, i) => s + i.xp);
  int get total => xpDosInimigos + tesouro;
  int get porPersonagem => personagens < 1 ? total : total ~/ personagens;

  @override
  String get titulo => '$total XP';

  @override
  List<MapEntry<String, String>> campos() => [
    for (final i in inimigos)
      MapEntry(
        i.descricao,
        i.quantidade == 1 ? '${i.xp} XP' : '${i.xpDeCada} XP cada, ${i.xp} XP',
      ),
    if (tesouro > 0) MapEntry('Tesouro, 1 XP por PO', '$tesouro XP'),
    MapEntry('Total', '$total XP'),
    if (personagens > 1)
      MapEntry(
        'Dividido igualmente entre $personagens',
        total % personagens == 0
            ? '$porPersonagem XP para cada um'
            : '$porPersonagem XP para cada um (sobram ${total % personagens})',
      ),
  ];
}
