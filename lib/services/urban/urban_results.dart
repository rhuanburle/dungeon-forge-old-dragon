// services/urban/urban_results.dart
//
// Resultados dos geradores urbanos. Cada resultado traz os dados que o
// produziram, um [ResultadoUrbano.titulo] e pares rótulo/valor em
// [ResultadoUrbano.campos] para exibição.

import '../../tables/urban/evento_tables.dart';
import '../../tables/urban/galeria_tables.dart';
import 'dados_urbanos.dart';
import 'urban_enums.dart';

/// Contrato comum dos resultados do módulo Urbano.
abstract class ResultadoUrbano {
  String get titulo;
  List<MapEntry<String, String>> campos();
}

MapEntry<String, String> _campo(String rotulo, String valor) =>
    MapEntry(rotulo, valor);

/// Campo de um sorteio: "Rótulo (1d6: 4)" → valor.
MapEntry<String, String> _sorteio(
  String rotulo,
  Sorteio<Object?> s, [
  String? valor,
]) => MapEntry('$rotulo (${s.rolagem})', valor ?? '${s.valor}');

String _formatarNumero(int n) {
  final s = n.abs().toString();
  final buffer = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buffer.write('.');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

// ---------------------------------------------------------------------------
// Localidades
// ---------------------------------------------------------------------------

/// Resultado de [UrbanService.gerarLocalidade].
sealed class LocalidadeGerada implements ResultadoUrbano {
  /// "Assentamento", "Povoado", "Aldeia", "Vila", "Cidade", "Metrópole" ou
  /// "Cidade ou Metrópole".
  String get tipo;

  /// Número de habitantes; nulo quando o livro não define (7 resultados 6
  /// no Gotejamento de Dados).
  int? get habitantes;
}

/// Grupo urbano pequeno gerado por Dados & Tabelas (Tabelas 5.2–5.5,
/// Guia Urbano pp. 93–95). Cada coluna é jogada separadamente com 1d6.
class LocalidadePequena extends LocalidadeGerada {
  @override
  final String tipo;

  /// 1d10 do Grupo Urbano Pequeno (p. 93), quando o tipo foi sorteado.
  final Sorteio<String>? sorteioTipo;

  /// Linha (1d6) da coluna População e a fórmula impressa.
  final Sorteio<String> populacao;

  /// Rolagem da fórmula de população (ex.: "10+1d10" → 17).
  final int dadoPopulacao;

  @override
  final int habitantes;
  final Sorteio<String> atividade;

  /// Especialidade na coluna da atividade sorteada (1d6). Nula quando a
  /// tabela não possui a coluna (ex.: Manufatura em Assentamentos).
  final Sorteio<String>? especialidade;
  final Sorteio<String> governo;
  final Sorteio<String> alinhamento;

  LocalidadePequena({
    required this.tipo,
    this.sorteioTipo,
    required this.populacao,
    required this.dadoPopulacao,
    required this.habitantes,
    required this.atividade,
    required this.especialidade,
    required this.governo,
    required this.alinhamento,
  });

  @override
  String get titulo => tipo;

  @override
  List<MapEntry<String, String>> campos() => [
    if (sorteioTipo != null) _sorteio('Grupo urbano', sorteioTipo!),
    _sorteio(
      'População',
      populacao,
      '${_formatarNumero(habitantes)} habitantes '
          '(${populacao.valor}, dado: $dadoPopulacao)',
    ),
    _sorteio('Atividade econômica', atividade),
    if (especialidade != null)
      _sorteio('Especialidade', especialidade!)
    else
      _campo('Especialidade', 'A tabela não traz esta coluna; escolha.'),
    _sorteio('Governo/Líder', governo),
    _sorteio('Alinhamento do governo', alinhamento),
  ];
}

/// Distrito criado pelo Gotejamento de Dados.
class DistritoGerado {
  /// Posição do dado (1 a 7); 8 para o distrito adicional (> 50 mil hab.).
  final int numero;

  /// Valor do dado; nulo no distrito adicional.
  final int? dado;
  final int status;
  final String tema;

  /// Se é o dado diferente (Passo 8 — Economia).
  final bool dadoDiferente;

  const DistritoGerado({
    required this.numero,
    required this.dado,
    required this.status,
    required this.tema,
    this.dadoDiferente = false,
  });

  StatusDistrito get statusDistrito => StatusDistrito.deValor(status);
}

/// Cidade ou Metrópole criada pelo Gotejamento de Dados (pp. 88–93).
///
/// O procedimento usa a posição dos dados sobre a Ficha de Cidades; aqui
/// considera-se que os 7 dados caem dentro da folha e os empates que o
/// livro resolve pela soma dos dados vizinhos são resolvidos pela ordem de
/// rolagem.
class CidadeGotejada extends LocalidadeGerada {
  /// Os 7 dados; o primeiro é o dado diferente.
  final List<int> dados;
  @override
  final String tipo;
  @override
  final int? habitantes;
  final String calculoHabitantes;
  final List<DistritoGerado> distritos;
  final String atividade;
  final String especialidade;

  /// Resultado que mais se repete (empate: o mais alto), usado na
  /// Especialidade, no Alinhamento e no Esgoto.
  final int resultadoMaisRepetido;
  final String estatutoPolitico;
  final String combinacao;
  final String governoTipico;
  final String alinhamento;
  final String muralhas;
  final int portoes;
  final bool esgoto;
  final List<String> notas;

  CidadeGotejada({
    required this.dados,
    required this.tipo,
    required this.habitantes,
    required this.calculoHabitantes,
    required this.distritos,
    required this.atividade,
    required this.especialidade,
    required this.resultadoMaisRepetido,
    required this.estatutoPolitico,
    required this.combinacao,
    required this.governoTipico,
    required this.alinhamento,
    required this.muralhas,
    required this.portoes,
    required this.esgoto,
    this.notas = const [],
  });

  int get dadoDiferente => dados.first;

  @override
  String get titulo => tipo;

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Dados (7d6)', dados.join(', ')),
    _campo(
      'Habitantes',
      habitantes == null
          ? calculoHabitantes
          : '${_formatarNumero(habitantes!)} ($calculoHabitantes)',
    ),
    for (final d in distritos)
      _campo(
        d.dado == null
            ? 'Distrito ${d.numero} (adicional)'
            : 'Distrito ${d.numero} (d6: ${d.dado})',
        '${d.statusDistrito.rotulo} — ${d.tema}',
      ),
    _campo('Atividade econômica (dado diferente: $dadoDiferente)', atividade),
    _campo(
      'Especialidade (mais repetido: $resultadoMaisRepetido)',
      especialidade,
    ),
    _campo('Estatuto político ($combinacao)', estatutoPolitico),
    _campo('Governo típico', governoTipico),
    _campo('Alinhamento do governo', alinhamento),
    _campo('Muralhas', muralhas),
    _campo('Portões', '$portoes'),
    _campo('Esgoto', esgoto ? 'Sim, há sistema de esgoto' : 'Não há'),
    for (final n in notas) _campo('Nota', n),
  ];
}

