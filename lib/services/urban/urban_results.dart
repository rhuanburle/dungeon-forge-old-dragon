// services/urban/urban_results.dart
//
// Resultados dos geradores urbanos. Cada resultado traz os dados que o
// produziram, um [ResultadoUrbano.titulo] e pares rótulo/valor em
// [ResultadoUrbano.campos] para exibição.

import '../../models/ficha.dart';
import '../mesa/npc.dart';
import '../../tables/urban/evento_tables.dart';
import '../../tables/urban/galeria_tables.dart';
import '../../tables/urban/localidade_tables.dart';
import '../../tables/urban/rumor_tables.dart';
import 'dados_urbanos.dart';
import 'urban_enums.dart';

/// Contrato comum dos resultados do módulo Urbano.
abstract class ResultadoUrbano implements Ficha {}

MapEntry<String, String> _campo(String rotulo, String valor) =>
    MapEntry(rotulo, valor);

/// Campo de um sorteio: "Rótulo, 1d6: 4" → valor.
MapEntry<String, String> _sorteio(
  String rotulo,
  Sorteio<Object?> s, [
  String? valor,
]) => MapEntry('$rotulo, ${s.rolagem}', valor ?? '${s.valor}');

/// Texto com o valor tirado ao lado de cada expressão de dados, na ordem
/// em que foram roladas, por exemplo "1d4 (3) famílias de sem-teto com 3d8
/// (14) pessoas".
String _comValores(String texto, List<RolagemQuantidade> quantidades) {
  final saida = StringBuffer();
  var cursor = 0;
  for (final q in quantidades) {
    final i = texto.indexOf(q.expressao, cursor);
    if (i < 0) continue;
    final fim = i + q.expressao.length;
    saida
      ..write(texto.substring(cursor, fim))
      ..write(' (${q.total})');
    cursor = fim;
  }
  saida.write(texto.substring(cursor));
  return saida.toString();
}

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
/// considera-se que os dados caem dentro da folha (salvo o
/// [dadoForaDaFolha] indicado pelo Mestre) e os empates que o livro
/// resolve pela soma dos dados vizinhos são resolvidos pela ordem dos dados.
class CidadeGotejada extends LocalidadeGerada {
  /// Os 7 dados; o primeiro é o dado diferente.
  final List<int> dados;

  /// Dado (1 a 7) que caiu fora da folha e foi eliminado, se algum.
  final int? dadoForaDaFolha;
  @override
  final String tipo;
  @override
  final int? habitantes;
  final String calculoHabitantes;
  final List<DistritoGerado> distritos;
  final String atividade;
  final String especialidade;

  /// Maior número que se repete (p. 92), usado na Especialidade.
  final int resultadoEspecialidade;

  /// Resultado que mais se repete (empate: o mais alto), usado no
  /// Alinhamento e no Esgoto.
  final int resultadoMaisRepetido;
  final String estatutoPolitico;
  final String combinacao;
  final String governoTipico;
  final String alinhamento;
  final String muralhas;
  final int pares;
  final int impares;
  final int portoes;
  final bool esgoto;
  final List<String> notas;

  CidadeGotejada({
    required this.dados,
    this.dadoForaDaFolha,
    required this.tipo,
    required this.habitantes,
    required this.calculoHabitantes,
    required this.distritos,
    required this.atividade,
    required this.especialidade,
    required this.resultadoEspecialidade,
    required this.resultadoMaisRepetido,
    required this.estatutoPolitico,
    required this.combinacao,
    required this.governoTipico,
    required this.alinhamento,
    required this.muralhas,
    required this.pares,
    required this.impares,
    required this.portoes,
    required this.esgoto,
    this.notas = const [],
  });

  int get dadoDiferente => dados.first;

  @override
  String get titulo => tipo;

