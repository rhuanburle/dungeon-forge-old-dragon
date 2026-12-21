import 'package:flutter/material.dart';

import '../../../services/encounter_generation_service.dart';
import '../../../services/exploration/clima_ermos.dart';
import '../../../services/exploration/dia_nos_ermos.dart';
import '../../../services/exploration/jornada_ermos.dart';
import '../../../services/sessao_service.dart';
import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/exploration_enums.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/duas_colunas.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import '../encounters/encounters_documento.dart';
import '../../../services/exploration/achados.dart';
import '../../../services/exploration/animais_em_viagem.dart';
import 'ermos_documento.dart';
import 'widgets/diario_hex.dart';
import 'widgets/ficha_achado.dart';
import 'widgets/painel_animais.dart';
import 'widgets/painel_do_dia.dart';
import 'widgets/painel_hex.dart';
import 'widgets/painel_jornada.dart';

class ErmosPage extends StatefulWidget {
  const ErmosPage({super.key});

  @override
  State<ErmosPage> createState() => _ErmosPageState();
}

class _ErmosPageState extends State<ErmosPage> {
  static const _limiteDiario = 12;

  final _gerador = GeradorDeAchados();

  HexTerrain _terreno = HexTerrain.forest;
  bool _selvagem = true;
  bool _comRio = false;

  /// Último Hex explorado, mesmo quando não revelou nada.
  HexExplorado? _hexAtual;

  /// O que está na ficha: vem de uma exploração ou de um atalho.
  Achado? _achado;

  final List<HexExplorado> _diario = [];
  int _contador = 0;

  /// Viagem de Hex em Hex (Guia Ermos p.19-24 e 45-47).
  final _jornada = JornadaErmos();
  final _encontros = EncounterGenerationService();
  final _clima = ClimaErmos();
  final _sobrevivencia = SobrevivenciaErmos();
  final _animais = AnimaisEmViagem();
  DiaDeViagem _dia = DiaDeViagem();
  String? _avisoJornada;

  /// Hex já sorteado que o grupo não teve pontos para entrar: é o mesmo
  /// quando o dia recomeça.
  PassoDaJornada? _pendente;

  static const _chaveSessao = 'ermos';

  @override
  void initState() {
    super.initState();
    final guardada = SessaoService.instance.ler(_chaveSessao);
    if (guardada != null && !_restaurar(guardada)) {
      SessaoService.instance.guardarAnterior(_chaveSessao);
    }
  }

