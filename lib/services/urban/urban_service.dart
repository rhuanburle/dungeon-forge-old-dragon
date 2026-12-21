// services/urban/urban_service.dart
//
// Fachada dos geradores do módulo Urbano (OD2 Guia de Campanha Urbana).

import '../../tables/urban/construcao_tables.dart';
import '../../tables/urban/evento_tables.dart';
import '../../tables/urban/galeria_tables.dart';
import '../../tables/urban/localidade_tables.dart';
import '../../tables/urban/npc_tables.dart';
import '../../tables/urban/rumor_tables.dart';
import '../../tables/urban/tabela_urbana.dart';
import '../../utils/dice_roller.dart';
import '../mesa/npc.dart';
import 'dados_urbanos.dart';
import 'urban_enums.dart';
import 'urban_results.dart';

export 'dados_urbanos.dart' show Sorteio, RolagemQuantidade, VariacaoResolvida;
export 'urban_enums.dart';
export 'urban_results.dart';

/// Geradores do Guia de Campanha Urbana.
///
/// Passe um [DiceRoller] (ex.: `DiceRoller.withSeed(1)` ou um dublê que
/// sobrescreve `rollDice`) para obter resultados determinísticos.
class UrbanService {
  final RoladorUrbano _dados;
  final GeradorDeNpc _npc;

  UrbanService({DiceRoller? roller})
    : _dados = RoladorUrbano(roller),
      _npc = GeradorDeNpc(roller);

  // -------------------------------------------------------------------------
  // Localidades
  // -------------------------------------------------------------------------

  /// Gera um grupo urbano. Grupos pequenos usam Dados & Tabelas
  /// (Tabelas 5.2–5.5, pp. 93–95); [TipoLocalidade.cidade] usa o
  /// Gotejamento de Dados (pp. 88–93). [dadoForaDaFolha] (1 a 7) diz qual
  /// dado caiu fora da Ficha de Cidades (p. 88); só vale para a cidade.
  LocalidadeGerada gerarLocalidade({
    TipoLocalidade tipo = TipoLocalidade.pequenaAleatoria,
    int? dadoForaDaFolha,
  }) {
    switch (tipo) {
      case TipoLocalidade.cidade:
        return _gerarCidade(dadoForaDaFolha);
      case TipoLocalidade.pequenaAleatoria:
        final sorteio = _dados.consultar(grupoUrbanoPequeno);
        return _gerarPequena(sorteio.valor, sorteio);
      case TipoLocalidade.assentamento:
        return _gerarPequena('Assentamento');
      case TipoLocalidade.povoado:
        return _gerarPequena('Povoado');
      case TipoLocalidade.aldeia:
        return _gerarPequena('Aldeia');
      case TipoLocalidade.vila:
        return _gerarPequena('Vila');
    }
  }

  static const Map<String, TabelaUrbana<LinhaGrupoPequeno>> _tabelasPequenas = {
    'Assentamento': tabelaAssentamentos,
    'Povoado': tabelaPovoado,
    'Aldeia': tabelaAldeia,
    'Vila': tabelaVila,
  };

  LocalidadePequena _gerarPequena(String tipo, [Sorteio<String>? sorteio]) {
    final tabela = _tabelasPequenas[tipo]!;
    // Cada coluna é jogada separadamente com 1d6.
    Sorteio<T> coluna<T>(String nome, T Function(LinhaGrupoPequeno) campo) {
      final r = _dados.rolar(6);
      return Sorteio<T>(
        tabela: '${tabela.nome} ($nome)',
        pagina: tabela.pagina,
        dado: '1d6',
        resultado: r,
        valor: campo(tabela.consultar(r)),
      );
    }

    final populacao = coluna('População', (l) => l.populacao);
    final partes = populacao.valor.split('+');
    final dadoPopulacao = _dados.rolarNotacao(partes[1]);
    final habitantes = int.parse(partes[0]) + dadoPopulacao;

    final atividade = coluna('Atividade Econômica', (l) => l.atividade);
    final colunaEspecialidade = 'Especialidade ${atividade.valor}';
    final rEspecialidade = _dados.rolar(6);
    final especialidade = tabela
        .consultar(rEspecialidade)
        .especialidadePara(atividade.valor);

    return LocalidadePequena(
      tipo: tipo,
      sorteioTipo: sorteio,
      populacao: populacao,
      dadoPopulacao: dadoPopulacao,
      habitantes: habitantes,
      atividade: atividade,
      especialidade: especialidade == null
          ? null
          : Sorteio(
              tabela: '${tabela.nome} ($colunaEspecialidade)',
              pagina: tabela.pagina,
              dado: '1d6',
              resultado: rEspecialidade,
              valor: especialidade,
            ),
      governo: coluna('Governo/Líder', (l) => l.governo),
      alinhamento: coluna('Alinhamento do Governo', (l) => l.alinhamento),
    );
  }