  @override
  List<MapEntry<String, String>> campos() {
    final statusPresentes = {for (final d in distritos) d.status}.toList()
      ..sort((a, b) => b.compareTo(a));
    return [
      _campo(
        'Dados, 7d6',
        dadoForaDaFolha == null
            ? dados.join(', ')
            : '${dados.join(', ')} (o dado $dadoForaDaFolha caiu fora da '
                  'folha)',
      ),
      _campo(
        'Habitantes',
        habitantes == null
            ? calculoHabitantes
            : '${_formatarNumero(habitantes!)} ($calculoHabitantes)',
      ),
      for (final d in distritos)
        _campo(
          d.dado == null
              ? 'Distrito ${d.numero}, adicional'
              : 'Distrito ${d.numero}, 1d6: ${d.dado}'
                    '${d.dadoDiferente ? ' (dado diferente)' : ''}',
          '${d.statusDistrito.rotulo}. ${d.tema}',
        ),
      for (final st in statusPresentes)
        _campo(StatusDistrito.deValor(st).rotulo, descricaoStatusDistrito[st]!),
      _campo('Atividade econômica, dado diferente: $dadoDiferente', atividade),
      _campo(
        'Especialidade, maior número repetido: $resultadoEspecialidade',
        especialidade,
      ),
      _campo('Estatuto político, $combinacao', estatutoPolitico),
      _campo('Governo típico', governoTipico),
      _campo(
        'Alinhamento do governo, mais repetido: $resultadoMaisRepetido',
        alinhamento,
      ),
      _campo('Muralhas, $pares pares e $impares ímpares', muralhas),
      _campo('Portões, menor dado + 1', '$portoes'),
      _campo('Esgoto', esgoto ? 'Sim, há sistema de esgoto.' : 'Não há.'),
      for (final n in notas) _campo('Nota', n),
    ];
  }
}

// ---------------------------------------------------------------------------
// NPC
// ---------------------------------------------------------------------------

/// NPC urbano: Tabela 1.2 Classe Social (p. 16), com raça, nome, aparência
/// e personalidade dos livros básicos.
class NpcUrbano implements ResultadoUrbano {
  final Sorteio<String> classeSocial;

  /// Desdobramento na coluna da classe; nulo para Condenado.
  final Sorteio<String>? ocupacao;

  /// Quem é: raça, nome, aparência e personalidade; nulo nos resultados
  /// montados à mão.
  final NpcCompleto? pessoa;

  const NpcUrbano({required this.classeSocial, this.ocupacao, this.pessoa});

  /// Ocupação, ou a classe social quando não há desdobramento.
  String get oficio => ocupacao?.valor ?? classeSocial.valor;

  @override
  String get titulo =>
      pessoa == null ? oficio : '${pessoa!.titulo}, ${oficio.toLowerCase()}';

  @override
  List<MapEntry<String, String>> campos() => [
    _sorteio('Classe social', classeSocial),
    if (ocupacao != null) _sorteio('Ocupação', ocupacao!),
    ...?pessoa?.campos(),
  ];
}

// ---------------------------------------------------------------------------
// Rumores, Sussurros e Quadro de Anúncios
// ---------------------------------------------------------------------------

/// Rumor Tradicional (p. 19) com o teste de Verdadeiro ou Falso.
class RumorGerado implements ResultadoUrbano {
  final Sorteio<String> rumor;

