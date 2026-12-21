import '../../enums/exploration_enums.dart';
import '../../models/exploration.dart';
import '../../utils/dice_roller.dart';
import 'comum.dart';

/// Guardiões (Tabela A1.1 e seguintes, Guia Ermos p. 76).
class GeradorDeGuardioes {
  GeradorDeGuardioes(this._dados);

  final DiceRoller _dados;

  /// Guardião já garantido pela tabela de origem ("Abandonado com Guardião",
  /// Liderança "Guardião" da 4.35). A A1.1 só escolhe o tipo, então a linha
  /// "Nenhum" não vale aqui: o 1 é rolado de novo (Guia Ermos p. 71 e 76).
  String guaranteedGuardianText() {
    var roll = _dados.rollDice(1, 6);
    while (roll == 1) {
      roll = _dados.rollDice(1, 6);
    }
    return generateGuardian(_getGuardianType(roll)).description;
  }

  /// Gera um guardião baseado no tipo
  Guardian generateGuardian(GuardianType type) {
    switch (type) {
      case GuardianType.none:
        return Guardian(
          type: type,
          description: 'Nenhum guardião presente',
          details: 'O local não possui proteção ativa.',
        );
      case GuardianType.traps:
        return _generateTrapGuardian();
      case GuardianType.giants:
        return _generateGiantGuardian();
      case GuardianType.undead:
        return _generateUndeadGuardian();
      case GuardianType.others:
        return _generateOtherGuardian();
      case GuardianType.dragons:
        return _generateDragonGuardian();
    }
  }

  /// Armadilha da A1.1 (Guia Ermos p. 76), com o dano da própria tabela. O
  /// dano fica em notação de dados: é rolado quando a armadilha dispara.
  Guardian _generateTrapGuardian() {
    final trap = _getTrapType(_dados.rollDice(1, 6));
    final damage = _getTrapDamage(trap);
    return Guardian(
      type: GuardianType.traps,
      description: '${trap.description} ($damage)',
      details: 'Dano: $damage\n${_getTrapDetails(trap)}',
    );
  }