  CidadeGotejada _gerarCidade(int? dadoFora) {
    final dados = List<int>.generate(7, (_) => _dados.rolar(6));
    return montarCidade(dados, dadoForaDaFolha: dadoFora);
  }

  /// Aplica os passos 4 a 10 do Gotejamento de Dados (pp. 89–93) a 7 dados
  /// já rolados. O primeiro dado é o dado diferente.
  ///
  /// [dadoForaDaFolha] (1 a 7): o dado que caiu fora da Ficha de Cidades.
  /// Ele sai do Gotejamento e não conta mais (p. 88); se
  /// for o dado diferente, seu valor ainda decide a Economia, como se
  /// tivesse sido jogado de novo na mesa (p. 92). Com dois ou mais dados
  /// fora o livro manda jogar tudo de novo, então só um dado pode sair.
  /// Onde cada dado cai na folha só o Mestre vê, por isso é ele quem diz.
  CidadeGotejada montarCidade(List<int> dados, {int? dadoForaDaFolha}) {
    assert(dados.length == 7, 'O Gotejamento usa 7 dados');
    assert(
      dadoForaDaFolha == null || (dadoForaDaFolha >= 1 && dadoForaDaFolha <= 7),
      'Dado fora da folha vai de 1 a 7',
    );
    final notas = <String>[];
    final fora = dadoForaDaFolha == null ? null : dadoForaDaFolha - 1;
    // Posições (0 a 6) dos dados que ficaram na folha.
    final naFolha = [
      for (var i = 0; i < 7; i++)
        if (i != fora) i,
    ];
    final valores = [for (final i in naFolha) dados[i]];
    if (fora != null) {
      notas.add(
        'O dado ${fora + 1} (${dados[fora]}) caiu fora da folha e foi '
        'eliminado do Gotejamento (p. 88)'
        '${fora == 0 ? '; como é o dado diferente, seu valor ainda decide a Economia (p. 92)' : ''}.',
      );
    }

    // Passo 4 — Habitantes.
    final seis = valores.where((d) => d == 6).length;
    final soma = valores.where((d) => d <= 3).fold<int>(0, (a, b) => a + b) + 1;
    final multiplicador = multiplicadorHabitantesPorSeis[seis];
    final int? habitantes = multiplicador == null ? null : soma * multiplicador;
    final calculo = multiplicador == null
        ? '7 resultados 6, coisa de 1 em 280 mil. Não há multiplicador '
              'para isso: o Mestre decide a população.'
        : 'dados 1, 2 e 3 somados + 1 = $soma, vezes '
              '${_milhar(multiplicador)} por ${_seis(seis)}';
    if (seis == 6) {
      notas.add(
        '6 resultados 6: uma catástrofe, como guerra, peste ou invasão, '
        'espalhou os antigos moradores pelo mundo.',
      );
    }

    final String tipo;
    if (habitantes == null) {
      tipo = 'Cidade ou Metrópole';
    } else if (habitantes > 30000) {
      tipo = 'Metrópole';
    } else if (habitantes > 10000) {
      tipo = 'Cidade ou Metrópole';
    } else {
      tipo = 'Cidade';
    }

    // Passos 5–7 — Distritos, Status e Tema.
    final ordem = [...naFolha]..sort((a, b) => dados[b].compareTo(dados[a]));
    final maior = dados[ordem.first];
    final menor = dados[ordem.last];
    final status = <int, int>{};
    var proximo = valores.where((d) => d == maior).length > 1 ? 3 : 4;
    for (var pos = 0; pos < ordem.length; pos++) {
      final i = ordem[pos];
      if (pos == 0) {
        status[i] = 5;
      } else if (pos == ordem.length - 1) {
        status[i] = 1;
      } else if (dados[i] == maior) {
        status[i] = 4;
      } else if (dados[i] == menor) {
        status[i] = 2;
      } else {
        status[i] = proximo < 2 ? 2 : proximo;
        proximo--;
      }
    }
    final distritos = <DistritoGerado>[
      for (final i in naFolha)
        DistritoGerado(
          numero: i + 1,
          dado: dados[i],
          status: status[i]!,
          tema: temaDistritoPorStatus[status[i]] ?? temaDistritoMisto,
          dadoDiferente: i == 0,
        ),
      if (habitantes != null && habitantes > 50000)
        const DistritoGerado(
          numero: 8,
          dado: null,
          status: 2,
          tema: temaDistritoMisto,
        ),
    ];
    final empateNasPontas =
        valores.where((d) => d == maior).length > 1 ||
        valores.where((d) => d == menor).length > 1;
    if (empateNasPontas) {
      notas.add(
        'Empate no maior ou no menor dado: o livro desempata pela soma dos '
        'dados vizinhos na Ficha de Cidades; aqui vale a ordem dos dados.',
      );
    }

    // Passo 8 — Economia. O dado diferente decide a atividade mesmo fora
    // da folha (p. 92).
    final atividade = economiaGotejamento.consultar(dados.first);
    final contagem = <int, int>{};
    for (final d in valores) {
      contagem[d] = (contagem[d] ?? 0) + 1;
    }
    // Especialidade, p. 92: "é dada pelo maior número que se repete entre
    // os resultados ... Em caso de empate, escolha o resultado mais alto".
    // Leitura literal: o maior valor que aparece em dois ou mais dados.
    // Sem nenhum valor repetido (só possível com um dado fora da folha), o
    // livro não define; usa-se o maior resultado.
    final repetidos = [
      for (final e in contagem.entries)
        if (e.value >= 2) e.key,
    ];
    final numeroEspecialidade = repetidos.isEmpty
        ? maior
        : repetidos.reduce((a, b) => a > b ? a : b);
    if (repetidos.isEmpty) {
      notas.add(
        'Nenhum resultado se repete: o livro não diz qual especialidade '
        'usar; foi usado o maior resultado.',
      );
    }
    final especialidade = tabelaEspecialidadeCidade[atividade]!.consultar(
      numeroEspecialidade,
    );
    // Alinhamento e Esgoto, pp. 92–93: o resultado que MAIS se repete;
    // empate, o mais alto.
    final maxRepeticoes = contagem.values.reduce((a, b) => a > b ? a : b);
    final maisRepetido = contagem.entries
        .where((e) => e.value == maxRepeticoes)
        .map((e) => e.key)
        .reduce((a, b) => a > b ? a : b);

    // Passo 9 — Governo.
    final trincas = contagem.values.where((c) => c == 3).length;
    final String estatuto;
    final String combinacao;
    if (trincas >= 2) {
      estatuto = 'Cidade-Estado';
      combinacao = 'duas trincas';
    } else if (contagem.values.any((c) => c >= 5)) {
      estatuto = 'Cidade Livre';
      combinacao = 'uma quina';
    } else if (contagem.values.any((c) => c == 4)) {
      estatuto = 'Burgo';
      combinacao = 'uma quadra';
    } else if (trincas == 1) {
      estatuto = 'Domínio';
      combinacao = 'uma trinca';
    } else if (contagem.values.any((c) => c == 2)) {
      estatuto = 'Domínio';
      combinacao = 'um par';
    } else {
      estatuto = 'Domínio';
      combinacao = 'nenhum par';
    }
    final alinhamento = alinhamentoGotejamento.consultar(maisRepetido);

    // Passo 10 — Infraestrutura. Muralhas pela paridade dos dados na
    // folha (p. 92): empate só acontece com um dado fora da folha.
    final pares = valores.where((d) => d.isEven).length;
    final impares = valores.length - pares;
    final muralhas = pares > impares
        ? 'Sim, há uma muralha.'
        : impares > pares
        ? 'Muralha parcial, ainda em obras.'
        : 'Não há uma muralha na cidade.';

    return CidadeGotejada(
      dados: List.unmodifiable(dados),
      dadoForaDaFolha: dadoForaDaFolha,
      tipo: tipo,
      habitantes: habitantes,
      calculoHabitantes: calculo,
      distritos: distritos,
      atividade: atividade,
      especialidade: especialidade,
      resultadoEspecialidade: numeroEspecialidade,
      resultadoMaisRepetido: maisRepetido,
      estatutoPolitico: estatuto,
      combinacao: combinacao,
      governoTipico: governoTipicoDaCidade(estatuto, tipo),
      alinhamento: alinhamento,
      muralhas: muralhas,
      pares: pares,
      impares: impares,
      portoes: menor + 1,
      esgoto: maisRepetido != 6,
      notas: notas,
    );
  }

