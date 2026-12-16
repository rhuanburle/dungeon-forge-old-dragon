import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../models/encounter_generation.dart';
import '../../../services/encounter_generation_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'encounters_documento.dart';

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

  final _servico = EncounterGenerationService();

  TerrainType _terreno = TerrainType.plains;
  TerrainType _vizinho = TerrainType.any;
  DifficultyLevel _dificuldade = DifficultyLevel.challenging;
  PartyLevel _nivel = PartyLevel.beginners;
  double _ajuste = 0;

  EncounterGeneration? _atual;
  final List<EncounterGeneration> _historico = [];

  DangerLevel _periculosidade = DangerLevel.normal;
  bool _explorar = false;
  bool _cacar = false;
  List<EncounterCheck>? _testes;

  void _rolar() {
    final encontro = _servico.generateEncounter(
      EncounterGenerationRequest(
        terrainType: _terreno,
        difficultyLevel: _dificuldade,
        partyLevel: _nivel,
        quantityAdjustment: _ajuste,
        neighborTerrain: _terreno == TerrainType.oceans ? _vizinho : null,
      ),
    );
    setState(() {
      _atual = encontro;
      _historico.insert(0, encontro);
      if (_historico.length > _limiteHistorico) _historico.removeLast();
    });
  }

  void _testarHex() {
    setState(() {
      _testes = _servico.checksForHex(
        terrain: _terreno,
        danger: _periculosidade,
        exploring: _explorar,
        hunting: _cacar,
      );
    });
  }

  void _mudarTerreno(TerrainType t) => setState(() {
    _terreno = t;
    _testes = null;
  });

  Documento _documento() =>
      encontrosParaDocumento(_atual!, _historico, ajuste: _ajuste);

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaEncontros,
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
      corpo: LayoutBuilder(
        builder: (context, c) {
          final lateral = Column(
            children: [_ajustes(), const SizedBox(height: 16), _teste()],
          );
          final resultado = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _resultado(),
              if (_historico.length > 1) ...[
                const SizedBox(height: 24),
                _listaHistorico(),
              ],
            ],
          );
          if (c.maxWidth < 900) {
            return Column(
              children: [resultado, const SizedBox(height: 24), lateral],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 340, child: lateral),
              const SizedBox(width: 24),
              Expanded(child: resultado),
            ],
          );
        },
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
          const Divider(height: 32),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ajuste do número',
                  style: tema.textTheme.titleSmall,
                ),
              ),
              Text(
                _ajuste == 0 ? 'Nenhum' : porcentagem(_ajuste),
                style: AppTheme.display(16, color: AppColors.primary),
              ),
            ],
          ),
          Slider(
            value: _ajuste,
            min: -EncounterGeneration.maxAdjustment,
            max: EncounterGeneration.maxAdjustment,
            divisions: 10,
            label: porcentagem(_ajuste),
            onChanged: (v) => setState(() => _ajuste = v),
          ),
          Text(
            'O Mestre pode aumentar ou diminuir em até 50% o número sorteado. '
            'Solitários não mudam.',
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
          if (dado == null)
            Text(
              'O Guia Ermos não traz teste de encontro para '
              '${_terreno.description}.',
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
                _testes = null;
              }),
            ),
            const SizedBox(height: 8),
            _chave('O grupo explora o Hex', _explorar, (v) {
              setState(() {
                _explorar = v;
                _testes = null;
              });
            }),
            _chave('Alguém sai para caçar', _cacar, (v) {
              setState(() {
                _cacar = v;
                _testes = null;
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
    final algum = testes.any((t) => t.hasEncounter);
    return [
      const SizedBox(height: 14),
      for (final t in testes)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text.rich(
            TextSpan(
              style: tema.textTheme.bodyMedium,
              children: [
                TextSpan(text: '${t.reason.description}: ${t.dice} deu '),
                TextSpan(
                  text: '${t.roll}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: ', '),
                TextSpan(
                  text: t.hasEncounter ? 'encontro.' : 'nada.',
                  style: t.hasEncounter
                      ? AppTheme.display(16, color: AppColors.primary)
                      : null,
                ),
              ],
            ),
          ),
        ),
      const SizedBox(height: 6),
      if (algum)
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _rolar,
            child: const Text('Rolar quem aparece'),
          ),
        )
      else
        Text(
          'O dia passa sem visitas.',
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
    return _CartaoEncontro(encontro: e, ajuste: _ajuste);
  }

  Widget _listaHistorico() {
    final tema = Theme.of(context);
    final anteriores = _historico.skip(1).toList();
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
  final double ajuste;

  const _CartaoEncontro({required this.encontro, required this.ajuste});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final e = encontro;
    final estreito = MediaQuery.sizeOf(context).width < 600;

    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Encontro em ${e.terrainType.description}',
          style: AppTheme.display(15, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(e.monsterName, style: AppTheme.display(estreito ? 30 : 36)),
        const SizedBox(height: 6),
        const Fio(largura: 72),
        const SizedBox(height: 10),
        Text(
          quantidadeComAjuste(e, ajuste),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontFamily: AppFonts.body,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        if (e.quantityUnspecified)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'A tabela de Humanos não dá número. O tamanho do grupo está no '
              'Livro de Monstros.',
              style: tema.textTheme.bodySmall,
            ),
          ),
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
          const Divider(height: 32),
          LinhaFicha('Caminho das tabelas', caminhoComDados(e)),
          if (e.tableTerrain != e.terrainType)
            LinhaFicha('Tabela usada', e.tableTerrain.description),
          LinhaFicha(
            'Nível do grupo',
            '${e.partyLevel.description}, ${e.partyLevel.levelRange}',
          ),
          LinhaFicha(
            'Dificuldade',
            '${e.difficultyLevel.description}, '
                '1d${e.difficultyLevel.diceSides}',
          ),
          if (e.source != null) LinhaFicha('Fonte', e.source!),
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
            Text(e.quantityLabel, style: tema.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