  /// Gigante da A1.1.
  Guardian _generateGiantGuardian() {
    final giant = _getGiantType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.giants,
      description: giant.description,
      details: _getGiantDetails(giant),
    );
  }

  /// Morto-vivo da A1.1.
  Guardian _generateUndeadGuardian() {
    final undead = _getUndeadType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.undead,
      description: undead.description,
      details: _getUndeadDetails(undead),
    );
  }

  /// Coluna Outros da A1.1.
  Guardian _generateOtherGuardian() {
    final other = _getOtherGuardianType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.others,
      description: other.description,
      details: _getOtherGuardianDetails(other),
    );
  }

  /// Dragão da A1.1.
  Guardian _generateDragonGuardian() {
    final dragon = _getDragonType(_dados.rollDice(1, 6));
    return Guardian(
      type: GuardianType.dragons,
      description: dragon.description,
      details: _getDragonDetails(dragon),
    );
  }

  /// Obtém o tipo de armadilha baseado na rolagem
  TrapType _getTrapType(int roll) => linhaDaTabela(_trapTypeTable, roll);

  static const _trapTypeTable = <TrapType>[
    TrapType.poisonedDarts,
    TrapType.pitWithStakes,
    TrapType.fallingBlock,
    TrapType.hiddenGuillotine,
    TrapType.acidSpray,
    TrapType.retractableCeiling,
  ];

  /// Dano da A1.1 (Guia Ermos p. 76), na notação do livro.
  String _getTrapDamage(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return '1d6 dardos de 1d4 de dano cada';
      case TrapType.pitWithStakes:
        return '2d6 de dano';
      case TrapType.fallingBlock:
        return '1d10 de dano';
      case TrapType.hiddenGuillotine:
        return '1d8 de dano';
      case TrapType.acidSpray:
        return '1d4 de dano ácido';
      case TrapType.retractableCeiling:
        return 'morte';
    }
  }

  /// Descrição das armadilhas do LB1 (Cap. 9, p. 147).
  String _getTrapDetails(TrapType trap) {
    switch (trap) {
      case TrapType.poisonedDarts:
        return 'Dardos saem das paredes; o veneno faz o que o Mestre '
            'decidir.';
      case TrapType.pitWithStakes:
        return 'O chão se abre sobre estacas afiadas. Com 1-2 em 1d6 não há '
            'estacas: o buraco desce a um nível inferior.';
      case TrapType.fallingBlock:
        return 'Um bloco cai do teto sobre quem passa.';
      case TrapType.hiddenGuillotine:
        return 'Uma lâmina escondida desce de repente.';
      case TrapType.acidSpray:
        return 'Atinge todos até 6 metros da armadilha.';
      case TrapType.retractableCeiling:
        return 'O teto desce até esmagar todos na sala. Um Ladrão precisa '
            'Desarmar Armadilhas, ou todos morrem em até 1d8 turnos.';
    }
  }

  /// Obtém o tipo de gigante baseado na rolagem
  GiantType _getGiantType(int roll) => linhaDaTabela(_giantTypeTable, roll);

  static const _giantTypeTable = <GiantType>[
    GiantType.ettin,
    GiantType.hillGiant,
    GiantType.mountainGiant,
    GiantType.stormGiant,
    GiantType.fireGiant,
    GiantType.iceGiant,
  ];

  /// Obtém os detalhes do gigante
  String _getGiantDetails(GiantType giant) {
    switch (giant) {
      case GiantType.ettin:
        return 'Criatura com duas cabeças, força bruta e resistência.';
      case GiantType.hillGiant:
        return 'Gigante das colinas, usa clavas e pedras como armas.';
      case GiantType.mountainGiant:
        return 'Gigante das montanhas, resistente ao frio e à altitude.';
      case GiantType.stormGiant:
        return 'Gigante das tempestades, controla raios e trovões.';
      case GiantType.fireGiant:
        return 'Gigante do fogo, imune ao calor e usa armas flamejantes.';
      case GiantType.iceGiant:
        return 'Gigante do gelo, imune ao frio e usa armas congelantes.';
    }
  }

  /// Obtém o tipo de morto-vivo baseado na rolagem
  UndeadType _getUndeadType(int roll) => linhaDaTabela(_undeadTypeTable, roll);

  static const _undeadTypeTable = <UndeadType>[
    UndeadType.specter,
    UndeadType.ghost,
    UndeadType.banshee,
    UndeadType.mummy,
    UndeadType.vampire,
    UndeadType.lich,
  ];

  /// Obtém os detalhes do morto-vivo
  String _getUndeadDetails(UndeadType undead) {
    switch (undead) {
      case UndeadType.specter:
        return 'Espírito incorpóreo que pode atravessar paredes e drenar vida.';
      case UndeadType.ghost:
        return 'Alma atormentada que assombra o local de sua morte.';
      case UndeadType.banshee:
        return 'Espírito feminino que grita e causa terror.';
      case UndeadType.mummy:
        return 'Cadáver preservado com poderes mágicos.';
      case UndeadType.vampire:
        return 'Morto-vivo que se alimenta de sangue e tem poderes sobrenaturais.';
      case UndeadType.lich:
        return 'Mago morto-vivo que mantém seus poderes mágicos.';
    }
  }

  /// Obtém o tipo de outro guardião baseado na rolagem
  OtherGuardianType _getOtherGuardianType(int roll) =>
      linhaDaTabela(_otherGuardianTypeTable, roll);

  static const _otherGuardianTypeTable = <OtherGuardianType>[
    OtherGuardianType.cerberus,
    OtherGuardianType.sphinx,
    OtherGuardianType.efreeti,
    OtherGuardianType.ironGolem,
    OtherGuardianType.blackPudding,
    OtherGuardianType.shoggoth,
  ];

  /// Obtém os detalhes do outro guardião
  String _getOtherGuardianDetails(OtherGuardianType other) {
    switch (other) {
      case OtherGuardianType.cerberus:
        return 'Cão de três cabeças que guarda portais e entradas.';
      case OtherGuardianType.sphinx:
        return 'Criatura mística que propõe enigmas e desafios.';
      case OtherGuardianType.efreeti:
        return 'Gênio do fogo com poderes mágicos poderosos.';
      case OtherGuardianType.ironGolem:
        return 'Construto de ferro imune à magia e muito resistente.';
      case OtherGuardianType.blackPudding:
        return 'Massa viscosa que dissolve metal e carne.';
      case OtherGuardianType.shoggoth:
        return 'Criatura amorfa e alienígena de poder incomensurável.';
    }
  }

  /// Obtém o tipo de dragão baseado na rolagem
  DragonType _getDragonType(int roll) => linhaDaTabela(_dragonTypeTable, roll);

  static const _dragonTypeTable = <DragonType>[
    DragonType.blueDragon,
    DragonType.whiteDragon,
    DragonType.goldDragon,
    DragonType.blackDragon,
    DragonType.greenDragon,
    DragonType.redDragon,
  ];

  /// Obtém os detalhes do dragão
  String _getDragonDetails(DragonType dragon) {
    switch (dragon) {
      case DragonType.blueDragon:
        return 'Dragão azul que respira eletricidade e habita desertos.';
      case DragonType.whiteDragon:
        return 'Dragão branco que respira gelo e habita regiões frias.';
      case DragonType.goldDragon:
        return 'Dragão dourado, o mais sábio e poderoso dos dragões metálicos.';
      case DragonType.blackDragon:
        return 'Dragão negro que respira ácido e habita pântanos.';
      case DragonType.greenDragon:
        return 'Dragão verde que respira gás venenoso e habita florestas.';
      case DragonType.redDragon:
        return 'Dragão vermelho que respira fogo e é o mais agressivo.';
    }
  }

  /// Gera um guardião aleatório
  Guardian generateRandomGuardian() {
    final roll = _dados.rollDice(1, 6);
    final type = _getGuardianType(roll);
    return generateGuardian(type);
  }

  /// Obtém o tipo de guardião baseado na rolagem
  GuardianType _getGuardianType(int roll) =>
      linhaDaTabela(_guardianTypeTable, roll);

  static const _guardianTypeTable = <GuardianType>[
    GuardianType.none,
    GuardianType.traps,
    GuardianType.giants,
    GuardianType.undead,
    GuardianType.others,
    GuardianType.dragons,
  ];
}
