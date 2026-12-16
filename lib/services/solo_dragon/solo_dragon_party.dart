// Personagens no Solo Dragon (LB2 p.157-158).

/// Composições de grupo recomendadas (LB2 p.157-158).
enum SoloPartyComposition {
  /// Ao menos um personagem de cada classe (Clérigo, Guerreiro, Ladrão e
  /// Mago), controlados individualmente.
  fullParty,

  /// Um único aventureiro, da raça e classe desejadas, com até 4 ajudantes.
  helperGroup,
}

extension SoloPartyCompositionText on SoloPartyComposition {
  String get title => switch (this) {
    SoloPartyComposition.fullParty => 'Grupo Completo',
    SoloPartyComposition.helperGroup => 'Grupo de Ajudantes',
  };

  String get description => switch (this) {
    SoloPartyComposition.fullParty =>
      'Ao menos um personagem para cada classe (Clérigo, Guerreiro, Ladrão e '
          'Mago), controlando os 4 individualmente.',
    SoloPartyComposition.helperGroup =>
      'Um único aventureiro da raça e classe desejadas, com até 4 ajudantes. '
          'Ajudantes consomem XP como um personagem extra.',
  };
}

/// Postura de um ajudante, escolhida no início do combate (LB2 p.158).
enum HelperStance { offensive, defensive }

class SoloHelper {
  final String name;
  final int hp;
  final HelperStance stance;

  const SoloHelper({
    required this.name,
    required this.hp,
    required this.stance,
  });

  bool get isActive => hp > 0;

  SoloHelper withHp(int value) =>
      SoloHelper(name: name, hp: value, stance: stance);
}

/// Bônus que os ajudantes concedem ao aventureiro (LB2 p.158): +1 por
/// ajudante ofensivo e +1 na CA por ajudante defensivo. O livro diz "um bônus
/// de +1 ao personagem aventureiro" sem nomear a jogada; aqui ele é tratado
/// como bônus de ataque.
class HelperCombatBonus {
  final int attack;
  final int armorClass;
  const HelperCombatBonus({required this.attack, required this.armorClass});
}

class WoundDistribution {
  final List<SoloHelper> helpers;
  final int adventurerDamage;
  const WoundDistribution({
    required this.helpers,
    required this.adventurerDamage,
  });
}

class SoloParty {
  SoloParty._();

  /// Limite de ajudantes no Grupo de Ajudantes (LB2 p.158).
  static const int maxHelpers = 4;

  /// PV de um ajudante novo. O LB2 não diz; o bloco AJUDANTE do LB1 (p.77)
  /// traz "DV ½ (3pv)".
  static const int helperHp = 3;

  static HelperCombatBonus bonusFor(List<SoloHelper> helpers) {
    final active = helpers.where((h) => h.isActive);
    return HelperCombatBonus(
      attack: active.where((h) => h.stance == HelperStance.offensive).length,
      armorClass: active
          .where((h) => h.stance == HelperStance.defensive)
          .length,
    );
  }

  /// Ferimentos do aventureiro (LB2 p.158): descontados primeiro dos
  /// ajudantes ofensivos, depois dos defensivos e só por fim do aventureiro.
  /// Dentro de cada postura, segue a ordem da lista.
  static WoundDistribution distributeWounds(
    int damage,
    List<SoloHelper> helpers,
  ) {
    var remaining = damage;
    final result = List<SoloHelper>.from(helpers);
    for (final stance in [HelperStance.offensive, HelperStance.defensive]) {
      for (int i = 0; i < result.length && remaining > 0; i++) {
        final h = result[i];
        if (h.stance != stance || !h.isActive) continue;
        final absorbed = remaining < h.hp ? remaining : h.hp;
        result[i] = h.withHp(h.hp - absorbed);
        remaining -= absorbed;
      }
    }
    return WoundDistribution(helpers: result, adventurerDamage: remaining);
  }
}
