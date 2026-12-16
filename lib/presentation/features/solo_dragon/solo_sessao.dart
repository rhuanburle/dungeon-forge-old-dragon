import '../../../services/solo_dragon/solo_dragon_service.dart';

/// Uma linha do diário da aventura.
class EntradaDiario {
  final String titulo;
  final String texto;
  const EntradaDiario(this.titulo, this.texto);
}

/// Estado de uma aventura de Solo Dragon e as ações que o jogador faz nela.
/// A página só desenha; as regras ficam no [SoloDragonService].
class SessaoSolo {
  final SoloDragonService _dados;

  late DungeonSetup masmorra;
  final List<SoloRoom> comodos = [];
  int atual = -1;
  final List<EntradaDiario> diario = [];
  FinalChamberResult? camaraFinal;
  int turnos = 0;

  SoloPartyComposition composicao = SoloPartyComposition.helperGroup;
  final List<SoloHelper> ajudantes = [];
  int danoNoAventureiro = 0;

  SessaoSolo([SoloDragonService? dados])
    : _dados = dados ?? SoloDragonService() {
    novaAventura();
  }

  SoloRoom? get comodoAtual => atual < 0 ? null : comodos[atual];
  RumorBoard get quadro => masmorra.rumorBoard;

  void _anotar(String titulo, String texto) =>
      diario.insert(0, EntradaDiario(titulo, texto));

  void novaAventura() {
    masmorra = _dados.generateDungeonSetupWithRumors();
    comodos.clear();
    atual = -1;
    diario.clear();
    camaraFinal = null;
    turnos = 0;
    danoNoAventureiro = 0;
    _anotar(
      'A entrada',
      '${masmorra.entrance}. Masmorra ${masmorra.type.toLowerCase()}, '
          '2d6: ${masmorra.typeRoll}.',
    );
    final linha = masmorra.entranceEliminatedRow;
    if (linha != null) {
      _anotar(
        'Um rumor cai na entrada',
        '1d6: ${masmorra.entranceEliminationRoll}. A linha ${linha + 1} '
            'do quadro é falsa.',
      );
    }
  }

  OracleResult perguntar(String pergunta) {
    final r = _dados.rollOracle();
    final p = pergunta.trim();
    _anotar(
      'Oráculo',
      p.isEmpty
          ? '1d6: ${r.roll}. ${r.answer}'
          : '$p 1d6: ${r.roll}. ${r.answer}',
    );
    return r;
  }

  SoloRoom avancar() {
    final contexto = SoloDragonService.nextRoomContext(comodoAtual);
    final sala = _dados.generateRoom(contexto);
    comodos.add(sala);
    atual = comodos.length - 1;
    _anotar('Sala ${atual + 1}', resumoDoComodo(sala));
    return sala;
  }

  void voltarPara(int indice) => atual = indice;

  InvestigationResult? investigar() {
    final sala = comodoAtual;
    if (sala == null) return null;
    final feita = _dados.investigateRoom(sala, quadro);
    if (feita == null) return null;
    comodos[atual] = feita;
    final r = feita.investigation!;
    _anotar('Investigação na sala ${atual + 1}', textoInvestigacao(r));
    return r;
  }

  SecretDoorSearchResult? procurarPortaSecreta() {
    final sala = comodoAtual;
    if (sala == null) return null;
    final feita = _dados.searchSecretDoorInRoom(sala);
    if (identical(feita, sala)) return null;
    comodos[atual] = feita;
    final r = feita.secretDoorSearch!;
    _anotar('Porta secreta na sala ${atual + 1}', textoPortaSecreta(r));
    return r;
  }

  FinalChamberResult abrirCamaraFinal() {
    final r = _dados.rollFinalChamber();
    camaraFinal = r;
    _anotar('A Câmara Final', textoCamaraFinal(r));
    return r;
  }

  /// Um turno de exploração. A cada 2 turnos, 1 em 1d6 de encontro
  /// aleatório (LB1 p.71); o monstro sai da coluna Encontros da A5.5.
  String passarTurno() {
    turnos++;
    String texto;
    if (turnos % 2 != 0) {
      texto = 'Nada se move.';
    } else {
      final d6 = _dados.rollD6();
      if (d6 == 1) {
        final rolagem = _dados.rollD6D6();
        final monstro = _dados.getEventTextForRoll(
          rolagem,
          EventColumn.encounter,
        );
        texto = '1d6: 1. Monstro errante, d6+d6: $rolagem. $monstro.';
      } else {
        texto = '1d6: $d6. Nada se move.';
      }
    }
    _anotar('Turno $turnos', texto);
    return texto;
  }