  /// Toda mudança passa por aqui; o diário é guardado junto, para voltar se
  /// a página recarregar.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    SessaoService.instance.gravar(_chaveSessao, _toJson());
  }

  /// O Hex e o achado abertos vão como posição no diário quando estão lá,
  /// para continuarem sendo o mesmo objeto ao voltar.
  Map<String, dynamic> _toJson() {
    final hexNoDiario = _diario.indexWhere((h) => identical(h, _hexAtual));
    final achadoNoDiario = _diario.indexWhere(
      (h) => h.achado != null && identical(h.achado, _achado),
    );
    return {
      'terreno': _terreno.name,
      'selvagem': _selvagem,
      'comRio': _comRio,
      'contador': _contador,
      'diario': [for (final h in _diario) h.toJson()],
      'hexNoDiario': hexNoDiario,
      'hex': hexNoDiario < 0 ? _hexAtual?.toJson() : null,
      'achadoNoDiario': achadoNoDiario,
      'achado': achadoNoDiario < 0 ? _achado?.toJson() : null,
      'dia': _dia.toJson(),
      'pendente': _pendente?.toJson(),
      'avisoJornada': _avisoJornada,
    };
  }

  /// Falso se a sessão não deu para montar.
  bool _restaurar(Map<String, dynamic> j) {
    try {
      Map<String, dynamic> mapa(dynamic o) =>
          Map<String, dynamic>.from(o as Map);
      final diario = [
        for (final h in j['diario'] as List) HexExplorado.fromJson(mapa(h)),
      ];
      final hexNoDiario = j['hexNoDiario'] as int;
      final achadoNoDiario = j['achadoNoDiario'] as int;
      final hex = hexNoDiario >= 0
          ? diario[hexNoDiario]
          : (j['hex'] == null ? null : HexExplorado.fromJson(mapa(j['hex'])));
      final achado = achadoNoDiario >= 0
          ? diario[achadoNoDiario].achado
          : (j['achado'] == null ? null : Achado.fromJson(mapa(j['achado'])));
      _terreno = HexTerrain.values.byName(j['terreno'] as String);
      _selvagem = j['selvagem'] as bool;
      _comRio = j['comRio'] as bool;
      _contador = j['contador'] as int;
      _diario
        ..clear()
        ..addAll(diario);
      _hexAtual = hex;
      _achado = achado;
      if (j['dia'] case final Map<dynamic, dynamic> dia) {
        _dia = DiaDeViagem.fromJson(mapa(dia));
      }
      _pendente = j['pendente'] == null
          ? null
          : PassoDaJornada.fromJson(mapa(j['pendente']));
      _avisoJornada = j['avisoJornada'] as String?;
      return true;
    } catch (erro) {
      debugPrint('Sessão dos Ermos ilegível: $erro');
      return false;
    }
  }

  final _chaveResultado = GlobalKey();

  /// Colunas uma sobre a outra (tela estreita): o resultado fica abaixo
  /// dos controles, fora da vista.
  bool _empilhado = false;

  /// Na tela estreita, rola até o resultado novo.
  void _mostrarResultado() {
    if (!_empilhado) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final alvo = _chaveResultado.currentContext;
      if (alvo == null || !alvo.mounted) return;
      Scrollable.ensureVisible(
        alvo,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _explorar() {
    final hex = _gerador.explorar(
      numero: ++_contador,
      terreno: _terreno,
      selvagem: _selvagem,
      comRio: _comRio,
      paisagem: _jornada.paisagem(_terreno),
    );
    setState(() {
      _hexAtual = hex;
      _achado = hex.achado;
      _diario.insert(0, hex);
      if (_diario.length > _limiteDiario) _diario.removeLast();
    });
    _mostrarResultado();
  }

  /// Entra no próximo Hex: Tabela 4.2, navegação, custo em pontos de
  /// jornada, teste de encontro (Tabela 3.1) e o Teste de Explorar
  /// gratuito (p.45-46).
  void _seguirViagem() {
    final d = _dia;
    // O Hex em que o grupo parou é o mesmo, mas a navegação é testada
    // agora, com as condições de agora.
    final pendente = _pendente;
    final passo = pendente != null
        ? pendente.comNavegacao(_jornada.navegar(pendente.terreno, d))
        : _jornada.seguir(
            atual: _terreno,
            clima: d.clima,
            perigo: d.perigo,
            caminho: d.caminho,
            marcha: d.marcha,
            navegacaoLivre: d.navegacaoLivre,
            nevoeiro: d.navegacaoFechada,
            semLuz: d.semLuz,
            noite: d.noite,
          );
    final custo = JornadaErmos.custo(
      passo.terreno,
      caminho: d.caminho,
      marcha: d.marcha,
    );
    final entrada = JornadaErmos.entrada(
      atual: _terreno,
      destino: passo.terreno,
      custo: custo,
      dia: d,
    );
    final String? aviso = switch (entrada) {
      EntradaNoHex.entra => null,
      EntradaNoHex.costa =>
        '${passo.textoDoHex} A pé o grupo para na costa: no oceano só '
            'se entra de barco. Escolha outro rumo.',
      EntradaNoHex.alemDoDia =>
        'Entrar ${noTerreno(passo.terreno)} custa '
            '${pontosLegiveis(custo!)}, mais que os ${d.pontosDoDia} pontos '
            'de um dia inteiro. Marcha, trilha ou estrada baixam o custo; '
            'senão, escolha outro rumo.',
      EntradaNoHex.amanha =>
        'Entrar ${noTerreno(passo.terreno)} custa '
            '${pontosLegiveis(custo!)} e restam '
            '${pontosLegiveis(d.restante)}. O grupo para neste Hex até o '
            'próximo dia.',
    };
    if (aviso != null) {
      // Só o Hex de amanhã fica guardado; os outros pedem outro rumo.
      setState(() {
        _pendente = entrada == EntradaNoHex.amanha ? passo : null;
        _avisoJornada = aviso;
      });
      return;
    }
    final linhas = <String>[passo.textoDoHex];
    if (passo.navegacao case final n?) linhas.add('Navegação ${d.navegar(n)}');
    if (custo == null) {
      linhas.add('De barco no oceano: a Tabela 2.2 não cobra pontos.');
    } else {
      d.gastar(custo, emMarcha: d.marcha);
      linhas.add(
        'Custo: ${pontosLegiveis(custo)} '
        '${custo == 1 ? 'ponto' : 'pontos'} de jornada; '
        'restam ${pontosLegiveis(d.restante)}.',
      );
    }
    linhas.add(_testeDeEncontro(passo.terreno, passo.perigo));
    if (d.motivoDaExaustao case final motivo?) linhas.add(motivo);
    final hex = _gerador.explorar(
      numero: ++_contador,
      terreno: passo.terreno,
      selvagem: _selvagem,
      comRio: _comRio,
      jornada: linhas,
      paisagem: _jornada.paisagem(passo.terreno),
    );
    setState(() {
      _pendente = null;
      d.pescasNoHex = 0;
      _avisoJornada = null;
      _terreno = passo.terreno;
      d.perigo = passo.perigo;
      _hexAtual = hex;
      _achado = hex.achado;
      _diario.insert(0, hex);
      if (_diario.length > _limiteDiario) _diario.removeLast();
    });
    _mostrarResultado();
  }

  void _descansar() => setState(() {
    _avisoJornada = !_dia.descansar()
        ? 'Não há pontos para descansar hoje.'
        : _dia.descansouNaSegundaMetade
        ? 'O grupo descansou e a exaustão passa.'
        : 'O grupo descansou antes da metade dos pontos: o descanso do dia '
              'ainda falta.';
  });

  /// Reorienta no Hex atual: o redutor é o do terreno onde o grupo está.
  void _reorientar() => setState(() {
    final n = _jornada.navegar(_terreno, _dia);
    _avisoJornada = n == null
        ? 'Com guia, mapa ou marco o grupo não se perde.'
        : _dia.reorientar(n) ?? 'Não há pontos para se reorientar hoje.';
  });

  /// Teste de encontro da Tabela 3.1 no terreno e na periculosidade.
  String _testeDeEncontro(
    HexTerrain terreno,
    DangerLevel perigo, {
    String? motivo,
  }) {
    final t = JornadaErmos.terrenoDeEncontro(terreno);
    if (EncounterGenerationService.encounterCheckDie(t) == null) {
      return 'A Tabela 3.1 não tem teste de encontro no oceano.';
    }
    final teste = _encontros.checkForEncounter(terrain: t, danger: perigo);
    return '${linhaDoTeste(teste, motivo: motivo)}'
        '${teste.hasEncounter ? ' Role o encontro na seção Encontros, '
                  '${t.lugar}.' : ''}';
  }

  TempoDoDia _rolarClima() => _clima.rolar(
    clima: _dia.clima,
    estacao: _dia.estacao,
    coluna: _dia.colunaDoTempo,
    variacao: _dia.variacaoDeTemperatura,
  );

  /// Acampa: o teste de acampamento e a noite (Tabela 2.5), e o tempo do
  /// dia seguinte pela coluna que o de hoje manda.
  void _novoDia() => setState(() {
    final noite = _sobrevivencia.acampar(rangerOuDruida: _dia.rangerOuDruida);
    final lugar = JornadaErmos.terrenoDeEncontro(_terreno).lugar;
    final encontro = noite.ocorrencia == OcorrenciaDaNoite.encontro
        ? ' Role o encontro na seção Encontros, $lugar.'
        : '';
    if (_dia.tempo case final ontem?) {
      _dia.colunaDoTempo = ClimaErmos.seguinte(ontem);
    }
    _dia.novoDia();
    _dia.tempo = _rolarClima();
    _dia.registro = [
      'Noite. ${noite.texto}$encontro',
      'Tempo. ${_dia.tempo!.texto}',
    ];
    _avisoJornada = null;
  });

  /// Rola (ou rola de novo) o tempo de hoje, na coluna de hoje.
  void _rolarTempo() => setState(() {
    final tempo = _rolarClima();
    _dia.tempo = tempo;
    _dia.registro.add('Tempo. ${tempo.texto}');
  });

  /// Gasta os pontos da atividade e anota o resultado no dia.
  void _anotar(Atividade a, {String? extra}) => setState(() {
    if (a.custo > 0) _dia.gastar(a.custo, emMarcha: false);
    _dia.registro.add([a.texto, ?extra].join(' '));
  });

  /// Forragear e caçar pedem luz (p.32-33); pescar, não.
  bool get _semLuz => _dia.semLuz || _dia.noite;

  void _forragear() {
    if (_semLuz) return _semLuzParaIsso('forragear');
    _anotar(
      _sobrevivencia.forragear(
        terreno: _terreno,
        estacao: _dia.estacao,
        clima: _dia.clima,
        pessoas: _dia.pessoas,
        rastrear: _dia.rastrear,
      ),
    );
  }

  void _cacar() {
    if (_semLuz) return _semLuzParaIsso('caçar');
    final a = _sobrevivencia.cacar(
      terreno: _terreno,
      estacao: _dia.estacao,
      clima: _dia.clima,
      pessoas: _dia.pessoas,
      rastrear: _dia.rastrear,
    );
    _anotar(
      a,
      extra: a.encontroExtra
          ? _testeDeEncontro(
              _terreno,
              _dia.perigo,
              motivo: 'Teste extra pela caça',
            )
          : null,
    );
  }

  void _semLuzParaIsso(String o) => setState(
    () => _dia.registro.add(
      'Sem luz natural não dá para $o; pescar dá (p.32-35).',
    ),
  );

  void _pescar() {
    final a = _sobrevivencia.pescar(
      terreno: _terreno,
      comRio: _comRio,
      pessoas: _dia.pessoas,
      rastrear: _dia.rastrear,
      tentativasAnteriores: _dia.pescasNoHex,
    );
    if (a.custo > 0) _dia.pescasNoHex++;
    _anotar(a);
  }

  void _procurarAgua() => _anotar(
    _sobrevivencia.procurarAgua(
      terreno: _terreno,
      estacao: _dia.estacao,
      clima: _dia.clima,
      comRio: _comRio,
      rastrear: _dia.rastrear,
    ),
  );

  void _testarTemperatura() => setState(
    () => _dia.registro.add(
      _sobrevivencia.exposicao(_dia.periodosExpostos).texto,
    ),
  );

  void _testarPrivacao() => setState(
    () => _dia.registro.add(_sobrevivencia.privacao(_dia.diasDePrivacao).texto),
  );

  /// Um teste de moral por tipo de animal (Ermos p.30-31).
  void _testarMoralDosAnimais(
    MotivoDoMoral motivo,
    List<AnimalDeViagem> quais,
  ) => setState(() {
    for (final a in quais) {
      _dia.registro.add('Moral. ${_animais.testarMoral(a, motivo)}');
    }
  });

  void _gerarDireto(DiscoveryType tipo) {
    setState(() {
      _hexAtual = null;
      _achado = _gerador.gerar(tipo, _terreno, comRio: _comRio);
    });
    _mostrarResultado();
  }

  void _seguir() => setState(() => _gerador.seguir(_achado!));

  void _abrir(HexExplorado h) {
    setState(() {
      _hexAtual = h;
      _achado = h.achado;
    });
    _mostrarResultado();
  }

  Documento _documento() => ermosParaDocumento(
    _achado,
    _diario,
    explorados: _contador,
    hoje: _dia.registro,
  );

  @override
  Widget build(BuildContext context) {
    final temAlgo =
        _achado != null || _diario.isNotEmpty || _dia.registro.isNotEmpty;
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaErmos,
        recolhida: _achado != null || _diario.isNotEmpty,
        titulo: 'Ermos',
        abertura:
            'O grupo entra no Hex e procura. Uma chance em 1d6 de achar '
            'algo, e as tabelas do Guia de Campanha Ermos dizem o quê.',
        acoes: [
          FilledButton(
            onPressed: _explorar,
            child: const Text('Explorar o hexágono'),
          ),
          if (temAlgo)
            AcoesDocumento(secao: Secao.ermos, documento: _documento),
        ],
      ),
      corpo: LayoutBuilder(
        builder: (context, c) {
          final controles = Column(
            children: [
              PainelHex(
                terreno: _terreno,
                selvagem: _selvagem,
                comRio: _comRio,
                // Outro Hex de partida: o Hex em que o grupo parou não vale.
                aoMudarTerreno: (t) => setState(() {
                  _terreno = t;
                  _dia.pescasNoHex = 0;
                  _pendente = null;
                  _avisoJornada = null;
                }),
                aoMudarSelvagem: (v) => setState(() => _selvagem = v),
                aoMudarRio: (v) => setState(() => _comRio = v),
                aoExplorar: _explorar,
              ),
              const SizedBox(height: 16),
              PainelJornada(
                dia: _dia,
                aoMudar: () => setState(() {}),
                aoSeguir: _seguirViagem,
                aoDescansar: _descansar,
                aoReorientar: _reorientar,
                aoNovoDia: _novoDia,
                aviso: _avisoJornada,
              ),
              const SizedBox(height: 16),
              PainelDoDia(
                dia: _dia,
                aoMudar: () => setState(() {}),
                aoRolarTempo: _rolarTempo,
                aoForragear: _forragear,
                aoCacar: _cacar,
                aoPescar: _pescar,
                aoProcurarAgua: _procurarAgua,
                aoTestarTemperatura: _testarTemperatura,
                aoTestarPrivacao: _testarPrivacao,
              ),
              const SizedBox(height: 16),
              PainelAnimais(
                dia: _dia,
                terreno: _terreno,
                aoMudar: () => setState(() {}),
                aoTestarMoral: _testarMoralDosAnimais,
              ),
              const SizedBox(height: 16),
              GeradoresDiretos(aoGerar: _gerarDireto),
            ],
          );
          final resultado = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KeyedSubtree(key: _chaveResultado, child: _resultado()),
              if (_diario.isNotEmpty) ...[
                const SizedBox(height: 24),
                DiarioHex(
                  hexes: _diario,
                  limite: _limiteDiario,
                  aoAbrir: _abrir,
                ),
              ],
            ],
          );
          _empilhado = DuasColunas.empilha(c.maxWidth);
          return DuasColunas(
            larguraLateral: 340,
            lateralEmCima: true,
            lateral: controles,
            principal: resultado,
          );
        },
      ),
    );
  }

  Widget _resultado() {
    final achado = _achado;
    if (achado != null) {
      return FichaAchado(
        achado: achado,
        hex: identical(_hexAtual?.achado, achado) ? _hexAtual : null,
        aoSeguir: achado.curso == null || achado.encerrado ? null : _seguir,
      );
    }
    final hex = _hexAtual;
    if (hex != null) {
      return Painel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hex ${hex.numero}, ${noTerreno(hex.terreno)}',
              style: AppTheme.display(15, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text('Nada à vista', style: AppTheme.display(30)),
            const SizedBox(height: 6),
            const Fio(largura: 72),
            const SizedBox(height: 10),
            Text(
              '${hex.teste.tabela} ${hex.teste.texto}. O grupo vasculha o '
              'Hex e segue viagem sem achar nada.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (hex.paisagem case final p?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(p, style: Theme.of(context).textTheme.bodyMedium),
              ),
            for (final linha in hex.jornada)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  linha,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
          ],
        ),
      );
    }
    return Painel(
      child: Vazio(
        imagem: Ilustracoes.dados,
        texto: 'Escolha o terreno do Hex e explore.',
        acao: FilledButton(
          onPressed: _explorar,
          child: const Text('Explorar o hexágono'),
        ),
      ),
    );
  }
}