// ---------------------------------------------------------------------------
// NPC
// ---------------------------------------------------------------------------

/// NPC urbano: Tabela 1.2 Classe Social (p. 16).
class NpcUrbano implements ResultadoUrbano {
  final Sorteio<String> classeSocial;

  /// Desdobramento na coluna da classe; nulo para Condenado.
  final Sorteio<String>? ocupacao;

  const NpcUrbano({required this.classeSocial, this.ocupacao});

  @override
  String get titulo => ocupacao?.valor ?? classeSocial.valor;

  @override
  List<MapEntry<String, String>> campos() => [
    _sorteio('Classe social', classeSocial),
    if (ocupacao != null) _sorteio('Ocupação', ocupacao!),
  ];
}

// ---------------------------------------------------------------------------
// Rumores, Sussurros e Quadro de Anúncios
// ---------------------------------------------------------------------------

/// Rumor Tradicional (p. 19) com o teste de Verdadeiro ou Falso.
class RumorGerado implements ResultadoUrbano {
  final Sorteio<String> rumor;

  /// 1d6 do teste: 1–2 indica rumor falso.
  final int dadoVeracidade;
  final bool falso;

  const RumorGerado({
    required this.rumor,
    required this.dadoVeracidade,
    required this.falso,
  });

  @override
  String get titulo => 'Rumor';

  @override
  List<MapEntry<String, String>> campos() => [
    _sorteio('Rumor', rumor),
    _campo(
      'Verdadeiro ou falso (1d6: $dadoVeracidade)',
      falso ? 'Falso' : 'Verdadeiro',
    ),
  ];
}

/// Sussurro completo com as 10 Pistas da Tabela 2.1 (pp. 20–21).
class SussurroGerado implements ResultadoUrbano {
  final Sorteio<String> sujeito;
  final Sorteio<String> faccao1;
  final Sorteio<String> acao;
  final Sorteio<String> alvo;
  final Sorteio<String> faccao2;
  final Sorteio<String> motivo;
  final Sorteio<String> reviravolta;
  final Sorteio<String> consequencia;
  final Sorteio<String> fonte;
  final Sorteio<String> origem;