  // Grupo

  bool get podeContratar =>
      composicao == SoloPartyComposition.helperGroup &&
      ajudantes.length < SoloParty.maxHelpers;

  void novoAjudante() {
    if (!podeContratar) return;
    ajudantes.add(
      SoloHelper(
        name: 'Ajudante ${ajudantes.length + 1}',
        hp: 4,
        stance: HelperStance.offensive,
      ),
    );
  }

  void dispensar(int i) => ajudantes.removeAt(i);

  void trocarPostura(int i) {
    final h = ajudantes[i];
    ajudantes[i] = SoloHelper(
      name: h.name,
      hp: h.hp,
      stance: h.stance == HelperStance.offensive
          ? HelperStance.defensive
          : HelperStance.offensive,
    );
  }

  void ferir(int dano) {
    if (dano <= 0) return;
    final r = SoloParty.distributeWounds(dano, ajudantes);
    final antes = List<SoloHelper>.from(ajudantes);
    ajudantes
      ..clear()
      ..addAll(r.helpers);
    danoNoAventureiro += r.adventurerDamage;
    final partes = <String>[];
    for (int i = 0; i < antes.length; i++) {
      final perdeu = antes[i].hp - r.helpers[i].hp;
      if (perdeu > 0) {
        partes.add(
          r.helpers[i].hp == 0
              ? '${antes[i].name} cai'
              : '${antes[i].name} perde $perdeu PV',
        );
      }
    }
    if (r.adventurerDamage > 0) {
      partes.add('o aventureiro sofre ${r.adventurerDamage}');
    }
    _anotar('Ferimentos, $dano de dano', '${partes.join(', ')}.');
  }
}

// Textos compartilhados pela página e pelo documento.

String resumoDoComodo(SoloRoom s) {
  final partes = <String>[s.type];
  if (s.content.isNotEmpty) partes.add(s.content);
  if (s.trap.isNotEmpty && !s.encounterFromTrapText) partes.add(s.trap);
  if (s.hasEncounter) partes.add('Encontro: ${s.encounter}');
  final t = s.treasureResult;
  if (t != null && !t.isEmpty) partes.add('Tesouro: ${t.summary}');
  if (s.secretDoorPossible) partes.add('Talvez uma porta secreta');
  return '${partes.join('. ')}.';
}

String textoInvestigacao(InvestigationResult r) {
  if (!r.found) return '1d6: ${r.testRoll}. Nada aqui.';
  final cela = r.eliminated;
  final base =
      '1d6: ${r.testRoll}. Pista! Coluna 1d6: ${r.columnRoll}, '
      'linha 1d6: ${r.rowRoll}.';
  if (cela == null) return '$base Não resta trecho a descartar.';
  if (r.migrated) {
    return '$base ${r.target!.label} já não valia; cai ${cela.label}, '
        '${r.eliminatedText}.';
  }
  return '$base Cai ${cela.label}, ${r.eliminatedText}.';
}

String textoPortaSecreta(SecretDoorSearchResult r) => r.found
    ? '1d6: ${r.roll}. A parede cede: há uma porta secreta.'
    : '1d6: ${r.roll}. Só pedra fria.';

String textoCamaraFinal(FinalChamberResult r) =>
    'Subtabela A, 1d6: ${r.aRoll}. A masmorra ${r.aText.replaceAll(RegExp(r'\s*\([BCD]\)'), '')}. '
    'Subtabela ${r.subTable}, 1d6: ${r.subRoll}. ${_capitalizar(r.subText)}';

String _capitalizar(String s) {
  if (s.isEmpty) return s;
  final t = s[0].toUpperCase() + s.substring(1);
  return t.endsWith('.') ? t : '$t.';
}

String textoTesouroCheck(TreasureCheck c) {
  final base = '${c.column}, ${c.chanceIn6} em 1d6, saiu ${c.roll}';
  if (!c.success) return '$base. Nada.';
  if (c.amount != null) return '$base. ${c.quantityDice}: ${c.amount}.';
  return '$base. ${c.reward}.';
}

String nomePostura(HelperStance s) =>
    s == HelperStance.offensive ? 'Ofensiva' : 'Defensiva';
