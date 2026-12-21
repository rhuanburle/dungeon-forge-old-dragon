import '../../../data/monstros_lb3.dart';
import '../../../services/relogio_turnos.dart';
import '../../../services/solo_dragon/solo_dragon_json.dart';
import '../../../services/solo_dragon/solo_dragon_service.dart';
import '../../../utils/texto.dart';

/// Uma linha do diário da aventura.
class EntradaDiario {
  final String titulo;
  final String texto;
  const EntradaDiario(this.titulo, this.texto);
}

/// Estado de uma aventura de Solo Dragon e as ações que o jogador faz nela.
/// A página só desenha; as regras ficam no [SoloDragonService].
///
/// Ciclo: entrar, seguir de cômodo em cômodo (câmaras são investigadas ao
/// entrar, LB2 p.166) até sobrar um trecho por coluna nos rumores; então a
/// Câmara Final (p.167) e a aventura termina.
class SessaoSolo {
  final SoloDragonService _dados;

  late DungeonSetup masmorra;
  final List<SoloRoom> comodos = [];
  int atual = -1;
  final List<EntradaDiario> diario = [];
  FinalChamberResult? camaraFinal;

  /// Turnos, luz, barulho e descanso (LB1 p.70-73).
  RelogioTurnos relogio = RelogioTurnos();
  int get turnos => relogio.turno;

  /// O relógio e o tamanho do diário antes de cada mudança do relógio.
  final _desfazer = PilhaDesfazer<(RelogioTurnos, int)>();
  bool get podeDesfazer => !_desfazer.vazia && !terminada;

  SoloPartyComposition composicao = SoloPartyComposition.helperGroup;
  final List<SoloHelper> ajudantes = [];
  int danoNoAventureiro = 0;

  SessaoSolo([SoloDragonService? dados])
    : _dados = dados ?? SoloDragonService() {
    novaAventura();
  }

  SoloRoom? get comodoAtual => atual < 0 ? null : comodos[atual];
  RumorBoard get quadro => masmorra.rumorBoard;

  /// Sobrou um trecho por coluna: o próximo passo é a Câmara Final.
  bool get misterioDesvendado => quadro.isFinalMysteryRevealed;

  /// A Câmara Final já foi aberta: não há mais cômodos a explorar.
  bool get terminada => camaraFinal != null;

  bool get podeSeguir => !misterioDesvendado && !terminada;
  bool get podeAbrirCamaraFinal => misterioDesvendado && !terminada;
  bool get podePassarTurno => comodoAtual != null && !terminada;

  void _anotar(String titulo, String texto) =>
      diario.insert(0, EntradaDiario(titulo, texto));

  /// Conta as aventuras desta sessão; os painéis usam para se limpar.
  int aventura = 0;

  void novaAventura() {
    aventura++;
    masmorra = _dados.generateDungeonSetupWithRumors();
    comodos.clear();
    atual = -1;
    diario.clear();
    camaraFinal = null;
    relogio = RelogioTurnos();
    _desfazer.limpar();
    danoNoAventureiro = 0;
    // O grupo segue para a próxima masmorra: quem caiu fica para trás e
    // os demais voltam inteiros.
    final vivos = [
      for (final h in ajudantes)
        if (h.isActive) h.withHp(SoloParty.helperHp),
    ];
    ajudantes
      ..clear()
      ..addAll(vivos);
    _anotar('A entrada', textoEntrada(masmorra));
    final linha = masmorra.entranceEliminatedRow;
    if (linha != null) {
      _anotar(
        'Um rumor cai na entrada',
        '1d6: ${masmorra.entranceEliminationRoll}. A linha ${linha + 1} '
            'do quadro é falsa.',
      );
    }
  }

  /// A aventura inteira em JSON, para continuar depois de recarregar.
  Map<String, dynamic> toJson() => {
    'masmorra': dungeonSetupParaJson(masmorra),
    'comodos': [for (final c in comodos) soloRoomParaJson(c)],
    'atual': atual,
    'diario': [
      for (final e in diario) {'titulo': e.titulo, 'texto': e.texto},
    ],
    'camaraFinal': camaraFinal == null
        ? null
        : camaraFinalParaJson(camaraFinal!),
    'relogio': relogio.toJson(),
    'composicao': composicao.name,
    'ajudantes': [for (final a in ajudantes) ajudanteParaJson(a)],
    'danoNoAventureiro': danoNoAventureiro,
  };

