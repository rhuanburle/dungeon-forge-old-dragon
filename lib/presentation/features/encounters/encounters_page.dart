import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/aproximacao.dart';
import '../../../models/documento.dart';
import '../../../models/encounter_generation.dart';
import '../../../services/encounter_generation_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/duas_colunas.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'cartoes_de_monstros.dart';
import 'encounters_documento.dart';
import '../../../utils/texto.dart';

class EncountersPage extends StatefulWidget {
  const EncountersPage({super.key});

  @override
  State<EncountersPage> createState() => _EncountersPageState();
}

class _EncountersPageState extends State<EncountersPage> {
  static const _limiteHistorico = 10;

  /// Terrenos que podem ser vizinhos de um Hex de oceano. "Qualquer Habitat"
  /// faz o papel de "sem vizinho": o livro manda usar a A13.9.
  static const _vizinhos = [
    TerrainType.any,
    TerrainType.plains,
    TerrainType.hills,
    TerrainType.mountains,
    TerrainType.swamps,
    TerrainType.glaciers,
    TerrainType.deserts,
    TerrainType.forests,
  ];

  static const _dificuldades = [
    DifficultyLevel.easy,
    DifficultyLevel.medium,
    DifficultyLevel.challenging,
  ];

  /// O livro deixa o Mestre aumentar ou diminuir em 50% o número sorteado
  /// (Guia Ermos p. 86).
  static const _opcoesAjuste = [0.0, 0.5, -0.5];

  final _servico = EncounterGenerationService();

  TerrainType _terreno = TerrainType.plains;
  TerrainType _vizinho = TerrainType.any;
  DifficultyLevel _dificuldade = DifficultyLevel.challenging;
  PartyLevel _nivel = PartyLevel.beginners;
  double _ajuste = 0;

  EncounterGeneration? _atual;
  final List<EncounterGeneration> _historico = [];

  /// Distância, surpresa e reação de cada encontro do histórico.
  final Map<EncounterGeneration, AproximacaoDoEncontro> _aproximacoes =
      Map.identity();

  /// Tesouro carregado de cada encontro do histórico, rolado uma vez.
  final Map<EncounterGeneration, String?> _tesouros = Map.identity();

  DangerLevel _periculosidade = DangerLevel.normal;
  bool _explorar = false;
  bool _cacar = false;
  bool _barulhoOuLuz = false;
  DungeonEncounterFrequency _frequencia = DungeonEncounterFrequency.common;
  List<EncounterCheck>? _testes;

  /// Encontro rolado para cada teste positivo, na posição do teste.
  final Map<int, EncounterGeneration> _encontrosDosTestes = {};

  EncounterGenerationRequest _pedido() => EncounterGenerationRequest(
    terrainType: _terreno,
    difficultyLevel: _dificuldade,
    partyLevel: _nivel,
    quantityAdjustment: _ajuste,
    neighborTerrain: _terreno == TerrainType.oceans ? _vizinho : null,
  );

  void _guardar(List<EncounterGeneration> novos) {
    for (final e in novos.reversed) {
      _historico.insert(0, e);
      _aproximacoes[e] = _servico.rollApproach(e.terrainType);
      _tesouros[e] = _servico.rollCarriedTreasure(e);
    }
    while (_historico.length > _limiteHistorico) {
      final saiu = _historico.removeLast();
      _aproximacoes.remove(saiu);
      _tesouros.remove(saiu);
    }
    _atual = novos.first;
  }

  void _rolar() {
    final encontro = _servico.generateEncounter(_pedido());
    setState(() => _guardar([encontro]));
  }

  void _testarHex() {
    setState(() {
      _encontrosDosTestes.clear();
      _testes = _terreno == TerrainType.subterranean
          ? [
              _servico.checkDungeon(
                noiseOrLight: _barulhoOuLuz,
                frequency: _frequencia,
              ),
            ]
          : _servico.checksForHex(
              terrain: _terreno,
              danger: _periculosidade,
              exploring: _explorar,
              hunting: _cacar,
            );
    });
  }

  /// Um encontro para cada teste que deu encontro.
  void _rolarDosTestes() {
    final testes = _testes!;
    final encontros = _servico.encountersForChecks(testes, _pedido());
    final positivos = [
      for (var i = 0; i < testes.length; i++)
        if (testes[i].hasEncounter) i,
    ];
    setState(() {
      _encontrosDosTestes
        ..clear()
        ..addAll({
          for (var k = 0; k < positivos.length; k++) positivos[k]: encontros[k],
        });
      _guardar(encontros);
    });
  }

