import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../models/dungeon.dart';
import '../../../models/room.dart';
import '../../../services/dungeon_generator_refactored.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/treasure_resolver.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'dungeon_documento.dart';

class DungeonPage extends StatefulWidget {
  const DungeonPage({super.key});

  @override
  State<DungeonPage> createState() => _DungeonPageState();
}

class _DungeonPageState extends State<DungeonPage> {
  late Dungeon _dungeon;

  final _salasFixas = TextEditingController();
  final _salasMin = TextEditingController();
  final _salasMax = TextEditingController();

  bool _usarEncontros = false;
  TerrainType _terreno = TerrainType.subterranean;
  DifficultyLevel _dificuldade = DifficultyLevel.medium;
  PartyLevel _nivelGrupo = PartyLevel.beginners;

  bool _usarTesouroPorNivel = false;
  TreasureLevel _nivelTesouro = TreasureLevel.level1;

  int _salaAtual = 1;
  final Set<int> _visitadas = {1};

  @override
  void initState() {
    super.initState();
    _gerar(notificar: false);
  }

  @override
  void dispose() {
    _salasFixas.dispose();
    _salasMin.dispose();
    _salasMax.dispose();
    super.dispose();
  }

  int? _numero(TextEditingController c) {
    final v = int.tryParse(c.text.trim());
    return (v == null || v <= 0) ? null : v;
  }

  void _gerar({bool notificar = true}) {
    _dungeon = DungeonGeneratorRefactored().generate(
      level: 3,
      theme: 'Recuperar artefato',
      customRoomCount: _numero(_salasFixas),
      minRooms: _numero(_salasMin),
      maxRooms: _numero(_salasMax),
      terrainType: _usarEncontros ? _terreno : null,
      difficultyLevel: _usarEncontros ? _dificuldade : null,
      partyLevel: _usarEncontros ? _nivelGrupo : null,
      useEncounterTables: _usarEncontros,
      treasureLevel: _usarTesouroPorNivel ? _nivelTesouro : null,
      useTreasureByLevel: _usarTesouroPorNivel,
    );
    _salaAtual = 1;
    _visitadas
      ..clear()
      ..add(1);
    if (notificar) setState(() {});
  }

  /// Tesouro por nível acompanha o nível do grupo quando os encontros
  /// por terreno estão ligados.
  void _sincronizarTesouro() {
    if (!_usarEncontros) return;
    _usarTesouroPorNivel = true;
    _nivelTesouro = switch (_nivelGrupo) {
      PartyLevel.beginners => TreasureLevel.level1,
      PartyLevel.heroic => TreasureLevel.level2to3,
      PartyLevel.advanced => TreasureLevel.level6to7,
    };
  }

  void _irPara(int sala) => setState(() {
    _salaAtual = sala;
    _visitadas.add(sala);
  });

  Documento _documento() => dungeonParaDocumento(_dungeon);