  const SussurroGerado({
    required this.sujeito,
    required this.faccao1,
    required this.acao,
    required this.alvo,
    required this.faccao2,
    required this.motivo,
    required this.reviravolta,
    required this.consequencia,
    required this.fonte,
    required this.origem,
  });

  /// As 10 Pistas na ordem da frase.
  List<MapEntry<String, Sorteio<String>>> get pistas => [
    MapEntry('Pista 1 – Sujeito', sujeito),
    MapEntry('Pista 2 – Facção', faccao1),
    MapEntry('Pista 3 – Ação', acao),
    MapEntry('Pista 4 – Alvo', alvo),
    MapEntry('Pista 5 – Facção', faccao2),
    MapEntry('Pista 6 – Motivo', motivo),
    MapEntry('Pista 7 – Reviravolta', reviravolta),
    MapEntry('Pista 8 – Consequência', consequencia),
    MapEntry('Pista 9 – Fonte', fonte),
    MapEntry('Pista 10 – Origem', origem),
  ];

  /// Frase completa, conhecida apenas pelo Mestre (p. 22).
  String get fraseCompleta => _frase(revelarTudo: true);

  /// Frase entregue aos jogadores: apenas as Pistas 2 e 5 (Facções)
  /// preenchidas (pp. 20 e 31).
  String get fraseInicial => _frase(revelarTudo: false);

  String _frase({required bool revelarTudo}) {
    String p(Sorteio<String> s, String lacuna) =>
        revelarTudo ? s.valor.toUpperCase() : '[$lacuna]';
    final f1 = faccao1.valor.toUpperCase();
    final f2 = faccao2.valor.toUpperCase();
    return '“Dizem que ${p(sujeito, 'SUJEITO')} da $f1 planeja '
        '${p(acao, 'AÇÃO')} contra ${p(alvo, 'ALVO')} da $f2, porque '
        '${p(motivo, 'MOTIVO')}, mas ${p(reviravolta, 'REVIRAVOLTA')} pode '
        'fazer com que ${p(consequencia, 'CONSEQUÊNCIA')}. Segundo '
        '${p(fonte, 'FONTE')}, isso tudo começou por causa de '
        '${p(origem, 'ORIGEM')}.”';
  }

  @override
  String get titulo => 'Sussurro';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Sussurro (Mestre)', fraseCompleta),
    _campo('Sussurro inicial (jogadores)', fraseInicial),
    for (final p in pistas) _sorteio(p.key, p.value),
  ];
}

/// Um anúncio da Tabela 2.7 Quadro de Anúncios & Serviços (pp. 31–33).
class AnuncioGerado implements ResultadoUrbano {
  /// 1d4 da coluna; nulo quando a coluna foi escolhida.
  final int? dadoColuna;
  final ColunaQuadroAnuncios coluna;
  final Sorteio<String> anuncio;

  const AnuncioGerado({
    this.dadoColuna,
    required this.coluna,
    required this.anuncio,
  });

  @override
  String get titulo => coluna.rotulo;

  @override
  List<MapEntry<String, String>> campos() => [
    _campo(
      dadoColuna == null ? 'Coluna' : 'Coluna (1d4: $dadoColuna)',
      coluna.rotulo,
    ),
    _sorteio('Anúncio', anuncio),
  ];
}

/// Quadro de avisos de uma taverna: 1d4+1 anúncios úteis (p. 31).
class QuadroDeAnuncios implements ResultadoUrbano {
  /// Resultado do 1d4 (a quantidade é este valor + 1).
  final int dadoQuantidade;
  final List<AnuncioGerado> anuncios;

  const QuadroDeAnuncios({
    required this.dadoQuantidade,
    required this.anuncios,
  });

  @override
  String get titulo => 'Quadro de Avisos';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Anúncios úteis (1d4+1: $dadoQuantidade+1)', '${anuncios.length}'),
    for (final a in anuncios)
      _campo('${a.coluna.rotulo} (${a.anuncio.rolagem})', a.anuncio.valor),
  ];
}

// ---------------------------------------------------------------------------
// Construções Abandonadas
// ---------------------------------------------------------------------------

/// Construção Abandonada (pp. 55–57).
class ConstrucaoAbandonada implements ResultadoUrbano {
  final StatusDistrito status;

  /// 1d6 de Procurando, quando a procura foi feita.
  final int? dadoProcura;

