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

  UrbanService({DiceRoller? roller}) : _dados = RoladorUrbano(roller);

  // -------------------------------------------------------------------------
  // Localidades
  // -------------------------------------------------------------------------

  /// Gera um grupo urbano. Grupos pequenos usam Dados & Tabelas
  /// (Tabelas 5.2–5.5, pp. 93–95); [TipoLocalidade.cidade] usa o
  /// Gotejamento de Dados (pp. 88–93).
  LocalidadeGerada gerarLocalidade({
    TipoLocalidade tipo = TipoLocalidade.pequenaAleatoria,
  }) {
    switch (tipo) {
      case TipoLocalidade.cidade:
        return _gerarCidade();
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

  CidadeGotejada _gerarCidade() {
    final dados = List<int>.generate(7, (_) => _dados.rolar(6));
    return montarCidade(dados);
  }

  /// Aplica os passos 4 a 10 do Gotejamento de Dados (pp. 89–93) a 7 dados
  /// já rolados. O primeiro dado é o dado diferente.
  CidadeGotejada montarCidade(List<int> dados) {
    assert(dados.length == 7, 'O Gotejamento usa 7 dados');
    final notas = <String>[];

    // Passo 4 — Habitantes.
    final seis = dados.where((d) => d == 6).length;
    final soma = dados.where((d) => d <= 3).fold<int>(0, (a, b) => a + b) + 1;
    final multiplicador = multiplicadorHabitantesPorSeis[seis];
    final int? habitantes = multiplicador == null ? null : soma * multiplicador;
    final calculo = multiplicador == null
        ? '7 resultados 6: largue este livro e vá jogar na loteria. '
              'Sério, a chance disso acontecer é 1 em 280 mil. Sortudo!'
        : 'dados 1, 2 e 3 somados + 1 = $soma; × $multiplicador por '
              '$seis dado(s) com resultado 6';
    if (seis == 6) {
      notas.add(
        '6 resultados 6: a cidade passou por um grande problema como uma '
        'guerra, invasão, peste, evacuação, etc., que causou a diáspora de '
        'seus antigos habitantes.',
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
    final ordem = List<int>.generate(7, (i) => i)
      ..sort((a, b) => dados[b].compareTo(dados[a]));
    final maior = dados[ordem.first];
    final menor = dados[ordem.last];
    final status = List<int>.filled(7, 2);
    var proximo = dados.where((d) => d == maior).length > 1 ? 3 : 4;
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
      for (var i = 0; i < 7; i++)
        DistritoGerado(
          numero: i + 1,
          dado: dados[i],
          status: status[i],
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
    if (dados.toSet().length < 7) {
      notas.add(
        'Empates de Status: o livro desempata pela soma dos dados vizinhos '
        'na Ficha de Cidades; aqui foi usada a ordem de rolagem.',
      );
    }

    // Passo 8 — Economia.
    final atividade = economiaGotejamento.consultar(dados.first);
    final contagem = <int, int>{};
    for (final d in dados) {
      contagem[d] = (contagem[d] ?? 0) + 1;
    }
    final maxRepeticoes = contagem.values.reduce((a, b) => a > b ? a : b);
    final maisRepetido = contagem.entries
        .where((e) => e.value == maxRepeticoes)
        .map((e) => e.key)
        .reduce((a, b) => a > b ? a : b);
    final especialidade = tabelaEspecialidadeCidade[atividade]!.consultar(
      maisRepetido,
    );

    // Passo 9 — Governo.
    final trincas = contagem.values.where((c) => c == 3).length;
    final String estatuto;
    final String combinacao;
    if (trincas >= 2) {
      estatuto = 'Cidade-Estado';
      combinacao = 'Duas Trincas';
    } else if (contagem.values.any((c) => c >= 5)) {
      estatuto = 'Cidade Livre';
      combinacao = 'Uma Quina';
    } else if (contagem.values.any((c) => c == 4)) {
      estatuto = 'Burgo';
      combinacao = 'Uma Quadra';
    } else if (trincas == 1) {
      estatuto = 'Domínio';
      combinacao = 'Uma Trinca';
    } else if (contagem.values.any((c) => c == 2)) {
      estatuto = 'Domínio';
      combinacao = 'Um Par';
    } else {
      estatuto = 'Domínio';
      combinacao = 'Nenhum Par';
    }
    final alinhamento = alinhamentoGotejamento.consultar(maisRepetido);

    // Passo 10 — Infraestrutura.
    final pares = dados.where((d) => d.isEven).length;
    final impares = dados.length - pares;
    final muralhas = pares > impares
        ? 'Sim, há uma muralha.'
        : impares > pares
        ? 'Há uma muralha parcial em construção na cidade.'
        : 'Não há uma muralha na cidade.';

    return CidadeGotejada(
      dados: List.unmodifiable(dados),
      tipo: tipo,
      habitantes: habitantes,
      calculoHabitantes: calculo,
      distritos: distritos,
      atividade: atividade,
      especialidade: especialidade,
      resultadoMaisRepetido: maisRepetido,
      estatutoPolitico: estatuto,
      combinacao: combinacao,
      governoTipico: governoPorEstatuto[estatuto]!,
      alinhamento: alinhamento,
      muralhas: muralhas,
      portoes: menor + 1,
      esgoto: maisRepetido != 6,
      notas: notas,
    );
  }

  // -------------------------------------------------------------------------
  // NPC
  // -------------------------------------------------------------------------

  /// NPC urbano: Tabela 1.2 Classe Social (1d100 e desdobramento, p. 16).
  NpcUrbano gerarNpc() {
    final classe = _dados.consultar(tabelaClasseSocial);
    final desdobramento = desdobramentoClasseSocial[classe.valor];
    return NpcUrbano(
      classeSocial: classe,
      ocupacao: desdobramento == null ? null : _dados.consultar(desdobramento),
    );
  }

  // -------------------------------------------------------------------------
  // Rumores, Sussurros e Quadro de Anúncios
  // -------------------------------------------------------------------------

  /// Rumor Tradicional (exemplos da p. 19) com o teste de veracidade
  /// (1–2 em 1d6: falso).
  RumorGerado gerarRumor() {
    final rumor = _dados.consultar(exemplosRumorTradicional);
    final veracidade = _dados.rolar(6);
    return RumorGerado(
      rumor: rumor,
      dadoVeracidade: veracidade,
      falso: veracidade <= chanceRumorFalsoEm1d6,
    );
  }

  /// "Conceda 1d4 Rumores a cada noite de bebedeira" (p. 31).
  List<RumorGerado> gerarRumoresDaNoite() {
    final quantidade = _dados.rolar(4);
    return [for (var i = 0; i < quantidade; i++) gerarRumor()];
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
    final quantidades = [
      if (ocupantes != null) ..._dados.rolarQuantidades(ocupantes.valor),
      if (especiais == null) ..._dados.rolarQuantidades(coisas.valor),
      if (especiais != null) ..._dados.rolarQuantidades(especiais.valor),
    ];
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
      quantidades: quantidades,
    );
  }

  // -------------------------------------------------------------------------
  // Eventos Urbanos
  // -------------------------------------------------------------------------

  /// Evento Urbano (pp. 58–67) no distrito de [status].
  ///
  /// - [testarChance]: faz antes a Chance de Evento em 1d10 (p. 58).
  /// - À noite, 1–4 em 1d6 indica crime: por padrão usa a lista de Eventos
  ///   Noturnos com 1d20 modificado pelo Status; com
  ///   [crimeNoturnoNaListaDiurna] usa a lista diurna de Crime (p. 66).
  ///   Se não for crime, o livro não diz o que jogar; aqui usa-se a
  ///   Tabela 3.1 normalmente.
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
      notas.add(
        'Evento noturno não ligado ao crime: o livro não define a lista; '
        'usada a Tabela 3.1 Tipo de Evento Diurno.',
      );
    }

    final tipo = _dados.consultar(tabelaTipoEventoDiurno[status.valor]!);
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
        'Enfrentar ou fugir: se optarem por enfrentar os bandidos, podem '
        'seguir no trajeto após o evento. Se preferirem tentar um jeito de '
        'escapar, reinicie um novo trajeto. Fichas de Bandidos, Campeões e '
        'Líderes: LB3 p. 183.',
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
    final notas = <String>[];
    var numero = total;
    if (numero > eventosNoturnos.maximo) {
      numero = eventosNoturnos.maximo;
      notas.add(
        'Resultado $total acima de ${eventosNoturnos.maximo}: o livro não '
        'define; usado o evento ${eventosNoturnos.maximo}.',
      );
    }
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
      notas: notas,
    );
  }

  // -------------------------------------------------------------------------
  // Galerias, Esgotos e Telhados
  // -------------------------------------------------------------------------

  /// Uma jogada de Reconhecimento de Galerias (Tabela 2.13, 2d6, p. 51) com
  /// o desdobramento na Tabela 2.14 (p. 54) ou na Tabela 2.15 (p. 55).
  ReconhecimentoGaleria gerarGaleria({
    NivelDoGrupo nivel = NivelDoGrupo.iniciante,
    DificuldadeEncontro dificuldade = DificuldadeEncontro.mediano,
  }) {
    final reconhecimento = _dados.consultar(tabelaReconhecimentoGalerias);
    switch (reconhecimento.valor.resultado) {
      case 'Evento':
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          evento: _dados.consultar(galeriaEventos),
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
          cadeia: cadeia,
          quantidades: _dados.rolarQuantidades(cadeia.last.valor),
        );
      case 'Marco':
        final cadeia = [_dados.consultar(galeriaMarcos)];
        if (cadeia.last.valor == jogueMarcosEspeciais) {
          cadeia.add(_dados.consultar(galeriaMarcosEspeciais));
        }
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          cadeia: cadeia,
          caracteristica: cadeia.last.valor.endsWith('…')
              ? _dados.consultar(galeriaCaracteristica)
              : null,
        );
      case 'Encontro':
        return ReconhecimentoGaleria(
          reconhecimento: reconhecimento,
          encontro: gerarEncontroEsgoto(nivel: nivel, dificuldade: dificuldade),
        );
      default:
        return ReconhecimentoGaleria(reconhecimento: reconhecimento);
    }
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