  /// Volta à aventura guardada em [json]. Se algo não der para ler, nada
  /// muda e devolve falso.
  bool restaurar(Map<String, dynamic> json) {
    try {
      Map<String, dynamic> mapa(Object? o) =>
          Map<String, dynamic>.from(o as Map);
      final novaMasmorra = dungeonSetupDeJson(mapa(json['masmorra']));
      final novosComodos = [
        for (final c in json['comodos'] as List) soloRoomDeJson(mapa(c)),
      ];
      final novoAtual = json['atual'] as int;
      if (novoAtual >= novosComodos.length) return false;
      final novoDiario = [
        for (final o in json['diario'] as List)
          EntradaDiario(
            mapa(o)['titulo'] as String,
            mapa(o)['texto'] as String,
          ),
      ];
      final final_ = json['camaraFinal'];
      final novaCamara = final_ == null
          ? null
          : camaraFinalDeJson(mapa(final_));
      final novosAjudantes = [
        for (final a in json['ajudantes'] as List) ajudanteDeJson(mapa(a)),
      ];
      final novaComposicao = composicaoDeJson(json['composicao']);
      // Sessões gravadas antes do relógio só tinham a contagem de turnos.
      final novoRelogio = RelogioTurnos.daSessao(
        json['relogio'],
        luzOuBarulho: json['luzOuBarulho'],
      );
      if (json['relogio'] == null) {
        novoRelogio.turno = json['turnos'] as int? ?? 0;
      }
      final dano = json['danoNoAventureiro'] as int;

      aventura++;
      masmorra = novaMasmorra;
      comodos
        ..clear()
        ..addAll(novosComodos);
      atual = novoAtual;
      diario
        ..clear()
        ..addAll(novoDiario);
      camaraFinal = novaCamara;
      relogio = novoRelogio;
      _desfazer.limpar();
      composicao = novaComposicao;
      ajudantes
        ..clear()
        ..addAll(novosAjudantes);
      danoNoAventureiro = dano;
      return true;
    } catch (_) {
      return false;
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

  /// Entra no próximo cômodo. Câmaras pedem o Teste de Investigação ao
  /// entrar (LB2 p.166), então ele é feito aqui e não pode ser pulado.
  /// Com o mistério desvendado ou a aventura encerrada, não faz nada.
  SoloRoom? avancar() {
    if (!podeSeguir) return null;
    final contexto = SoloDragonService.nextRoomContext(comodoAtual);
    final sala = _dados.generateRoom(contexto);
    comodos.add(sala);
    atual = comodos.length - 1;
    _anotar('Sala ${atual + 1}', resumoDoComodo(sala));
    if (sala.isChamber) investigar();
    return comodos[atual];
  }

  void voltarPara(int indice) {
    if (terminada) return;
    atual = indice;
  }

  /// Teste de Investigação na câmara atual, uma vez por câmara e só
  /// enquanto houver mistério.
  InvestigationResult? investigar() {
    final sala = comodoAtual;
    if (sala == null || misterioDesvendado) return null;
    final feita = _dados.investigateRoom(sala, quadro);
    if (feita == null) return null;
    comodos[atual] = feita;
    final r = feita.investigation!;
    _anotar('Investigação na sala ${atual + 1}', textoInvestigacao(r));
    if (misterioDesvendado) {
      _anotar('O mistério se abre', fraseDoMisterio(quadro));
    }
    return r;
  }

  /// Procura a porta secreta sugerida pela célula azul. Um elfo que procura
  /// tem 1-2 em 1d6 (LB1 p.74).
  SecretDoorSearchResult? procurarPortaSecreta({bool elfo = false}) {
    final sala = comodoAtual;
    if (sala == null || terminada) return null;
    final feita = _dados.searchSecretDoorInRoom(sala, chanceIn6: elfo ? 2 : 1);
    if (identical(feita, sala)) return null;
    comodos[atual] = feita;
    final r = feita.secretDoorSearch!;
    _anotar('Porta secreta na sala ${atual + 1}', textoPortaSecreta(r));
    return r;
  }

  /// Rola a Câmara Final (A5.7). Só depois de desvendado o mistério, e uma
  /// vez: a aventura termina aqui.
  FinalChamberResult? abrirCamaraFinal() {
    if (!podeAbrirCamaraFinal) return camaraFinal;
    final r = _dados.rollFinalChamber();
    camaraFinal = r;
    _anotar('A Câmara Final', textoCamaraFinal(r));
    return r;
  }

  void _guardarParaDesfazer() =>
      _desfazer.guardar((relogio.copia(), diario.length));

  /// Volta o relógio e o diário ao que eram antes da última mudança do
  /// relógio (turno, descanso, luz ou barulho).
  void desfazer() {
    if (!podeDesfazer) return;
    final (antes, tamanho) = _desfazer.voltar()!;
    relogio = antes;
    while (diario.length > tamanho) {
      diario.removeAt(0);
    }
  }

  /// Um turno de exploração, ou de descanso com [descanso]. A cada 2
  /// turnos, 1 em 1d6 de encontro aleatório, ou 1-2 com luz acesa ou
  /// barulho alto (LB1 p.72). O LB1 deixa o monstro a cargo do Mestre;
  /// aqui ele sai da coluna Encontros da A5.5. No fim do turno entram a luz
  /// que apaga e o descanso devido (p.70-73).
  String? passarTurno({bool descanso = false}) {
    if (!podePassarTurno) return null;
    _guardarParaDesfazer();
    final t = relogio.passar(descanso: descanso);
    String texto;
    if (!t.teste) {
      texto = 'Nada se move.';
    } else {
      final antes = _dados.rollD6();
      if (t.errante(antes)) {
        final rolagem = _dados.rollD6D6();
        final monstro = _dados.getEventTextForRoll(
          rolagem,
          EventColumn.encounter,
        );
        final ficha = fichaLb3([monstro]);
        final xp = xpLb3([monstro]);
        texto =
            '${t.chance}, saiu $antes. Monstro errante da coluna Encontros, '
            'd6+d6: $rolagem. $monstro.'
            '${ficha == null ? '' : ' Ficha: $ficha.'}'
            '${xp == null ? '' : ' XP: $xp.'}';
      } else {
        texto = '${t.chance}, saiu $antes. Nada se move.';
      }
    }
    if (t.avisos.isNotEmpty) texto = '$texto ${t.avisos.join(' ')}';
    _anotar(t.rotulo, texto);
    return texto;
  }

  /// Acende uma luz do LB1 (p.70).
  void acender(FonteDeLuz fonte) {
    if (!podePassarTurno) return;
    _guardarParaDesfazer();
    relogio.acender(fonte);
    _anotar(
      'Luz',
      'O grupo acende uma ${fonte.minusculo}: ${fonte.turnos} turnos de luz.',
    );
  }

  /// Apaga antes da hora a luz [i].
  void apagar(int i) {
    if (!podePassarTurno || i >= relogio.luzes.length) return;
    _guardarParaDesfazer();
    final luz = relogio.luzes[i];
    relogio.apagar(i);
    _anotar('Luz', '${luz.fonte.comArtigo} é apagada antes da hora.');
  }

  void mudarBarulho(bool v) {
    _guardarParaDesfazer();
    relogio.barulho = v;
  }

  // Grupo

  bool get podeContratar =>
      composicao == SoloPartyComposition.helperGroup &&
      ajudantes.length < SoloParty.maxHelpers;

  void novoAjudante() {
    if (!podeContratar) return;
    final usados = {for (final a in ajudantes) a.name};
    var n = 1;
    while (usados.contains('Ajudante $n')) {
      n++;
    }
    ajudantes.add(
      SoloHelper(
        name: 'Ajudante $n',
        hp: SoloParty.helperHp,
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
    _anotar('Ferimentos, $dano de dano', ajustarTexto('${partes.join(', ')}.'));
  }
}

// Textos compartilhados pela página e pelo documento.

/// Resultado 7 da A5.3: tipo e entrada à escolha do jogador (LB2 p.161).
bool entradaLivre(DungeonSetup m) => m.typeRoll == 7;

String nomeDaEntrada(DungeonSetup m) =>
    entradaLivre(m) ? 'Entrada à sua escolha' : m.entrance;

String tipoDaMasmorra(DungeonSetup m) =>
    entradaLivre(m) ? 'à sua escolha' : m.type.toLowerCase();

String textoEntrada(DungeonSetup m) => entradaLivre(m)
    ? 'Tipo e entrada à sua escolha, 2d6: 7. Decida ou pergunte ao oráculo.'
    : '${m.entrance}. Masmorra ${m.type.toLowerCase()}, 2d6: ${m.typeRoll}.';

/// Frase do mistério (quem criou a masmorra, para quê e o quê), com o
/// trecho que restou em cada coluna.
String fraseDoMisterio(RumorBoard q) {
  final a = semPonto(q.remainingA ?? '');
  final b = semPonto(q.remainingB ?? '').toLowerCase();
  final c = semPonto(q.remainingC ?? '');
  return 'A masmorra foi criada ${porQuem(a)} para $b ${comArtigo(c)}.';
}

/// "por a Arak-Takna" → "pela Arak-Takna"; "por o próprio" → "pelo próprio".
String porQuem(String criador) {
  if (criador.startsWith('a ')) return 'pela ${criador.substring(2)}';
  if (criador.startsWith('o ')) return 'pelo ${criador.substring(2)}';
  return 'por $criador';
}

String comArtigo(String alvo) {
  final artigo = SoloDragonTables.targetArticles[alvo];
  return artigo == null ? alvo : '$artigo $alvo';
}

/// Texto de um trecho do quadro dentro de uma frase.
String trechoNaFrase(RumorCell cela, String texto) {
  final t = semPonto(texto);
  return cela.column == ColumnId.b ? t.toLowerCase() : t;
}

String semPonto(String s) => s.endsWith('.') ? s.substring(0, s.length - 1) : s;

/// O que a armadilha mostra: "Encontro! Jogue na coluna ao lado!" é uma
/// instrução do livro, não uma armadilha.
String textoArmadilha(SoloRoom s) =>
    s.encounterFromTrapText ? 'Nenhuma. Algo vem ao encontro.' : s.trap;

String resumoDoComodo(SoloRoom s) {
  final partes = <String>[s.type];
  if (s.content.isNotEmpty) partes.add(s.content);
  if (s.trap.isNotEmpty && !s.encounterFromTrapText) partes.add(s.trap);
  if (s.hasEncounter) partes.add('Encontro: ${s.encounter}');
  final t = s.treasureResult;
  if (t != null && !t.isEmpty) partes.add('Tesouro: ${t.summary}');
  if (s.secretDoorPossible) partes.add('Talvez uma porta secreta');
  return ajustarTexto('${partes.map(semPonto).join('. ')}.');
}

String textoInvestigacao(InvestigationResult r) {
  if (!r.found) return '1d6: ${r.testRoll}. Nada aqui.';
  final cela = r.eliminated;
  final base =
      '1d6: ${r.testRoll}. Pista! Coluna 1d6: ${r.columnRoll}, '
      'linha 1d6: ${r.rowRoll}.';
  if (cela == null) return '$base Não resta trecho a descartar.';
  final trecho = trechoNaFrase(cela, r.eliminatedText ?? '');
  if (r.migrated) {
    return '$base ${r.target!.label} já não valia; cai ${cela.label}, '
        '$trecho.';
  }
  return '$base Cai ${cela.label}, $trecho.';
}

String textoPortaSecreta(SecretDoorSearchResult r) {
  final chance = r.chanceIn6 == 1 ? '1 em 1d6' : '1-${r.chanceIn6} em 1d6';
  return r.found
      ? '$chance, saiu ${r.roll}. A parede cede: há uma porta secreta.'
      : '$chance, saiu ${r.roll}. Nada se revela.';
}

String textoCamaraFinal(FinalChamberResult r) =>
    'Subtabela A, 1d6: ${r.aRoll}. A masmorra ${resultadoDaMasmorra(r)}. '
    'Subtabela ${r.subTable}, 1d6: ${r.subRoll}. ${_capitalizar(r.subText)}';

/// "não deu nada certo (B)" → "não deu nada certo".
String resultadoDaMasmorra(FinalChamberResult r) =>
    r.aText.replaceAll(RegExp(r'\s*\([BCD]\)'), '');

String _capitalizar(String s) {
  if (s.isEmpty) return s;
  final t = s[0].toUpperCase() + s.substring(1);
  return t.endsWith('.') ? t : '$t.';
}

/// Tipo sorteado na A5.6, como entra numa frase.
String tipoDeTesouro(TreasureResult t) => switch (t.type) {
  'Peças de Ouro + Peças de Prata' => 'peças de ouro e de prata',
  _ => t.type.toLowerCase(),
};

/// Ex.: "2d6: 5, peças de ouro e de prata. 4 PO, 11 PP."
/// O 7 aponta peças de ouro, mas a célula é "-": não há o que rolar.
String textoTesouro(TreasureResult t) {
  final tipo = t.checks.isEmpty ? '' : ', ${tipoDeTesouro(t)}';
  final achado = t.isEmpty ? 'Nada de valor' : t.summary;
  return '2d6: ${t.roll}$tipo. $achado.';
}

String textoTesouroCheck(TreasureCheck c) {
  final base = '${c.column}: ${c.chanceIn6} em 1d6, saiu ${c.roll}';
  if (!c.success) return '$base. Nada.';
  if (c.amount != null) return '$base. ${c.quantityDice}: ${c.reward}.';
  return '$base. ${c.reward}.';
}

String nomePostura(HelperStance s) =>
    s == HelperStance.offensive ? 'Ofensiva' : 'Defensiva';

/// O que cada resposta do oráculo quer dizer (LB2 p.158).
String sentidoDoOraculo(int d6) => switch (d6) {
  1 => 'Não, e a coisa ainda piora.',
  2 => 'Não, sem mais nada.',
  3 => 'Não, mas resta uma saída ou um consolo.',
  4 => 'Sim, mas algo vai custar caro.',
  5 => 'Sim, sem mais nada.',
  _ => 'Sim, e vem algo além do esperado.',
};