  /// Falso quando a procura falhou; nesse caso nada mais é gerado.
  final bool encontrada;
  final int? dadoOcupacao;
  final bool ocupada;
  final Sorteio<String>? ocupantes;
  final Sorteio<String>? andares;
  final Sorteio<String>? antesDoAbandono;
  final Sorteio<String>? estadoGeral;
  final Sorteio<String>? coisasEncontradas;
  final Sorteio<String>? coisasEspeciais;

  /// Quantidades jogadas a partir dos textos (ex.: "2d4" = 5).
  final List<RolagemQuantidade> quantidades;

  const ConstrucaoAbandonada({
    required this.status,
    this.dadoProcura,
    required this.encontrada,
    this.dadoOcupacao,
    this.ocupada = false,
    this.ocupantes,
    this.andares,
    this.antesDoAbandono,
    this.estadoGeral,
    this.coisasEncontradas,
    this.coisasEspeciais,
    this.quantidades = const [],
  });

  @override
  String get titulo => encontrada
      ? (antesDoAbandono?.valor ?? 'Construção Abandonada')
      : 'Nenhuma construção abandonada encontrada';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Distrito', status.rotulo),
    if (dadoProcura != null)
      _campo(
        'Procurando (1d6: $dadoProcura)',
        encontrada ? 'Encontrada' : 'Não encontrada',
      ),
    if (encontrada) ...[
      _campo(
        'Ocupação (1d6: $dadoOcupacao)',
        ocupada ? 'Ocupada' : 'Desocupada',
      ),
      if (ocupantes != null) _sorteio('Ocupantes', ocupantes!),
      _sorteio('Andares', andares!),
      _sorteio('Antes do abandono', antesDoAbandono!),
      _sorteio('Estado geral', estadoGeral!),
      _sorteio('Coisas encontradas', coisasEncontradas!),
      if (coisasEspeciais != null)
        _sorteio('Coisas especiais encontradas', coisasEspeciais!),
      if (quantidades.isNotEmpty) _campo('Quantidades', quantidades.join('; ')),
    ],
  ];
}

// ---------------------------------------------------------------------------
// Eventos Urbanos
// ---------------------------------------------------------------------------

/// Evento Urbano (pp. 58–67).
class EventoUrbanoGerado implements ResultadoUrbano {
  final StatusDistrito status;
  final PeriodoDoDia periodo;

  /// 1d10 da Chance de Evento (p. 58), quando testada.
  final int? dadoChance;

  /// Falso quando o teste de chance falhou ou o evento noturno foi
  /// cancelado (resultado menor que 1).
  final bool ocorreu;

  /// 2d6 da Tabela 3.1 Tipo de Evento Diurno, quando usada.
  final Sorteio<String>? tipoDiurno;

  /// 1d6 do teste de crime noturno (1–4: crime), à noite.
  final int? dadoCrimeNoturno;

  /// "Cotidiano", "Pessoas", "Drama", "Crime", "Estranho" ou
  /// "Crime (Eventos Noturnos)".
  final String? tipo;

  /// Dado e resultado na lista do evento (ex.: "1d20: 7" ou
  /// "1d20+10: 17").
  final String? rolagemEvento;
  final int? numeroEvento;
  final EventoUrbanoInfo? evento;

  /// Texto com as variações já resolvidas.
  final String? texto;
  final List<VariacaoResolvida> variacoes;
  final bool reiniciaTrajeto;
  final List<String> notas;

  const EventoUrbanoGerado({
    required this.status,
    required this.periodo,
    this.dadoChance,
    required this.ocorreu,
    this.tipoDiurno,
    this.dadoCrimeNoturno,
    this.tipo,
    this.rolagemEvento,
    this.numeroEvento,
    this.evento,
    this.texto,
    this.variacoes = const [],
    this.reiniciaTrajeto = false,
    this.notas = const [],
  });

  @override
  String get titulo => evento?.titulo ?? 'Nenhum evento';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Distrito', status.rotulo),
    _campo('Período', periodo.rotulo),
    if (dadoChance != null)
      _campo(
        'Chance de evento (1d10: $dadoChance)',
        dadoChance! <= chanceEventoEm1d10PorStatus[status.valor]!
            ? 'Ocorre um evento'
            : 'Nenhum evento',
      ),
    if (dadoCrimeNoturno != null)
      _campo(
        'Crime noturno (1d6: $dadoCrimeNoturno)',
        dadoCrimeNoturno! <= chanceCrimeNoturnoEm1d6
            ? 'Evento ligado ao crime'
            : 'Evento não ligado ao crime',
      ),
    if (tipoDiurno != null) _sorteio('Tipo de evento', tipoDiurno!),
    if (tipo != null && tipoDiurno == null) _campo('Tipo de evento', tipo!),
    if (evento != null)
      _campo(
        'Evento ($rolagemEvento)',
        '$numeroEvento. ${evento!.titulo}: $texto',
      ),
    if (variacoes.isNotEmpty) _campo('Variações', variacoes.join('; ')),
    if (evento != null)
      _campo('Reinicie um novo trajeto', reiniciaTrajeto ? 'Sim' : 'Não'),
    for (final n in notas) _campo('Nota', n),
  ];
}