  void _amostraTesouro() {
    showDialog<void>(
      context: context,
      builder: (context) {
        var amostra = TreasureResolver.resolveByLevel(_nivelTesouro);
        return StatefulBuilder(
          builder: (context, set) => AlertDialog(
            title: Text('Tesouro, ${_nivelTesouro.description}'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    amostra,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  _Formulas(_nivelTesouro),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Fechar'),
              ),
              FilledButton(
                onPressed: () => set(
                  () => amostra = TreasureResolver.resolveByLevel(_nivelTesouro),
                ),
                child: const Text('Rolar de novo'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaMasmorras,
        titulo: 'Masmorras',
        abertura:
            'Uma masmorra inteira em um clique: quem a construiu, quem mora '
            'lá agora e o que espera em cada sala. Tabelas 9.1 a 9.3 do '
            'Livro I.',
        acoes: [
          FilledButton(onPressed: _gerar, child: const Text('Nova masmorra')),
          AcoesDocumento(secao: Secao.masmorras, documento: _documento),
        ],
      ),
      corpo: LayoutBuilder(
        builder: (context, c) {
          final lateral = Column(
            children: [
              _ficha(),
              const SizedBox(height: 16),
              _ajustes(),
            ],
          );
          final salas = _salas();
          if (c.maxWidth < 900) {
            return Column(
              children: [lateral, const SizedBox(height: 24), salas],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 340, child: lateral),
              const SizedBox(width: 24),
              Expanded(child: salas),
            ],
          );
        },
      ),
    );
  }

  Widget _ficha() {
    final d = _dungeon;
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(d.type),
          LinhaFicha('Construída por', d.builderOrInhabitant),
          LinhaFicha('Estado', d.status),
          LinhaFicha('Objetivo', d.objective),
          LinhaFicha('Localização', d.location),
          LinhaFicha('Entrada', d.entry),
          LinhaFicha('Ocupantes', [d.occupant1, d.occupant2]
              .where((o) => o.trim().isNotEmpty)
              .join(' e ')),
          LinhaFicha('Líder', d.leader),
          LinhaFicha('Rumor', d.rumor1),
          const Divider(),
          Row(
            children: [
              Expanded(child: Marcador('${d.roomsCount}', 'salas')),
              Expanded(
                child: Marcador(
                  '${_visitadas.length}',
                  _visitadas.length == 1 ? 'explorada' : 'exploradas',
                ),
              ),
              Expanded(child: Marcador('$_salaAtual', 'sala atual')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ajustes() {
    final tema = Theme.of(context);
    final digitos = [FilteringTextInputFormatter.digitsOnly];
    return Painel(
      color: AppColors.surfaceLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao(
            'Ajustes',
            subtitulo: 'Em branco, o número de salas vem da tabela.',
          ),
          TextField(
            controller: _salasFixas,
            inputFormatters: digitos,
            decoration: const InputDecoration(labelText: 'Salas, número fixo'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _salasMin,
                  inputFormatters: digitos,
                  decoration: const InputDecoration(labelText: 'Mínimo'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _salasMax,
                  inputFormatters: digitos,
                  decoration: const InputDecoration(labelText: 'Máximo'),
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          _chave(
            'Ocupantes pelas tabelas de encontro',
            'Usa o terreno e o nível do grupo, Guia dos Ermos.',
            _usarEncontros,
            (v) => setState(() {
              _usarEncontros = v;
              _sincronizarTesouro();
            }),
          ),
          if (_usarEncontros) ...[
            const SizedBox(height: 12),
            Seletor<TerrainType>(
              rotulo: 'Terreno',
              valor: _terreno,
              opcoes: TerrainType.values,
              nome: (t) => t.description,
              aoMudar: (v) => setState(() => _terreno = v),
            ),
            const SizedBox(height: 10),
            Seletor<DifficultyLevel>(
              rotulo: 'Perigo',
              valor: _dificuldade,
              opcoes: DifficultyLevel.values
                  .where((d) => !d.name.startsWith('custom'))
                  .toList(),
              nome: (d) => '${d.description}, 1d${d.diceSides}',
              aoMudar: (v) => setState(() => _dificuldade = v),
            ),
            const SizedBox(height: 10),
            Seletor<PartyLevel>(
              rotulo: 'Nível do grupo',
              valor: _nivelGrupo,
              opcoes: PartyLevel.values,
              nome: (l) => '${l.description}, ${l.levelRange}',
              aoMudar: (v) => setState(() {
                _nivelGrupo = v;
                _sincronizarTesouro();
              }),
            ),
          ],
          const Divider(height: 32),
          _chave(
            'Tesouro por nível',
            'Tabela 9.3 no lugar do tesouro de cada sala.',
            _usarTesouroPorNivel,
            (v) => setState(() => _usarTesouroPorNivel = v),
          ),
          if (_usarTesouroPorNivel) ...[
            const SizedBox(height: 12),
            Seletor<TreasureLevel>(
              rotulo: 'Nível do tesouro',
              valor: _nivelTesouro,
              opcoes: TreasureLevel.values,
              nome: (l) => l.description,
              aoMudar: (v) => setState(() => _nivelTesouro = v),
            ),
            const SizedBox(height: 10),
            _Formulas(_nivelTesouro),
            const SizedBox(height: 4),
            TextButton(
              onPressed: _amostraTesouro,
              child: const Text('Rolar um tesouro de exemplo'),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _gerar,
              child: const Text('Gerar com estes ajustes'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Os ajustes valem a partir da próxima masmorra.',
              style: tema.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chave(
    String titulo,
    String nota,
    bool valor,
    ValueChanged<bool> aoMudar,
  ) {
    final tema = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: tema.textTheme.titleSmall),
              Text(nota, style: tema.textTheme.bodySmall),
            ],
          ),
        ),
        Switch(value: valor, onChanged: aoMudar),
      ],
    );
  }

  Widget _salas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TituloSecao(
          'Salas',
          trailing: Text(
            'Toque em "Estamos aqui" para marcar o avanço do grupo.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Grade(
          larguraMinima: 330,
          children: [
            for (final sala in _dungeon.rooms)
              _CartaoSala(
                sala: sala,
                entrada: sala.index == 1,
                ultima: sala.index == _dungeon.roomsCount,
                atual: sala.index == _salaAtual,
                visitada: _visitadas.contains(sala.index),
                aoMarcar: () => _irPara(sala.index),
              ),
          ],
        ),
      ],
    );
  }
}

class _Formulas extends StatelessWidget {
  final TreasureLevel nivel;
  const _Formulas(this.nivel);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinhaFicha('Peças de ouro', nivel.goldFormula),
        LinhaFicha('Peças de prata', nivel.silverFormula),
        LinhaFicha('Gemas', nivel.gemsFormula),
        LinhaFicha('Objetos de valor', nivel.valuableObjectsFormula),
        LinhaFicha('Itens mágicos', nivel.magicItemsFormula),
      ],
    );
  }
}

/// O tipo da sala às vezes já traz o detalhe entre parênteses.
bool _repete(String tipo, String detalhe) =>
    detalhe.trim().isNotEmpty &&
    tipo.toLowerCase().contains(detalhe.trim().toLowerCase());

class _CartaoSala extends StatelessWidget {
  final Room sala;
  final bool entrada;
  final bool ultima;
  final bool atual;
  final bool visitada;
  final VoidCallback aoMarcar;

  const _CartaoSala({
    required this.sala,
    required this.entrada,
    required this.ultima,
    required this.atual,
    required this.visitada,
    required this.aoMarcar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final monstros = [sala.monster1, sala.monster2]
        .where((m) => m.trim().isNotEmpty)
        .join(', ');
    final papel = entrada
        ? 'Entrada'
        : ultima
        ? 'Última sala'
        : null;

    return Painel(
      destaque: atual,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      papel == null ? 'Sala ${sala.index}' : 'Sala ${sala.index}, $papel',
                      style: AppTheme.display(
                        19,
                        color: atual ? AppColors.primary : null,
                      ),
                    ),
                    Text(sala.type, style: tema.textTheme.titleSmall),
                  ],
                ),
              ),
              Ilustracao(vinhetaDaSala(sala), width: 64, height: 64),
            ],
          ),
          const SizedBox(height: 10),
          LinhaFicha('Ar', sala.air),
          LinhaFicha('Cheiro', sala.smell),
          LinhaFicha('Som', sala.sound),
          if (!_repete(sala.type, sala.roomCommon))
            LinhaFicha('Detalhe', sala.roomCommon),
          if (!_repete(sala.type, sala.roomSpecial))
            LinhaFicha('Sala especial', sala.roomSpecial),
          if (!_repete(sala.type, sala.roomSpecial2))
            LinhaFicha('Detalhe especial', sala.roomSpecial2),
          LinhaFicha('Item', sala.item),
          LinhaFicha('Item especial', sala.specialItem),
          LinhaFicha('Monstros', monstros),
          LinhaFicha('Armadilha', sala.trap, nota: descricaoArmadilha(sala.trap)),
          LinhaFicha(
            'Armadilha especial',
            sala.specialTrap,
            nota: descricaoArmadilha(sala.specialTrap),
          ),
          LinhaFicha('Tesouro', sala.treasure),
          LinhaFicha('Tesouro especial', sala.specialTreasure),
          LinhaFicha('Item mágico', sala.magicItem),
          Row(
            children: [
              if (visitada && !atual)
                Text(
                  'Explorada',
                  style: tema.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const Spacer(),
              if (atual)
                Text(
                  'O grupo está aqui',
                  style: AppTheme.display(15, color: AppColors.primary),
                )
              else
                TextButton(
                  onPressed: aoMarcar,
                  child: const Text('Estamos aqui'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
