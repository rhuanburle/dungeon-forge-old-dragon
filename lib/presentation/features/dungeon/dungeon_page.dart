import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../enums/table_enums.dart';
import '../../../models/documento.dart';
import '../../../models/dungeon.dart';
import '../../../models/receita_mapa.dart';
import '../../../models/room.dart';
import '../../../services/dungeon_generator_refactored.dart';
import '../../../services/mapa/mapa_masmorra.dart';
import '../../../services/relogio_turnos.dart';
import '../../../services/sessao_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/treasure_resolver.dart';
import '../../shared/mapa/painel_mapa.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/edicao.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import '../../shared/widgets/relogio.dart';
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

  final _sorteio = math.Random();
  late ReceitaMapa _receita;

  /// O que o Mestre reescreveu; some quando sai outra masmorra.
  final _edicoes = EdicoesMasmorra();
  bool _editandoFicha = false;
  int? _editandoSala;

  /// Relógio de turnos da exploração (LB1 p.72-73) e o que saiu nos
  /// últimos turnos, do mais novo ao mais velho.
  RelogioTurnos _relogio = RelogioTurnos();
  bool _luzOuBarulho = false;
  final List<String> _registroTurnos = [];
  static const _limiteRegistro = 6;

  static const _chaveSessao = 'masmorra';

  @override
  void initState() {
    super.initState();
    final guardada = SessaoService.instance.ler(_chaveSessao);
    if (guardada == null || !_restaurar(guardada)) {
      _gerar(notificar: false);
      SessaoService.instance.gravar(_chaveSessao, _toJson());
    }
  }

  /// Toda mudança passa por aqui; a masmorra e as edições do Mestre são
  /// guardadas junto, para voltar se a página recarregar.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    SessaoService.instance.gravar(_chaveSessao, _toJson());
  }

  Map<String, dynamic> _toJson() => {
    'masmorra': _dungeon.toJson(),
    'receita': _receita.toJson(),
    'edicoes': _edicoes.toJson(),
    'salaAtual': _salaAtual,
    'visitadas': _visitadas.toList(),
    'salasFixas': _salasFixas.text,
    'salasMin': _salasMin.text,
    'salasMax': _salasMax.text,
    'usarEncontros': _usarEncontros,
    'terreno': _terreno.name,
    'dificuldade': _dificuldade.name,
    'nivelGrupo': _nivelGrupo.name,
    'usarTesouroPorNivel': _usarTesouroPorNivel,
    'nivelTesouro': _nivelTesouro.name,
    'relogio': _relogio.toJson(),
    'luzOuBarulho': _luzOuBarulho,
    'registroTurnos': _registroTurnos,
  };

  bool _restaurar(Map<String, dynamic> j) {
    try {
      Map<String, dynamic> mapa(Object? o) =>
          Map<String, dynamic>.from(o as Map);
      final masmorra = Dungeon.fromJson(mapa(j['masmorra']));
      final receita = ReceitaMapa.fromJson(mapa(j['receita']));
      final sala = j['salaAtual'] as int;
      if (sala < 1 || sala > masmorra.rooms.length) return false;
      final terreno = TerrainType.values.byName(j['terreno'] as String);
      final dificuldade = DifficultyLevel.values.byName(
        j['dificuldade'] as String,
      );
      final nivelGrupo = PartyLevel.values.byName(j['nivelGrupo'] as String);
      final nivelTesouro = TreasureLevel.values.byName(
        j['nivelTesouro'] as String,
      );
      // Sessões gravadas antes do relógio não têm relógio nem registro.
      final relogio = j['relogio'] == null
          ? RelogioTurnos()
          : RelogioTurnos.fromJson(mapa(j['relogio']));
      _edicoes.restaurar(mapa(j['edicoes']));
      _dungeon = masmorra;
      _receita = receita;
      _salaAtual = sala;
      _visitadas
        ..clear()
        ..addAll([for (final v in j['visitadas'] as List) v as int]);
      _salasFixas.text = j['salasFixas'] as String;
      _salasMin.text = j['salasMin'] as String;
      _salasMax.text = j['salasMax'] as String;
      _usarEncontros = j['usarEncontros'] as bool;
      _terreno = terreno;
      _dificuldade = dificuldade;
      _nivelGrupo = nivelGrupo;
      _usarTesouroPorNivel = j['usarTesouroPorNivel'] as bool;
      _nivelTesouro = nivelTesouro;
      _relogio = relogio;
      _luzOuBarulho = j['luzOuBarulho'] as bool? ?? false;
      _registroTurnos
        ..clear()
        ..addAll([
          for (final t in j['registroTurnos'] as List? ?? const []) t as String,
        ]);
      return true;
    } catch (erro) {
      debugPrint('Sessão da masmorra ilegível: $erro');
      _edicoes.limpar();
      return false;
    }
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

  /// Limite de salas aceito nos ajustes (a maior fórmula da Coluna 9,
  /// 3d6+6, dá no máximo 24).
  static const int _limiteSalas = 100;

  String? _avisoSalas;

  void _gerar({bool notificar = true}) {
    var fixas = _numero(_salasFixas);
    var minimo = _numero(_salasMin);
    var maximo = _numero(_salasMax);
    final avisos = <String>[];
    if (minimo != null && maximo != null && minimo > maximo) {
      (minimo, maximo) = (maximo, minimo);
      avisos.add('O mínimo era maior que o máximo; os dois foram trocados.');
    }
    int? limitar(int? v) {
      if (v == null || v <= _limiteSalas) return v;
      if (!avisos.any((a) => a.startsWith('No máximo'))) {
        avisos.add('No máximo $_limiteSalas salas por masmorra.');
      }
      return _limiteSalas;
    }

    fixas = limitar(fixas);
    minimo = limitar(minimo);
    maximo = limitar(maximo);
    _avisoSalas = avisos.isEmpty ? null : avisos.join(' ');

    _dungeon = DungeonGeneratorRefactored().generate(
      level: 3,
      theme: '',
      customRoomCount: fixas,
      minRooms: minimo,
      maxRooms: maximo,
      terrainType: _usarEncontros ? _terreno : null,
      difficultyLevel: _usarEncontros ? _dificuldade : null,
      partyLevel: _usarEncontros ? _nivelGrupo : null,
      useEncounterTables: _usarEncontros,
      treasureLevel: _usarTesouroPorNivel ? _nivelTesouro : null,
      useTreasureByLevel: _usarTesouroPorNivel,
    );
    _receita = ReceitaMapa(
      salas: _dungeon.rooms.length,
      porte: _dungeon.size.isEmpty ? 'Média' : _dungeon.size,
      secretas: [
        for (final r in _dungeon.rooms)
          if (r.trap == 'Porta Secreta' || r.specialTrap == 'Porta Secreta')
            r.index,
      ],
      semente: _sorteio.nextInt(1 << 30),
    );
    _salaAtual = 1;
    _visitadas
      ..clear()
      ..add(1);
    _edicoes.limpar();
    _editandoFicha = false;
    _editandoSala = null;
    _relogio = RelogioTurnos();
    _registroTurnos.clear();
    if (notificar) setState(() {});
  }

  void _anotarTurno(String texto) {
    _registroTurnos.insert(0, texto);
    if (_registroTurnos.length > _limiteRegistro) _registroTurnos.removeLast();
  }

  /// Passa um turno; a cada 2, 1 em 1d6 de monstro errante, ou 1-2 com luz
  /// ou barulho (LB1 p.72). Quem é o monstro fica com o Mestre.
  void _passarTurno({bool descanso = false}) => setState(() {
    final avisos = _relogio.passar(descanso: descanso);
    final partes = <String>[];
    if (_relogio.testeDeEncontro) {
      final d = _sorteio.nextInt(6) + 1;
      final veio = _luzOuBarulho ? d <= 2 : d == 1;
      final chance = _luzOuBarulho ? '1-2 em 1d6' : '1 em 1d6';
      partes.add(
        veio
            ? '$chance, saiu $d: monstro errante! Um dos ocupantes ou um '
                  'da seção Encontros.'
            : '$chance, saiu $d: nada se move.',
      );
    }
    partes.addAll(avisos);
    final rotulo = descanso
        ? 'Turno ${_relogio.turno}, descanso'
        : 'Turno ${_relogio.turno}';
    _anotarTurno(
      partes.isEmpty
          ? '$rotulo: nada se move.'
          : '$rotulo: ${partes.join(' ')}',
    );
  });

  void _acender({bool lanterna = false}) => setState(() {
    if (lanterna) {
      _relogio.acenderLanterna();
      _anotarTurno('Lanterna acesa: 24 turnos de luz.');
    } else {
      _relogio.acenderTocha();
      _anotarTurno('Tocha acesa: 6 turnos de luz.');
    }
  });

  Widget _painelRelogio() {
    final tema = Theme.of(context);
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TituloSecao('Relógio de turnos'),
          ControlesRelogio(
            relogio: _relogio,
            luzOuBarulho: _luzOuBarulho,
            aoMudarLuz: (v) => setState(() => _luzOuBarulho = v),
            aoPassar: _passarTurno,
            aoDescansar: () => _passarTurno(descanso: true),
            aoAcenderTocha: _acender,
            aoAcenderLanterna: () => _acender(lanterna: true),
            origemDoErrante: 'à escolha do Mestre',
          ),
          if (_registroTurnos.isNotEmpty) ...[
            const Divider(),
            for (final t in _registroTurnos)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(t, style: tema.textTheme.bodyMedium),
              ),
          ],
        ],
      ),
    );
  }

  void _irPara(int sala) => setState(() {
    _salaAtual = sala;
    _visitadas.add(sala);
  });

  /// Pôr ou tirar "Porta Secreta" numa sala muda a planta.
  void _atualizarSecretas() {
    final secretas = _edicoes.salasComPortaSecreta(_dungeon.rooms);
    if (secretas.join(',') != _receita.secretas.join(',')) {
      _receita = _receita.comSecretas(secretas);
    }
  }

  /// Sala principal do traçado atual (LB1 p.144), guardada por receita.
  ReceitaMapa? _receitaDaPrincipal;
  int? _principal;
  int? get _salaPrincipal {
    if (!identical(_receitaDaPrincipal, _receita)) {
      _receitaDaPrincipal = _receita;
      _principal = gerarMapaDe(_receita).salaPrincipal;
    }
    return _principal;
  }

  Documento _documento() {
    final d = dungeonParaDocumento(_dungeon, _edicoes, _salaPrincipal);
    return Documento(
      titulo: d.titulo,
      subtitulo: d.subtitulo,
      blocos: d.blocos,
      mapa: _receita,
    );
  }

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
                  () =>
                      amostra = TreasureResolver.resolveByLevel(_nivelTesouro),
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
              _painelRelogio(),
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
    final tema = Theme.of(context);
    final editaveis = _edicoes.editaveisFicha(d);
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(_edicoes.tituloFicha(d)),
          if (_editandoFicha)
            FormularioEdicao(
              rotuloTitulo: 'Nome da masmorra',
              titulo: _edicoes.tituloFicha(d),
              campos: editaveis,
              aoConcluir: (titulo, valores) => setState(() {
                _edicoes.gravarFicha(d, titulo, editaveis, valores);
                _editandoFicha = false;
              }),
              aoCancelar: () => setState(() => _editandoFicha = false),
              aoRestaurar: _edicoes.fichaEditada
                  ? () => setState(() {
                      _edicoes.limparFicha();
                      _editandoFicha = false;
                    })
                  : null,
            )
          else ...[
            for (final c in _edicoes.ficha(d))
              if (c.rotulo != 'Salas') LinhaFicha(c.rotulo, c.valor),
            Row(
              children: [
                if (_edicoes.fichaEditada)
                  Text(
                    'Editada',
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _editandoFicha = true),
                  child: const Text('Editar'),
                ),
              ],
            ),
          ],
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Marcador(
                  '${d.roomsCount}',
                  d.roomsCount == 1 ? 'sala' : 'salas',
                ),
              ),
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
          if (_avisoSalas != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _avisoSalas!,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          const Divider(height: 32),
          _chave(
            'Ocupantes pelas tabelas de encontro',
            'Usa o terreno e o nível do grupo, Guia de Campanha: Ermos. '
                'Os monstros novos das salas também saem delas.',
            _usarEncontros,
            (v) => setState(() => _usarEncontros = v),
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
              rotulo: 'Dificuldade da tabela',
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
              aoMudar: (v) => setState(() => _nivelGrupo = v),
            ),
          ],
          const Divider(height: 32),
          _chave(
            'Tesouro por nível',
            'Tabela 9.3 dá o valor do tesouro das salas que têm tesouro.',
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

  Widget _formularioSala(Room sala) {
    final editaveis = _edicoes.editaveisSala(sala);
    return FormularioEdicao(
      rotuloTitulo: 'O que há na sala',
      titulo: _edicoes.tipoSala(sala),
      campos: editaveis,
      aoConcluir: (titulo, valores) => setState(() {
        _edicoes.gravarSala(sala, titulo, editaveis, valores);
        _editandoSala = null;
        _atualizarSecretas();
      }),
      aoCancelar: () => setState(() => _editandoSala = null),
      aoRestaurar: _edicoes.salaEditada(sala.index)
          ? () => setState(() {
              _edicoes.limparSala(sala.index);
              _editandoSala = null;
              _atualizarSecretas();
            })
          : null,
    );
  }

  Widget _salas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PainelMapa(
          receita: _receita,
          titulo: _edicoes.tituloFicha(_dungeon),
          salaAtual: _salaAtual,
          aoTocarSala: _irPara,
          aoRefazer: () => setState(
            () => _receita = _receita.comSemente(_sorteio.nextInt(1 << 30)),
          ),
        ),
        const SizedBox(height: 24),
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
                tipo: _edicoes.tipoSala(sala),
                campos: _edicoes.sala(sala),
                editada: _edicoes.salaEditada(sala.index),
                aoEditar: () => setState(() => _editandoSala = sala.index),
                formulario: _editandoSala != sala.index
                    ? null
                    : _formularioSala(sala),
                entrada: sala.index == 1,
                lider: sala.index == _salaPrincipal
                    ? _edicoes.liderDaFicha(_dungeon)
                    : null,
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

class _CartaoSala extends StatelessWidget {
  final Room sala;
  final String tipo;
  final List<CampoSala> campos;
  final bool editada;
  final VoidCallback aoEditar;

  /// Formulário de edição aberto no lugar das linhas.
  final Widget? formulario;
  final bool entrada;

  /// Na sala principal, o Líder que o grupo pode achar ali (LB1 p.144).
  final String? lider;
  final bool atual;
  final bool visitada;
  final VoidCallback aoMarcar;

  const _CartaoSala({
    required this.sala,
    required this.tipo,
    required this.campos,
    required this.editada,
    required this.aoEditar,
    this.formulario,
    required this.entrada,
    this.lider,
    required this.atual,
    required this.visitada,
    required this.aoMarcar,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final papel = entrada
        ? 'Entrada'
        : lider != null
        ? 'sala principal'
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
                      papel == null
                          ? 'Sala ${sala.index}'
                          : 'Sala ${sala.index}, $papel',
                      style: AppTheme.display(
                        19,
                        color: atual ? AppColors.primary : null,
                      ),
                    ),
                    Text(tipo, style: tema.textTheme.titleSmall),
                    if (lider case final l? when l.isNotEmpty)
                      Text(
                        'O grupo pode achar aqui o Líder: $l.',
                        style: tema.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Ilustracao(vinhetaDaSala(sala), width: 64, height: 64),
            ],
          ),
          const SizedBox(height: 10),
          if (formulario != null) ...[
            formulario!,
            const SizedBox(height: 8),
          ] else
            for (final c in campos)
              if (c.nota != null)
                _LinhaArmadilha(c)
              else
                LinhaFicha(c.rotulo, c.valor),
          Row(
            children: [
              if (visitada && !atual || editada)
                Flexible(
                  child: Text(
                    switch ((visitada && !atual, editada)) {
                      (true, true) => 'Explorada e editada',
                      (true, false) => 'Explorada',
                      _ => 'Editada',
                    },
                    style: tema.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const Spacer(),
              if (formulario == null)
                TextButton(onPressed: aoEditar, child: const Text('Editar')),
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

/// Armadilha com o texto do livro, o nome em negrito como na p. 148.
class _LinhaArmadilha extends StatelessWidget {
  final CampoSala campo;
  const _LinhaArmadilha(this.campo);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nota = campo.nota!;
    final nome = campo.destaque ?? '';
    final temNome = nome.isNotEmpty && nota.startsWith(nome);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            campo.rotulo,
            style: AppTheme.display(14, color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              style: tema.textTheme.bodyMedium,
              children: [
                if (temNome)
                  TextSpan(
                    text: nome,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                TextSpan(text: temNome ? nota.substring(nome.length) : nota),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