// ---------------------------------------------------------------------------
// Galerias, Esgotos e Telhados
// ---------------------------------------------------------------------------

/// Encontro da Tabela 2.15 Encontros no Esgoto (pp. 53–55).
class EncontroEsgoto implements ResultadoUrbano {
  final NivelDoGrupo nivel;
  final DificuldadeEncontro dificuldade;
  final Sorteio<String> encontro;

  /// Quantidade jogada; nula se o encontro é solitário ou fixo.
  final RolagemQuantidade? quantidade;

  const EncontroEsgoto({
    required this.nivel,
    required this.dificuldade,
    required this.encontro,
    this.quantidade,
  });

  bool get solitario => !encontro.valor.contains('(');

  @override
  String get titulo => encontro.valor;

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Nível do grupo', nivel.rotulo),
    _campo('Dificuldade', dificuldade.rotulo),
    _sorteio('Encontro', encontro),
    if (quantidade != null) _campo('Quantidade', '$quantidade'),
    if (solitario) _campo('Quantidade', 'Solitário'),
  ];
}

/// Uma jogada de Reconhecimento de Galerias (Tabela 2.13) com o
/// desdobramento na Tabela 2.14 ou 2.15.
class ReconhecimentoGaleria implements ResultadoUrbano {
  final Sorteio<EntradaReconhecimento> reconhecimento;

  /// Evento (Tabela 2.14), quando o resultado é Evento.
  final Sorteio<EventoGaleria>? evento;

  /// Cadeia de Achados ou Marcos (Tabela 2.14), na ordem jogada.
  final List<Sorteio<String>> cadeia;

  /// Característica do Marco terminado em "…", quando houver.
  final Sorteio<String>? caracteristica;

  /// Encontro, quando o resultado é Encontro.
  final EncontroEsgoto? encontro;
  final List<RolagemQuantidade> quantidades;

  const ReconhecimentoGaleria({
    required this.reconhecimento,
    this.evento,
    this.cadeia = const [],
    this.caracteristica,
    this.encontro,
    this.quantidades = const [],
  });

  String get resultado => reconhecimento.valor.resultado;

  /// Marco com a característica (ex.: "Poço abandonado há muito tempo").
  String? get marcoCompleto {
    if (resultado != 'Marco' || cadeia.isEmpty) return null;
    final marco = cadeia.last.valor;
    if (caracteristica == null) return marco;
    final base = marco.replaceAll('…', '').trim();
    final complemento = caracteristica!.valor.replaceAll('…', '').trim();
    return '$base $complemento';
  }

  @override
  String get titulo => switch (resultado) {
    'Evento' => evento!.valor.evento,
    'Achado' => cadeia.last.valor,
    'Marco' => marcoCompleto!,
    'Encontro' => encontro!.titulo,
    _ => resultado,
  };

  @override
  List<MapEntry<String, String>> campos() => [
    _sorteio(
      'Reconhecimento',
      reconhecimento,
      '${reconhecimento.valor.resultado} — '
          '${reconhecimento.valor.descricao}',
    ),
    if (evento != null) ...[
      _sorteio('Evento', evento!, evento!.valor.evento),
      _campo('Regras especiais', evento!.valor.regrasEspeciais),
    ],
    for (final s in cadeia)
      _sorteio(s.tabela.replaceFirst('Tabela 2.14 Desdobramento de ', ''), s),
    if (caracteristica != null) _sorteio('Característica', caracteristica!),
    if (marcoCompleto != null) _campo('Marco', marcoCompleto!),
    if (encontro != null) ...encontro!.campos(),
    if (quantidades.isNotEmpty) _campo('Quantidades', quantidades.join('; ')),
  ];
}

/// Tipo de telhado por Status do distrito (p. 48).
class TelhadoGerado implements ResultadoUrbano {
  final StatusDistrito status;
  final Sorteio<String> telhado;
  final String descricao;

  const TelhadoGerado({
    required this.status,
    required this.telhado,
    required this.descricao,
  });

  @override
  String get titulo => telhado.valor;

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Distrito', status.rotulo),
    _sorteio('Telhado', telhado),
    _campo('Descrição', descricao),
  ];
}