  /// 1d6 do teste: 1–2 indica rumor falso. Nulo quando o rumor já vem
  /// confirmado (o prêmio de quem vence uma briga de taverna, p. 75).
  final int? dadoVeracidade;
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
    if (dadoVeracidade case final d?)
      _campo('Verdadeiro ou falso, 1d6: $d', falso ? 'Falso' : 'Verdadeiro')
    else
      _campo('Verdadeiro ou falso', 'Verdadeiro, confirmado.'),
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
    MapEntry('Pista 1, sujeito', sujeito),
    MapEntry('Pista 2, facção', faccao1),
    MapEntry('Pista 3, ação', acao),
    MapEntry('Pista 4, alvo', alvo),
    MapEntry('Pista 5, facção', faccao2),
    MapEntry('Pista 6, motivo', motivo),
    MapEntry('Pista 7, reviravolta', reviravolta),
    MapEntry('Pista 8, consequência', consequencia),
    MapEntry('Pista 9, fonte', fonte),
    MapEntry('Pista 10, origem', origem),
  ];

  /// Frase completa, conhecida apenas pelo Mestre (p. 22).
  String get fraseCompleta =>
      fraseSussurro([for (final p in pistas) p.value.resultado]);

  /// Frase entregue aos jogadores: só as Pistas 2 e 5 (Facções) aparecem
  /// (pp. 20 e 31); o resto fica vago.
  String get fraseInicial =>
      fraseSussurroInicial(faccao1.resultado, faccao2.resultado);

  /// Perguntas para as pistas que o livro deixa em aberto ("A Igreja de…").
  List<String> get lacunas => [
    for (final p in pistas)
      if (sussurroLacunas[p.value.valor] case final pergunta?)
        '${p.key}: $pergunta',
  ];

  @override
  String get titulo => 'Sussurro';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Sussurro do Mestre', fraseCompleta),
    _campo('Sussurro inicial, para os jogadores', fraseInicial),
    _campo(
      'Como usar',
      'Cada pista descoberta em missão completa o que a frase inicial deixa '
          'vago (pp. 20–22).',
    ),
    if (lacunas.isNotEmpty)
      _campo('Complete com nomes da sua cidade', lacunas.join('; ')),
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
      dadoColuna == null ? 'Coluna' : 'Coluna, 1d4: $dadoColuna',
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
    _campo('Anúncios úteis, 1d4+1', '${anuncios.length}'),
    for (final a in anuncios)
      _campo('${a.coluna.rotulo}, ${a.anuncio.rolagem}', a.anuncio.valor),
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

  /// Quantidades jogadas no texto dos Ocupantes (ex.: "2d4" = 5).
  final List<RolagemQuantidade> quantidadesOcupantes;

  /// Quantidades jogadas no texto das Coisas encontradas, ou das especiais
  /// quando houver.
  final List<RolagemQuantidade> quantidadesCoisas;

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
    this.quantidadesOcupantes = const [],
    this.quantidadesCoisas = const [],
  });

  /// Todas as quantidades jogadas, na ordem.
  List<RolagemQuantidade> get quantidades => [
    ...quantidadesOcupantes,
    ...quantidadesCoisas,
  ];

  @override
  String get titulo => encontrada
      ? (antesDoAbandono?.valor ?? 'Construção Abandonada')
      : 'Nenhuma construção abandonada encontrada';

  @override
  List<MapEntry<String, String>> campos() => [
    _campo('Distrito', status.rotulo),
    if (dadoProcura != null)
      _campo(
        'Procurando, 1d6: $dadoProcura',
        encontrada ? 'Encontrada' : 'Não encontrada',
      ),
    if (encontrada) ...[
      _campo(
        'Ocupação, 1d6: $dadoOcupacao',
        ocupada ? 'Ocupada' : 'Desocupada',
      ),
      if (ocupantes != null)
        _sorteio(
          'Ocupantes',
          ocupantes!,
          _comValores(ocupantes!.valor, quantidadesOcupantes),
        ),
      _sorteio('Andares', andares!),
      _sorteio('Antes do abandono', antesDoAbandono!),
      _sorteio('Estado geral', estadoGeral!),
      if (coisasEspeciais == null)
        _sorteio(
          'Coisas encontradas',
          coisasEncontradas!,
          _comValores(coisasEncontradas!.valor, quantidadesCoisas),
        )
      else ...[
        _sorteio('Coisas encontradas', coisasEncontradas!),
        _sorteio(
          'Coisas especiais encontradas',
          coisasEspeciais!,
          _comValores(coisasEspeciais!.valor, quantidadesCoisas),
        ),
      ],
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
        'Chance de evento, 1d10: $dadoChance',
        dadoChance! <= chanceEventoEm1d10PorStatus[status.valor]!
            ? 'Ocorre um evento'
            : 'Nenhum evento',
      ),
    if (dadoCrimeNoturno != null)
      _campo(
        'Crime noturno, 1d6: $dadoCrimeNoturno',
        dadoCrimeNoturno! <= chanceCrimeNoturnoEm1d6
            ? 'Evento ligado ao crime'
            : 'Evento não ligado ao crime',
      ),
    if (tipoDiurno != null) _sorteio('Tipo de evento', tipoDiurno!),
    if (tipo != null && tipoDiurno == null) _campo('Tipo de evento', tipo!),
    if (evento != null)
      _campo('Evento, $rolagemEvento', '${evento!.titulo}: $texto'),
    if (variacoes.isNotEmpty) _campo('Variações', variacoes.join('; ')),
    if (reiniciaTrajeto)
      _campo(
        'Trajeto',
        'Reinicie um novo trajeto: jogue de novo os eventos pelos distritos '
            'a percorrer (p. 59).',
      ),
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

/// Marco das galerias (Tabela 2.14, p. 54).
class MarcoGaleria {
  /// Marcos e, se indicado, Marcos Especiais, na ordem jogada.
  final List<Sorteio<String>> cadeia;

  /// Característica, quando o marco termina em "…".
  final Sorteio<String>? caracteristica;

  const MarcoGaleria({required this.cadeia, this.caracteristica});

  /// Ex.: "Poço abandonado há muito tempo".
  String get descricao {
    final marco = cadeia.last.valor;
    if (caracteristica == null) return marco;
    return marcoComCaracteristica(marco, caracteristica!.valor);
  }

  List<MapEntry<String, String>> campos() => [
    for (final s in cadeia)
      if (s.valor != jogueMarcosEspeciais)
        _sorteio(
          s.tabela.contains('Especiais') ? 'Marco especial' : 'Marco',
          s,
          s.valor.replaceAll('…', '').trim(),
        )
      else
        _campo('Marco, ${s.rolagem}', 'Marco especial'),
    if (caracteristica != null)
      _sorteio('Característica', caracteristica!, descricao),
  ];
}

/// Enxurrada nas galerias (p. 50).
class EnxurradaGaleria {
  /// 1d2 turnos de duração.
  final int turnos;

  /// Marco aleatório onde a água escoa e a enxurrada termina.
  final MarcoGaleria marco;

  const EnxurradaGaleria({required this.turnos, required this.marco});
}

/// Uma jogada de Reconhecimento de Galerias (Tabela 2.13) com o
/// desdobramento na Tabela 2.14 ou 2.15.
class ReconhecimentoGaleria implements ResultadoUrbano {
  final Sorteio<EntradaReconhecimento> reconhecimento;

  /// Nível da água no começo do reconhecimento (pp. 49–50).
  final NivelDaAgua nivelDaAgua;

  /// Nível da água depois do evento; igual a [nivelDaAgua] se nada mudou.
  final NivelDaAgua nivelDaAguaDepois;

  /// Evento (Tabela 2.14), quando o resultado é Evento.
  final Sorteio<EventoGaleria>? evento;

  /// Enxurrada causada pelo evento (subida além do Pescoço ou Evento 7).
  final EnxurradaGaleria? enxurrada;

  /// Cadeia de Achados ou Marcos (Tabela 2.14), na ordem jogada.
  final List<Sorteio<String>> cadeia;

  /// Característica do Marco terminado em "…", quando houver.
  final Sorteio<String>? caracteristica;

  /// Encontro, quando o resultado é Encontro.
  final EncontroEsgoto? encontro;
  final List<RolagemQuantidade> quantidades;

  /// O grupo estava perdido no começo do reconhecimento (p. 52).
  final bool perdidos;

  /// O grupo segue perdido depois: um "Perdido!" ou uma Enxurrada o
  /// perdem, e só um Acesso novo o tira dessa situação.
  final bool perdidosDepois;

  const ReconhecimentoGaleria({
    required this.reconhecimento,
    this.nivelDaAgua = NivelDaAgua.tibia,
    NivelDaAgua? nivelDaAguaDepois,
    this.evento,
    this.enxurrada,
    this.cadeia = const [],
    this.caracteristica,
    this.encontro,
    this.quantidades = const [],
    this.perdidos = false,
    bool? perdidosDepois,
  }) : nivelDaAguaDepois = nivelDaAguaDepois ?? nivelDaAgua,
       perdidosDepois = perdidosDepois ?? perdidos;

  String get resultado => reconhecimento.valor.resultado;

  /// Marco com a característica (ex.: "Poço abandonado há muito tempo").
  String? get marcoCompleto {
    if (resultado != 'Marco' || cadeia.isEmpty) return null;
    return MarcoGaleria(
      cadeia: cadeia,
      caracteristica: caracteristica,
    ).descricao;
  }

  /// Turnos gastos neste reconhecimento pelo nível da água (pp. 49–51).
  int get turnos => turnosPorReconhecimento[nivelDaAgua.rotulo]!;

  static const _rotulosAchados = {
    'Achados sem Valor': 'Achado sem valor',
    'Achados Úteis': 'Achado útil',
    'Achados Valiosos': 'Achado valioso',
  };

  @override
  String get titulo => switch (resultado) {
    'Evento' => evento!.valor.evento,
    'Achado' => cadeia.last.valor,
    'Marco' => marcoCompleto!,
    'Encontro' => encontro!.titulo,
    _ => resultado,
  };

  @override
  List<MapEntry<String, String>> campos() {
    final resolvido = const {
      'Evento',
      'Achado',
      'Marco',
      'Encontro',
    }.contains(resultado);
    return [
      _sorteio(
        'Reconhecimento',
        reconhecimento,
        resolvido ? resultado : _comDescricao(),
      ),
      _campo(
        'Tempo',
        turnos == 1
            ? '1 turno (10 minutos)'
            : '$turnos turnos, com água '
                  '${nivelDaAgua == NivelDaAgua.pescoco ? 'no pescoço' : 'na cintura'}',
      ),
      if (evento != null) ...[
        _sorteio('Evento', evento!, evento!.valor.evento),
        if (evento!.valor.regrasEspeciais != _sequenciaNivel)
          _campo('Regras especiais', _regrasDoEvento),
      ],
      if (enxurrada != null) ...[
        _campo(
          'Enxurrada',
          '${efeitoNivelDeAgua['Enxurrada']} Dura ${enxurrada!.turnos} '
              'turno${enxurrada!.turnos > 1 ? 's' : ''} (1d2) e termina '
              'num marco, onde a água escoa até o nível seco. Depois dela, '
              'os personagens estão perdidos.',
        ),
        _campo('Onde a enxurrada termina', enxurrada!.marco.descricao),
      ],
      for (final s in cadeia)
        if (resultado == 'Achado')
          if (s.valor == jogueAchadosUteis || s.valor == jogueAchadosValiosos)
            _campo(
              '${_rotuloAchado(s)}, ${s.rolagem}',
              s.valor == jogueAchadosUteis
                  ? 'Leva a um achado útil'
                  : 'Leva a um achado valioso',
            )
          else
            _sorteio(_rotuloAchado(s), s),
      if (resultado == 'Marco')
        ...MarcoGaleria(
          cadeia: cadeia,
          caracteristica: caracteristica,
        ).campos(),
      if (encontro != null) ...encontro!.campos(),
      if (quantidades.isNotEmpty) _campo('Quantidades', quantidades.join('; ')),
      _campo(
        'Nível da água',
        nivelDaAguaDepois == nivelDaAgua
            ? nivelDaAgua.rotulo
            : '${nivelDaAgua.rotulo} para ${nivelDaAguaDepois.rotulo}',
      ),
      _campo('Efeito da água', efeitoNivelDeAgua[nivelDaAguaDepois.rotulo]!),
      if (perdidosDepois)
        _campo(
          'Perdidos',
          'Não sabem voltar ao acesso de entrada. O reconhecimento só acaba '
              'quando acharem um acesso novo, e ele não vira Atalho (p. 52).',
        )
      else if (perdidos)
        _campo('Perdidos', 'Não mais: acharam um acesso novo.'),
    ];
  }

  /// Regras do evento. Perdidos, o grupo não tem como voltar ao acesso de
  /// entrada (p. 52) e segue reconhecendo.
  String get _regrasDoEvento {
    final regras = evento!.valor.regrasEspeciais;
    if (!perdidos) return regras;
    return regras
        .replaceFirst(
          'Voltem ao acesso de entrada ou rolem outro turno de '
              'Reconhecimento.',
          'Perdidos, rolem outro turno de Reconhecimento.',
        )
        .replaceFirst(
          'Voltem ao acesso de entrada.',
          'Perdidos, não há como voltar: rolem outro turno de '
              'Reconhecimento.',
        );
  }

  static const _sequenciaNivel = 'Seco > Tíbia > Cintura > Pescoço > Enxurrada';

  String _comDescricao() {
    var d = reconhecimento.valor.descricao;
    // Quem estava perdido não descobre atalho no acesso novo (p. 52).
    if (resultado == 'Acesso' && perdidos) {
      d = d.replaceFirst(
        'o grupo ganhou um Atalho.',
        'sem Atalho, porque o grupo estava perdido.',
      );
    }
    if (!d.endsWith('.')) d = '$d.';
    return resultado.endsWith('!') ? '$resultado $d' : '$resultado. $d';
  }

  String _rotuloAchado(Sorteio<String> s) {
    for (final e in _rotulosAchados.entries) {
      if (s.tabela.contains(e.key)) return e.value;
    }
    return 'Achado';
  }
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