  static String _milhar(int n) {
    final s = '$n';
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  static String _seis(int n) => switch (n) {
    0 => 'nenhum dado 6',
    1 => 'um dado 6',
    _ => '$n dados 6',
  };

  // -------------------------------------------------------------------------
  // NPC
  // -------------------------------------------------------------------------

  /// NPC urbano: Tabela 1.2 Classe Social (1d100 e desdobramento, p. 16).
  /// Depois, quem é: raça (1d8 da Tabela A3.1 do Livro II, a dos plebeus),
  /// sexo, nome (Livro II, 4.1) e três traços de aparência e de
  /// personalidade (Livro I, 4.1 e 4.2), sem histórico.
  NpcUrbano gerarNpc() {
    final classe = _dados.consultar(tabelaClasseSocial);
    final desdobramento = desdobramentoClasseSocial[classe.valor];
    return NpcUrbano(
      classeSocial: classe,
      ocupacao: desdobramento == null ? null : _dados.consultar(desdobramento),
      pessoa: _npc.gerar(comHistorico: false),
    );
  }

  // -------------------------------------------------------------------------
  // Rumores, Sussurros e Quadro de Anúncios
  // -------------------------------------------------------------------------

  /// Rumor Tradicional (exemplos da p. 19) com o teste de veracidade
  /// (1–2 em 1d6: falso).
  ///
  /// Um rumor que já esteja em [evitar] é rolado de novo.
  RumorGerado gerarRumor({Set<String> evitar = const {}}) {
    var rumor = _dados.consultar(exemplosRumorTradicional);
    while (evitar.contains(rumor.valor)) {
      rumor = _dados.consultar(exemplosRumorTradicional);
    }
    final veracidade = _dados.rolar(6);
    return RumorGerado(
      rumor: rumor,
      dadoVeracidade: veracidade,
      falso: veracidade <= chanceRumorFalsoEm1d6,
    );
  }

  /// Um rumor que já vem confirmado, sem o teste de veracidade: o que os
  /// vencedores de uma briga de taverna ganham (p. 75).
  RumorGerado gerarRumorConfirmado() => RumorGerado(
    rumor: _dados.consultar(exemplosRumorTradicional),
    dadoVeracidade: null,
    falso: false,
  );

  /// Uma noite de bebedeira rende 1d4 Rumores (p. 31), sem repetir: a p. 31
  /// pede rumores variados.
  List<RumorGerado> gerarRumoresDaNoite() {
    final quantidade = _dados.rolar(4);
    final rumores = <RumorGerado>[];
    for (var i = 0; i < quantidade; i++) {
      rumores.add(gerarRumor(evitar: {for (final r in rumores) r.rumor.valor}));
    }
    return rumores;
  }

  /// Sussurro com as 10 Pistas da Tabela 2.1 (1d12 cada, p. 21).
  SussurroGerado gerarSussurro() {
    return SussurroGerado(
      sujeito: _dados.consultar(sussurroSujeito),
      faccao1: _dados.consultar(sussurroFaccao),
      acao: _dados.consultar(sussurroAcao),
      alvo: _dados.consultar(sussurroAlvo),
      faccao2: _dados.consultar(sussurroFaccao),
      motivo: _dados.consultar(sussurroMotivo),
      reviravolta: _dados.consultar(sussurroReviravolta),
      consequencia: _dados.consultar(sussurroConsequencia),
      fonte: _dados.consultar(sussurroFonte),
      origem: _dados.consultar(sussurroOrigem),
    );
  }

  /// Um anúncio da Tabela 2.7 (1d4 coluna, 1d20 conteúdo, pp. 31–33).
  /// Informe [coluna] para escolher a coluna em vez de sorteá-la.
  AnuncioGerado gerarAnuncio({ColunaQuadroAnuncios? coluna}) {
    final dadoColuna = coluna == null ? _dados.rolar(4) : null;
    final escolhida =
        coluna ??
        ColunaQuadroAnuncios.values.firstWhere((c) => c.numero == dadoColuna);
    return AnuncioGerado(
      dadoColuna: dadoColuna,
      coluna: escolhida,
      anuncio: _dados.consultar(tabelaQuadroAnuncios[escolhida.numero]!),
    );
  }

  /// Quadro de avisos de uma taverna rústica ou padrão: 1d4+1 anúncios
  /// úteis (p. 31).
  QuadroDeAnuncios gerarQuadroDeAnuncios() {
    final dado = _dados.rolar(4);
    return QuadroDeAnuncios(
      dadoQuantidade: dado,
      anuncios: [for (var i = 0; i < dado + 1; i++) gerarAnuncio()],
    );
  }

  // -------------------------------------------------------------------------
  // Construções Abandonadas
  // -------------------------------------------------------------------------

  /// Construção Abandonada (pp. 55–57). Com [procurar], faz antes o teste
  /// de Procurando (p. 55); se falhar, nada mais é gerado.
  ConstrucaoAbandonada gerarConstrucao({
    required StatusDistrito status,
    bool procurar = false,
  }) {
    int? dadoProcura;
    if (procurar) {
      dadoProcura = _dados.rolar(6);
      if (dadoProcura > chanceProcurarConstrucaoEm1d6[status.valor]!) {
        return ConstrucaoAbandonada(
          status: status,
          dadoProcura: dadoProcura,
          encontrada: false,
        );
      }
    }
    final dadoOcupacao = _dados.rolar(6);
    final ocupada =
        dadoOcupacao <= chanceOcupacaoConstrucaoEm1d6[status.valor]!;
    final ocupantes = ocupada ? _dados.consultar(construcaoOcupantes) : null;
    final andares = _dados.consultar(construcaoAndares);
    final antes = _dados.consultar(construcaoAntesDoAbandono);
    final estado = _dados.consultar(construcaoEstadoGeral);
    final coisas = _dados.consultar(construcaoCoisasEncontradas);
    final especiais = coisas.valor == jogueCoisasEspeciais
        ? _dados.consultar(construcaoCoisasEspeciais)
        : null;
    final quantidadesOcupantes = ocupantes == null
        ? const <RolagemQuantidade>[]
        : _dados.rolarQuantidades(ocupantes.valor);
    final quantidadesCoisas = _dados.rolarQuantidades(
      (especiais ?? coisas).valor,
    );
    return ConstrucaoAbandonada(
      status: status,
      dadoProcura: dadoProcura,
      encontrada: true,
      dadoOcupacao: dadoOcupacao,
      ocupada: ocupada,
      ocupantes: ocupantes,
      andares: andares,
      antesDoAbandono: antes,
      estadoGeral: estado,
      coisasEncontradas: coisas,
      coisasEspeciais: especiais,
      quantidadesOcupantes: quantidadesOcupantes,
      quantidadesCoisas: quantidadesCoisas,
    );
  }

  // -------------------------------------------------------------------------
  // Eventos Urbanos
  // -------------------------------------------------------------------------

  /// Evento Urbano (pp. 58–68) no distrito de [status].
  ///
  /// - [testarChance]: faz antes a Chance de Evento em 1d10 (p. 58).
  /// - À noite, 1–4 em 1d6 indica crime (p. 66): por padrão usa a lista de
  ///   Eventos Noturnos (pp. 67–68) com 1d20 modificado pelo Status; com
  ///   [crimeNoturnoNaListaDiurna] usa a lista diurna de Crime (p. 64),
  ///   como o livro também permite.
  /// - Com 5–6 o evento noturno não é ligado ao crime. O livro não diz em
  ///   que lista jogar; aqui usa-se a Tabela 3.1 e, se ela apontar Crime,
  ///   joga-se o 2d6 de novo até sair outro tipo.
  EventoUrbanoGerado gerarEncontro({
    required StatusDistrito status,
    PeriodoDoDia periodo = PeriodoDoDia.dia,
    bool testarChance = false,
    bool crimeNoturnoNaListaDiurna = false,
  }) {
    int? dadoChance;
    if (testarChance) {
      dadoChance = _dados.rolar(10);
      if (dadoChance > chanceEventoEm1d10PorStatus[status.valor]!) {
        return EventoUrbanoGerado(
          status: status,
          periodo: periodo,
          dadoChance: dadoChance,
          ocorreu: false,
        );
      }
    }

    final notas = <String>[];
    int? dadoCrime;
    final tabelaTipo = tabelaTipoEventoDiurno[status.valor]!;
    if (periodo == PeriodoDoDia.noite) {
      dadoCrime = _dados.rolar(6);
      if (dadoCrime <= chanceCrimeNoturnoEm1d6) {
        if (crimeNoturnoNaListaDiurna) {
          return _eventoDaLista(
            status: status,
            periodo: periodo,
            dadoChance: dadoChance,
            dadoCrime: dadoCrime,
            tipo: 'Crime',
            lista: eventosCrime,
            notas: notas,
          );
        }
        return _eventoNoturno(status, dadoChance, dadoCrime);
      }
      // Não é crime: Tabela 3.1, descartando os resultados Crime.
      final descartados = <int>[];
      var tipo = _dados.consultar(tabelaTipo);
      while (tipo.valor == 'Crime') {
        descartados.add(tipo.resultado);
        tipo = _dados.consultar(tabelaTipo);
      }
      notas.add(
        descartados.isEmpty
            ? 'Sem crime nesta noite: o livro não indica a lista, então o '
                  'tipo vem da Tabela 3.1.'
            : 'Sem crime nesta noite: o tipo vem da Tabela 3.1, com o 2d6 '
                  'jogado de novo quando deu Crime (${descartados.join(', ')}).',
      );
      return _eventoDaLista(
        status: status,
        periodo: periodo,
        dadoChance: dadoChance,
        dadoCrime: dadoCrime,
        tipoDiurno: tipo,
        tipo: tipo.valor,
        lista: listasEventosDiurnos[tipo.valor]!,
        notas: notas,
      );
    }

    final tipo = _dados.consultar(tabelaTipo);
    return _eventoDaLista(
      status: status,
      periodo: periodo,
      dadoChance: dadoChance,
      dadoCrime: dadoCrime,
      tipoDiurno: tipo,
      tipo: tipo.valor,
      lista: listasEventosDiurnos[tipo.valor]!,
      notas: notas,
    );
  }

  EventoUrbanoGerado _eventoDaLista({
    required StatusDistrito status,
    required PeriodoDoDia periodo,
    required int? dadoChance,
    required int? dadoCrime,
    Sorteio<String>? tipoDiurno,
    required String tipo,
    required TabelaUrbana<EventoUrbanoInfo> lista,
    required List<String> notas,
  }) {
    final sorteio = _dados.consultar(lista);
    final resolvido = _dados.resolverVariacoes(sorteio.valor.texto);
    if (tipo == 'Crime') {
      notas.add(
        'Enfrentar ou fugir: quem encara os bandidos segue o trajeto depois; '
        'quem foge começa um trajeto novo. Bandidos, Campeões e Líderes: '
        'LB3 p. 183.',
      );
    }
    return EventoUrbanoGerado(
      status: status,
      periodo: periodo,
      dadoChance: dadoChance,
      ocorreu: true,
      tipoDiurno: tipoDiurno,
      dadoCrimeNoturno: dadoCrime,
      tipo: tipo,
      rolagemEvento: sorteio.rolagem,
      numeroEvento: sorteio.resultado,
      evento: sorteio.valor,
      texto: resolvido.texto,
      variacoes: resolvido.variacoes,
      reiniciaTrajeto: tipo == 'Drama' || sorteio.valor.reiniciaTrajeto,
      notas: notas,
    );
  }

  EventoUrbanoGerado _eventoNoturno(
    StatusDistrito status,
    int? dadoChance,
    int dadoCrime,
  ) {
    final mod = modificadorEventoNoturnoPorStatus[status.valor]!;
    final d20 = _dados.rolar(20);
    final total = d20 + mod;
    final rolagem = '1d20${mod >= 0 ? '+' : ''}$mod: $d20 → $total';
    const tipo = 'Crime (Eventos Noturnos)';
    if (total < 1) {
      return EventoUrbanoGerado(
        status: status,
        periodo: PeriodoDoDia.noite,
        dadoChance: dadoChance,
        ocorreu: false,
        dadoCrimeNoturno: dadoCrime,
        tipo: tipo,
        rolagemEvento: rolagem,
        notas: [
          'Resultado $total, menor que 1: o evento é cancelado. Os '
              'personagens seguem o trajeto até o final.',
        ],
      );
    }
    final numero = total;
    final info = eventosNoturnos.consultar(numero);
    final resolvido = _dados.resolverVariacoes(info.texto);
    return EventoUrbanoGerado(
      status: status,
      periodo: PeriodoDoDia.noite,
      dadoChance: dadoChance,
      ocorreu: true,
      dadoCrimeNoturno: dadoCrime,
      tipo: tipo,
      rolagemEvento: rolagem,
      numeroEvento: numero,
      evento: info,
      texto: resolvido.texto,
      variacoes: resolvido.variacoes,
      reiniciaTrajeto: info.reiniciaTrajeto,
    );
  }

  // -------------------------------------------------------------------------
  // Galerias, Esgotos e Telhados
  // -------------------------------------------------------------------------

  /// Uma jogada de Reconhecimento de Galerias (Tabela 2.13, 2d6, p. 51) com
  /// o desdobramento na Tabela 2.14 (p. 54) ou na Tabela 2.15 (p. 55).
  ///
  /// [nivelDaAgua] é o nível atual (p. 50, "um marcador sobre o nível da
  /// água atual"); os Eventos 1–2, 7 e 9–10 o alteram e o resultado traz o
  /// novo nível. Uma Enxurrada dura 1d2 turnos, termina num Marco
  /// aleatório com a água no nível Seco e deixa os personagens perdidos
  /// (p. 50).
  ///
  /// [perdidos] diz se o grupo já está perdido (p. 52): um "Perdido!" ou
  /// uma Enxurrada o deixam assim, e só um Acesso novo encerra o estado,
  /// sem virar Atalho. O resultado traz o estado seguinte.
  ReconhecimentoGaleria gerarGaleria({
    NivelDoGrupo nivel = NivelDoGrupo.iniciante,
    DificuldadeEncontro dificuldade = DificuldadeEncontro.mediano,
    NivelDaAgua nivelDaAgua = NivelDaAgua.tibia,
    bool perdidos = false,
  }) {
    final reconhecimento = _dados.consultar(tabelaReconhecimentoGalerias);
    switch (reconhecimento.valor.resultado) {
      case 'Perdido!':
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          perdidosDepois: true,
        );
      case 'Acesso':
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          perdidosDepois: false,
        );
      case 'Evento':
        final evento = _dados.consultar(galeriaEventos);
        final numero = evento.resultado;
        var depois = nivelDaAgua;
        if (numero <= 2) depois = nivelDaAgua.acima;
        if (numero == 7) depois = NivelDaAgua.enxurrada;
        if (numero >= 9) depois = nivelDaAgua.abaixo;
        EnxurradaGaleria? enxurrada;
        if (depois == NivelDaAgua.enxurrada) {
          enxurrada = EnxurradaGaleria(
            turnos: _dados.rolar(2),
            marco: _rolarMarco(),
          );
          depois = NivelDaAgua.seco;
        }
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          nivelDaAguaDepois: depois,
          evento: evento,
          enxurrada: enxurrada,
          perdidosDepois: enxurrada != null || perdidos,
        );
      case 'Achado':
        final cadeia = [_dados.consultar(galeriaAchadosSemValor)];
        if (cadeia.last.valor == jogueAchadosUteis) {
          cadeia.add(_dados.consultar(galeriaAchadosUteis));
        }
        if (cadeia.last.valor == jogueAchadosValiosos) {
          cadeia.add(_dados.consultar(galeriaAchadosValiosos));
        }
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          cadeia: cadeia,
          quantidades: _dados.rolarQuantidades(cadeia.last.valor),
        );
      case 'Marco':
        final marco = _rolarMarco();
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          cadeia: marco.cadeia,
          caracteristica: marco.caracteristica,
        );
      case 'Encontro':
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
          encontro: gerarEncontroEsgoto(nivel: nivel, dificuldade: dificuldade),
        );
      default:
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          nivelDaAgua: nivelDaAgua,
          perdidos: perdidos,
        );
    }
  }

  /// Marco (Tabela 2.14, p. 54): 1d10 em Marcos, Marcos Especiais se
  /// indicado e Característica quando o marco termina em "…".
  MarcoGaleria _rolarMarco() {
    final cadeia = [_dados.consultar(galeriaMarcos)];
    if (cadeia.last.valor == jogueMarcosEspeciais) {
      cadeia.add(_dados.consultar(galeriaMarcosEspeciais));
    }
    return MarcoGaleria(
      cadeia: cadeia,
      caracteristica: cadeia.last.valor.endsWith('…')
          ? _dados.consultar(galeriaCaracteristica)
          : null,
    );
  }

  static const Map<NivelDoGrupo, String> _nomesNivel = {
    NivelDoGrupo.iniciante: '1º e 2º nível',
    NivelDoGrupo.heroico: '3º a 5º nível',
    NivelDoGrupo.avancado: '6º nível ou maior',
  };

  /// Tabela 2.15 Encontros no Esgoto (p. 55): coluna pelo [nivel] e dado
  /// pela [dificuldade] (Fácil 1d6, Mediano 1d10, Desafiador 1d12, p. 53).
  EncontroEsgoto gerarEncontroEsgoto({
    NivelDoGrupo nivel = NivelDoGrupo.iniciante,
    DificuldadeEncontro dificuldade = DificuldadeEncontro.mediano,
  }) {
    final tabela = switch (nivel) {
      NivelDoGrupo.iniciante => encontrosEsgotoIniciante,
      NivelDoGrupo.heroico => encontrosEsgotoHeroico,
      NivelDoGrupo.avancado => encontrosEsgotoAvancado,
    };
    final resultado = _dados.rolar(dificuldade.lados);
    final base = _dados.consultarCom(tabela, resultado);
    final encontro = Sorteio<String>(
      tabela: 'Tabela 2.15 Encontros no Esgoto (${_nomesNivel[nivel]})',
      pagina: base.pagina,
      dado: '1d${dificuldade.lados}',
      resultado: resultado,
      valor: base.valor,
    );
    final quantidades = _dados.rolarQuantidades(encontro.valor);
    return EncontroEsgoto(
      nivel: nivel,
      dificuldade: dificuldade,
      encontro: encontro,
      quantidade: quantidades.isEmpty ? null : quantidades.first,
    );
  }

  /// Tipo de telhado de uma construção no distrito de [status] (1d6,
  /// p. 48).
  TelhadoGerado gerarTelhado({required StatusDistrito status}) {
    final sorteio = _dados.consultar(tabelaTelhadosPorStatus[status.valor]!);
    return TelhadoGerado(
      status: status,
      telhado: sorteio,
      descricao: descricaoTelhado[sorteio.valor]!,
    );
  }
}