  void _limparTestes() {
    _testes = null;
    _encontrosDosTestes.clear();
  }

  void _mudarTerreno(TerrainType t) => setState(() {
    _terreno = t;
    _limparTestes();
  });

  Documento _documento() => encontrosParaDocumento(
    _atual!,
    _historico,
    testes: _testes,
    encontrosDosTestes: _encontrosDosTestes,
    aproximacao: _aproximacoes[_atual],
    tesouro: _tesouros[_atual],
  );

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaEncontros,
        recolhida: _atual != null,
        titulo: 'Encontros',
        abertura:
            'Quem cruza o caminho do grupo: o terreno escolhe a tabela e o '
            'nível do grupo escolhe a coluna, como no Apêndice C do Guia de '
            'Campanha Ermos.',
        acoes: [
          FilledButton(onPressed: _rolar, child: const Text('Rolar encontro')),
          if (_atual != null)
            AcoesDocumento(secao: Secao.encontros, documento: _documento),
        ],
      ),
      corpo: DuasColunas(
        larguraLateral: 340,
        lateral: Column(
          children: [_ajustes(), const SizedBox(height: 16), _teste()],
        ),
        principal: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resultado(),
            if (_historico.length > 1) ...[
              const SizedBox(height: 24),
              _listaHistorico(),
            ],
            const SizedBox(height: 24),
            const TituloSecao(
              'Monstros do Livro III',
              subtitulo: 'Para mudar um monstro ou achar outro.',
            ),
            const Grade(
              children: [CartaoSeletorDeMonstro(), CartaoEspecializacao()],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ajustes
  // ---------------------------------------------------------------------------

  Widget _ajustes() {
    final tema = Theme.of(context);
    return Painel(
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Ajustes',
            subtitulo: 'Valem a partir da próxima rolagem.',
          ),
          Seletor<TerrainType>(
            rotulo: 'Terreno',
            valor: _terreno,
            opcoes: TerrainType.values,
            nome: (t) => t.description,
            aoMudar: _mudarTerreno,
          ),
          if (_terreno == TerrainType.oceans) ...[
            const SizedBox(height: 10),
            Seletor<TerrainType>(
              rotulo: 'Terreno vizinho',
              valor: _vizinho,
              opcoes: _vizinhos,
              nome: (t) => t == TerrainType.any
                  ? 'Nenhum, usar Qualquer Habitat'
                  : t.description,
              aoMudar: (v) => setState(() => _vizinho = v),
            ),
            const SizedBox(height: 6),
            Text(
              'O mar não tem tabela própria. Use a do terreno vizinho ou a de '
              'Qualquer Habitat.',
              style: tema.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          if (_terreno == TerrainType.extraplanar)
            Text(
              'Fora deste plano a tabela usa sempre 1d8, e o nível do grupo '
              'escolhe a coluna.',
              style: tema.textTheme.bodySmall,
            )
          else
            Seletor<DifficultyLevel>(
              rotulo: 'Dificuldade da tabela',
              valor: _dificuldade,
              opcoes: _dificuldades,
              nome: (d) => '${d.description}, 1d${d.diceSides}',
              aoMudar: (v) => setState(() => _dificuldade = v),
            ),
          const SizedBox(height: 10),
          Seletor<PartyLevel>(
            rotulo: 'Nível do grupo',
            valor: _nivel,
            opcoes: PartyLevel.values,
            nome: (l) => '${l.description}, ${l.levelRange}',
            aoMudar: (v) => setState(() => _nivel = v),
          ),
          const SizedBox(height: 10),
          Seletor<double>(
            rotulo: 'Número sorteado',
            valor: _ajuste,
            opcoes: _opcoesAjuste,
            nome: (a) => a == 0
                ? 'Como saiu no dado'
                : a > 0
                ? '50% a mais'
                : '50% a menos',
            aoMudar: (v) => setState(() => _ajuste = v),
          ),
          const SizedBox(height: 6),
          Text(
            'O Mestre pode aumentar ou diminuir em 50% a quantidade sorteada '
            'no dado. Solitários e grupos de humanos não mudam.',
            style: tema.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Teste de encontro (Tabela 3.1)
  // ---------------------------------------------------------------------------

  Widget _teste() {
    final tema = Theme.of(context);
    final dado = EncounterGenerationService.encounterCheckDie(_terreno);
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('O encontro acontece?'),
          if (_terreno == TerrainType.subterranean) ...[
            Text(
              'Na masmorra, 1 chance em 1d6. Onde os encontros são comuns, '
              'teste a cada 2 turnos; incomuns, a cada 3; raros, a cada 4. '
              'Barulho alto ou luz de tocha, fogueira ou lanterna sobe para '
              '1-2.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Seletor<DungeonEncounterFrequency>(
              rotulo: 'Encontros',
              valor: _frequencia,
              opcoes: DungeonEncounterFrequency.values,
              nome: (f) => '${f.description}, a cada ${f.turns} turnos',
              aoMudar: (v) => setState(() {
                _frequencia = v;
                _limparTestes();
              }),
            ),
            const SizedBox(height: 8),
            _chave('Barulho alto ou luz acesa', _barulhoOuLuz, (v) {
              setState(() {
                _barulhoOuLuz = v;
                _limparTestes();
              });
            }),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _testarHex,
                child: Text('Testar os ${_frequencia.turns} turnos'),
              ),
            ),
            if (_testes != null) ..._resultadoTestes(_testes!),
          ] else if (dado == null)
            Text(
              'A Tabela 3.1 não dá chance de encontro ${_terreno.lugar}. '
              'Teste com o dado do terreno mais parecido com o lugar onde o '
              'grupo está.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            )
          else ...[
            Text(
              'Tabela 3.1: um teste ao entrar no Hex, mais um ao explorar e '
              'outro ao caçar.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Seletor<DangerLevel>(
              rotulo: 'Periculosidade do Hex',
              valor: _periculosidade,
              opcoes: DangerLevel.values,
              nome: (p) => '${p.description}, ${_chances(p, dado)}',
              aoMudar: (v) => setState(() {
                _periculosidade = v;
                _limparTestes();
              }),
            ),
            const SizedBox(height: 8),
            _chave('O grupo explora o Hex', _explorar, (v) {
              setState(() {
                _explorar = v;
                _limparTestes();
              });
            }),
            _chave('Alguém sai para caçar', _cacar, (v) {
              setState(() {
                _cacar = v;
                _limparTestes();
              });
            }),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _testarHex,
                child: const Text('Testar o Hex'),
              ),
            ),
            if (_testes != null) ..._resultadoTestes(_testes!),
          ],
        ],
      ),
    );
  }

  String _chances(DangerLevel p, int dado) => p.chances == 1
      ? '1 chance em 1d$dado'
      : '1-${p.chances} chances em 1d$dado';

  List<Widget> _resultadoTestes(List<EncounterCheck> testes) {
    final tema = Theme.of(context);
    final positivos = testes.where((t) => t.hasEncounter).length;
    final rolados = _encontrosDosTestes.isNotEmpty;
    return [
      const SizedBox(height: 14),
      for (var i = 0; i < testes.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  style: tema.textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text:
                          '${testes[i].reasonLabel}: '
                          '${testes[i].dice} deu ',
                    ),
                    TextSpan(
                      text: '${testes[i].roll}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ', '),
                    TextSpan(
                      text: testes[i].hasEncounter ? 'encontro.' : 'nada.',
                      style: testes[i].hasEncounter
                          ? AppTheme.display(16, color: AppColors.primary)
                          : null,
                    ),
                  ],
                ),
              ),
              if (_encontrosDosTestes[i] case final e?)
                InkWell(
                  onTap: () => setState(() => _atual = e),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12, top: 2),
                    child: Text(
                      'Aparece: ${e.monsterName}, ${quantidadeNaFrase(e)}.',
                      style: tema.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      const SizedBox(height: 6),
      if (positivos > 0 && !rolados)
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _rolarDosTestes,
            child: Text(
              positivos == 1
                  ? 'Rolar quem aparece'
                  : 'Rolar os $positivos encontros',
            ),
          ),
        )
      else if (positivos == 0)
        Text(
          _terreno == TerrainType.subterranean
              ? 'Os corredores seguem quietos.'
              : 'O dia passa sem visitas.',
          style: tema.textTheme.bodySmall?.copyWith(
            fontStyle: FontStyle.italic,
          ),
        ),
    ];
  }

  Widget _chave(String titulo, bool valor, ValueChanged<bool> aoMudar) {
    return Row(
      children: [
        Expanded(
          child: Text(titulo, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Switch(value: valor, onChanged: aoMudar),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Resultado
  // ---------------------------------------------------------------------------

  Widget _resultado() {
    final e = _atual;
    if (e == null) {
      return Painel(
        child: Vazio(
          imagem: Ilustracoes.dados,
          texto: 'Escolha o terreno e o nível do grupo, depois role.',
          acao: FilledButton(
            onPressed: _rolar,
            child: const Text('Rolar encontro'),
          ),
        ),
      );
    }
    return _CartaoEncontro(
      encontro: e,
      aproximacao: _aproximacoes[e],
      tesouro: _tesouros[e],
    );
  }

  Widget _listaHistorico() {
    final tema = Theme.of(context);
    final anteriores = _historico.where((e) => !identical(e, _atual)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloSecao(
          'Nesta sessão',
          trailing: Text(
            'Os últimos $_limiteHistorico ficam aqui.',
            style: tema.textTheme.bodySmall,
          ),
        ),
        Painel(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            children: [
              for (var i = 0; i < anteriores.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _LinhaHistorico(
                  encontro: anteriores[i],
                  aoAbrir: () => setState(() => _atual = anteriores[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CartaoEncontro extends StatelessWidget {
  final EncounterGeneration encontro;
  final AproximacaoDoEncontro? aproximacao;

  /// Tesouro carregado, já rolado.
  final String? tesouro;

  const _CartaoEncontro({
    required this.encontro,
    this.aproximacao,
    this.tesouro,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final e = encontro;
    final estreito = MediaQuery.sizeOf(context).width < 600;

    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Encontro ${e.terrainType.lugar}',
          style: AppTheme.display(15, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(e.monsterName, style: AppTheme.display(estreito ? 30 : 36)),
        const SizedBox(height: 6),
        const Fio(largura: 72),
        const SizedBox(height: 10),
        Text(
          quantidadeComAjuste(e),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: AppFonts.body,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        if (e.isGroup) ...[
          const SizedBox(height: 6),
          for (final m in e.group)
            Text(m.label, style: tema.textTheme.bodyMedium),
          if (e.groupCamp != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Num acampamento seriam ${acampamentoLegivel(e)}.',
                style: tema.textTheme.bodySmall,
              ),
            ),
        ],
      ],
    );

    return Painel(
      destaque: true,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (estreito) ...[
            Center(
              child: Ilustracao(vinhetaDoTerreno(e.terrainType), height: 120),
            ),
            const SizedBox(height: 12),
            texto,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: texto),
                const SizedBox(width: 16),
                Ilustracao(
                  vinhetaDoTerreno(e.terrainType),
                  width: 170,
                  height: 140,
                ),
              ],
            ),
          if (aproximacao case final a?) ...[
            const Divider(height: 32),
            LinhaFicha('Distância', a.distancia),
            LinhaFicha('Surpresa', a.surpresa),
            LinhaFicha('Reação', a.reacaoTexto),
          ],
          if (e.xpLabel != null || tesouro != null || e.lairTreasure != null)
            const Divider(height: 32),
          if (e.xpLabel case final xp?) LinhaFicha('XP', xp),
          if (tesouro case final t?) LinhaFicha('Tesouro carregado', t),
          if (e.lairTreasure case final c?) LinhaFicha('Tesouro do covil', c),
          const Divider(height: 32),
          LinhaFicha('Caminho das tabelas', ajustarTexto(caminhoComDados(e))),
          if (e.tableTerrain != e.terrainType)
            LinhaFicha('Tabela usada', e.tableTerrain.description),
          LinhaFicha(
            'Nível do grupo',
            '${e.partyLevel.description}, ${e.partyLevel.levelRange}',
          ),
          LinhaFicha(
            e.usesDifficulty ? 'Dificuldade' : 'Dado da tabela',
            dadoDaTabela(e),
          ),
          if (e.source != null) LinhaFicha('Fonte', ajustarTexto(e.source!)),
          if (e.bookReference != null) LinhaFicha('Ficha', e.bookReference!),
        ],
      ),
    );
  }
}

class _LinhaHistorico extends StatelessWidget {
  final EncounterGeneration encontro;
  final VoidCallback aoAbrir;

  const _LinhaHistorico({required this.encontro, required this.aoAbrir});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final e = encontro;
    return InkWell(
      onTap: aoAbrir,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.monsterName, style: AppTheme.display(17)),
                  Text(
                    e.tableTerrain != e.terrainType
                        ? '${e.terrainType.description}, ${e.chainDescription}'
                        : e.chainDescription,
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(quantidadeComAjuste(e), style: tema.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
