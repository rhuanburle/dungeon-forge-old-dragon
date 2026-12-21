import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../models/ficha.dart';
import '../../../services/mesa/combate.dart';
import '../../../services/mesa/experiencia_da_sessao.dart';
import '../../../services/mesa/funil.dart';
import '../../../services/mesa/npc.dart';
import '../../../services/mesa/viagem.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'cartao_contratar_ajudantes.dart';
import 'cartao_doencas_e_venenos.dart';
import 'cartao_dominio.dart';
import 'cartao_modo_legado.dart';
import 'cartao_reinos.dart';
import 'cartao_seguidores.dart';
import 'cartao_viagem_por_agua.dart';

/// As tabelas que se consultam no meio da sessão, um cartão por tabela.
class MesaPage extends StatefulWidget {
  /// Dados das rolagens; os testes trocam.
  final DiceRoller? dados;

  const MesaPage({super.key, this.dados});

  @override
  State<MesaPage> createState() => _MesaPageState();
}

class _MesaPageState extends State<MesaPage> {
  late final _dados = widget.dados ?? DiceRoller();
  late final _npc = GeradorDeNpc(_dados);
  late final _combate = GeradorDeCombate(_dados);
  late final _funil = GeradorDeAjudantes(_dados);
  late final _perseguicao = Perseguicao(dados: _dados);

  // NPC
  RacaNpc? _raca;
  SexoNpc? _sexo;
  FonteDosTracos _fonte = FonteDosTracos.livroI;
  bool _historico = true;
  List<Ficha>? _npcs;

  // Crítico
  DanoDaArma _arma = const DanoDaArma(1, 8);
  int _bonus = 0;
  List<Ficha>? _critico;

  // Batalha
  List<Ficha>? _evento;

  // Perseguição
  bool _distracao = false;

  // Pano de fundo
  OcasiaoDaViagem _ocasiao = OcasiaoDaViagem.planicies;
  List<Ficha>? _panoDeFundo;

  // Funil
  bool _racasDoLivroII = false;
  List<Ajudante> _ajudantes = [];
  List<Pilhagem> _pilhagens = [];

  // XP
  final List<InimigoDerrotado> _inimigos = [];
  int _tesouro = 0;
  int _personagens = 4;
  late final _campoTesouro = TextEditingController();

  @override
  void dispose() {
    _campoTesouro.dispose();
    super.dispose();
  }

  void _rolarNpc() => setState(
    () => _npcs = [
      _npc.gerar(
        raca: _raca,
        sexo: _sexo,
        fonte: _fonte,
        comHistorico: _historico,
      ),
    ],
  );

  void _rolarAjudantes(int quantos) => setState(() {
    _ajudantes = [
      for (var i = 0; i < quantos; i++)
        _funil.ajudante(comRacasDoLivroII: _racasDoLivroII),
    ];
    _pilhagens = [];
  });

  bool get _algoNaMesa =>
      _npcs != null ||
      _critico != null ||
      _evento != null ||
      _panoDeFundo != null ||
      _ajudantes.isNotEmpty ||
      _inimigos.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.dados,
        titulo: 'Mesa',
        recolhida: _algoNaMesa,
        abertura:
            'O que se consulta no meio da sessão: quem é aquele NPC, o que '
            'o crítico fez, se o grupo escapa da perseguição e quanto XP a '
            'aventura rendeu. Tabelas dos Livros I e II.',
        acoes: [
          FilledButton(onPressed: _rolarNpc, child: const Text('Rolar NPC')),
        ],
      ),
      corpo: Grade(
        larguraMinima: 340,
        espaco: 20,
        children: [
          _cartaoNpc(),
          _cartaoCritico(),
          _cartaoPerseguicao(),
          _cartaoPanoDeFundo(),
          CartaoViagemPorAgua(dados: _dados),
          _cartaoEventos(),
          _cartaoFunil(),
          CartaoContratarAjudantes(dados: _dados),
          CartaoDoencas(dados: _dados),
          CartaoVenenos(dados: _dados),
          CartaoSeguidores(dados: _dados),
          CartaoReino(dados: _dados),
          CartaoDistritoComercial(dados: _dados),
          CartaoDominio(dados: _dados),
          CartaoAventuraDeLegado(dados: _dados),
          CartaoTurnoDeLegado(dados: _dados),
          _cartaoXp(),
        ],
      ),
    );
  }

  Widget _cartao({
    required String titulo,
    required String fonte,
    List<Widget> controles = const [],
    required Map<String, VoidCallback> botoes,
    required List<Ficha>? resultados,
    Widget? rodape,
  }) => CartaoGerador(
    secao: Secao.mesa,
    titulo: titulo,
    fonte: fonte,
    controles: controles,
    botoes: botoes,
    resultados: resultados,
    rodape: rodape,
    documento: (fs) =>
        documentoDeFichas(nome: titulo, subtitulo: fonte, fichas: fs),
  );

  Widget _cartaoNpc() => _cartao(
    titulo: 'NPC',
    fonte: 'Nome, aparência, personalidade e histórico, Livros I e II, cap. 4',
    controles: [
      Seletor<RacaNpc?>(
        rotulo: 'Raça',
        valor: _raca,
        opcoes: [null, ...RacaNpc.values],
        nome: (r) => r?.rotulo ?? 'Sorteada (Tabela A3.1, 1d8)',
        aoMudar: (v) => setState(() => _raca = v),
      ),
      const SizedBox(height: 10),
      Seletor<SexoNpc?>(
        rotulo: 'Sexo',
        valor: _sexo,
        opcoes: [null, ...SexoNpc.values],
        nome: (s) => s?.rotulo ?? 'Sorteado',
        aoMudar: (v) => setState(() => _sexo = v),
      ),
      const SizedBox(height: 10),
      Seletor<FonteDosTracos>(
        rotulo: 'Aparência e personalidade',
        valor: _fonte,
        opcoes: FonteDosTracos.values,
        nome: (f) => f.rotulo,
        aoMudar: (v) => setState(() => _fonte = v),
      ),
      ChaveRotulada(
        'Histórico',
        _historico,
        (v) => setState(() => _historico = v),
      ),
    ],
    botoes: {'Rolar NPC': _rolarNpc},
    resultados: _npcs,
  );

  Widget _cartaoCritico() => _cartao(
    titulo: 'Acerto crítico',
    fonte: 'Num 20 natural, Livro II, Tabela 7.3, p. 98',
    controles: [
      Seletor<DanoDaArma>(
        rotulo: 'Dano da arma',
        valor: _arma,
        opcoes: DanoDaArma.opcoes,
        nome: (a) => a.dado,
        aoMudar: (v) => setState(() => _arma = v),
      ),
      Contador(
        texto: 'Bônus de dano: ${_bonus >= 0 ? '+$_bonus' : '−${-_bonus}'}',
        valor: _bonus,
        minimo: -3,
        maximo: 10,
        oQue: 'bônus',
        aoMudar: (v) => setState(() => _bonus = v),
      ),
    ],
    botoes: {
      'Rolar crítico': () =>
          setState(() => _critico = [_combate.critico(_arma.comBonus(_bonus))]),
    },
    resultados: _critico,
  );

  Widget _cartaoEventos() => _cartao(
    titulo: 'Eventos de batalha',
    fonte: 'Combate entre unidades, Livro II, Tabela 7.2, p. 95',
    botoes: {
      'Combate entre unidades': () =>
          setState(() => _evento = [_combate.combateEntreUnidades()]),
      'Só o evento': () => setState(() => _evento = [_combate.evento()]),
    },
    resultados: _evento,
  );

  Widget _cartaoPanoDeFundo() => _cartao(
    titulo: 'Pano de fundo da viagem',
    fonte: 'Livro II, Tabela 9.16, p. 142',
    controles: [
      Seletor<OcasiaoDaViagem>(
        rotulo: 'Ocasião',
        valor: _ocasiao,
        opcoes: OcasiaoDaViagem.values,
        nome: (o) => o.rotulo,
        aoMudar: (v) => setState(() => _ocasiao = v),
      ),
    ],
    botoes: {
      'Rolar pano de fundo': () => setState(
        () => _panoDeFundo = [PanoDeFundo(_ocasiao, _dados.rollDice(1, 10))],
      ),
    },
    resultados: _panoDeFundo,
  );

  Widget _cartaoPerseguicao() {
    final p = _perseguicao;
    final chance = p.chance >= 6 ? 'fuga certa' : '1–${p.chance} em 1d6';
    return _cartao(
      titulo: 'Fuga e perseguição',
      fonte: 'Livro II, Tabela 6.16, p. 85 e 86',
      controles: [
        Contador(
          texto: 'Perseguidores, movimento do mais lento: ${p.perseguidor}',
          valor: p.perseguidor,
          minimo: 1,
          maximo: 40,
          oQue: 'movimento dos perseguidores',
          aoMudar: (v) => setState(() => p.perseguidor = v),
        ),
        Contador(
          texto: 'Fugitivos, movimento do mais lento: ${p.fugitivo}',
          valor: p.fugitivo,
          minimo: 1,
          maximo: 40,
          oQue: 'movimento dos fugitivos',
          aoMudar: (v) => setState(() => p.fugitivo = v),
        ),
        Contador(
          texto:
              'Mata fechada, labirinto ou multidão: +${p.modificadores} na '
              'chance',
          valor: p.modificadores,
          maximo: 3,
          oQue: 'modificador de fuga',
          aoMudar: (v) => setState(() => p.modificadores = v),
        ),
        const SizedBox(height: 6),
        Seletor<int?>(
          rotulo: 'Moral dos perseguidores',
          valor: p.moral,
          opcoes: [null, for (var m = 2; m <= 12; m++) m],
          nome: (m) => m == null ? 'Sem teste (são os jogadores)' : 'Moral $m',
          aoMudar: (v) => setState(() => p.moral = v),
        ),
        ChaveRotulada(
          'Os fugitivos largam uma distração',
          _distracao,
          (v) => setState(() => _distracao = v),
        ),
        const SizedBox(height: 4),
        Text(
          'Chance de fuga agora: $chance.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
      botoes: {
        p.rodadas.isEmpty || p.acabou
            ? 'Testar a fuga'
            : 'Rodada seguinte': () => setState(() {
          p.rodada(distracao: _distracao);
          _distracao = false;
        }),
        if (p.rodadas.isNotEmpty) 'Recomeçar': () => setState(p.recomecar),
      },
      resultados: p.rodadas.isEmpty ? null : List.of(p.rodadas),
      rodape: switch (p.depois) {
        final d? => Text(d),
        null => null,
      },
    );
  }

  Widget _cartaoFunil() => _cartao(
    titulo: 'Funil com ajudantes',
    fonte: 'Livro II, Apêndice III, p. 148 a 150',
    controles: [
      ChaveRotulada(
        'Raças do Livro II (1d8)',
        _racasDoLivroII,
        (v) => setState(() => _racasDoLivroII = v),
      ),
    ],
    botoes: {
      'Um ajudante': () => _rolarAjudantes(1),
      'Ficha de quatro': () => _rolarAjudantes(4),
      if (_ajudantes.isNotEmpty)
        'Pilhar os corpos': () => setState(
          () => _pilhagens = [
            for (final a in _ajudantes) _funil.pilhar(a.pessoa.nome.nome),
          ],
        ),
    },
    resultados: _ajudantes.isEmpty ? null : [..._ajudantes, ..._pilhagens],
    rodape: _ajudantes.isEmpty || _pilhagens.isNotEmpty
        ? null
        : const Text(
            'Quem sobreviver ao primeiro encontro pilha os corpos: três '
            'rolagens na Tabela A3.3 para cada um.',
          ),
  );

  Widget _cartaoXp() {
    final xp = XpDaAventura(
      inimigos: _inimigos,
      tesouro: _tesouro,
      personagens: _personagens,
    );
    final vazio = _inimigos.isEmpty && _tesouro == 0;
    return _cartao(
      titulo: 'XP da aventura',
      fonte: 'Monstros e tesouro, Livro I, Tabela 9.4, p. 149 e 150',
      controles: [
        for (var i = 0; i < _inimigos.length; i++) _linhaDeInimigo(i),
        TextField(
          controller: _campoTesouro,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Tesouro trazido de volta, em PO',
          ),
          onChanged: (v) => setState(() => _tesouro = int.tryParse(v) ?? 0),
        ),
        Contador(
          texto: 'Personagens: $_personagens',
          valor: _personagens,
          minimo: 1,
          maximo: 12,
          oQue: 'personagens',
          aoMudar: (v) => setState(() => _personagens = v),
        ),
        const SizedBox(height: 4),
        Text(
          'Os mortos também contam, mas não recebem; o grupo de aprendizes '
          'conta como um personagem e também não recebe (Livro I, p.151).',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
      botoes: {
        'Adicionar inimigo': () =>
            setState(() => _inimigos.add(const InimigoDerrotado())),
      },
      resultados: vazio ? null : [xp],
    );
  }

  Widget _linhaDeInimigo(int i) {
    final e = _inimigos[i];
    void trocar(InimigoDerrotado n) => setState(() => _inimigos[i] = n);
    final nivel = e.personagemDoMestre ? 'Nível' : 'DV';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Painel(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        color: AppColors.surfaceLight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${e.descricao}: ${e.xp} XP',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Tirar este inimigo',
                  onPressed: () => setState(() => _inimigos.removeAt(i)),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Contador(
              texto: 'Quantos: ${e.quantidade}',
              valor: e.quantidade,
              minimo: 1,
              oQue: 'inimigos',
              aoMudar: (v) => trocar(e.copiar(quantidade: v)),
            ),
            Contador(
              texto: e.dv == 0 && !e.personagemDoMestre
                  ? 'DV: menos de 1'
                  : '$nivel: ${e.dv < 1 ? 1 : e.dv}',
              valor: e.dv,
              minimo: e.personagemDoMestre ? 1 : 0,
              maximo: 30,
              oQue: nivel,
              aoMudar: (v) => trocar(e.copiar(dv: v)),
            ),
            Contador(
              texto: 'Habilidades especiais: ${e.habilidades}',
              valor: e.habilidades,
              maximo: 20,
              oQue: 'habilidades',
              aoMudar: (v) => trocar(e.copiar(habilidades: v)),
            ),
            ChaveRotulada(
              'Personagem do Mestre',
              e.personagemDoMestre,
              (v) => trocar(
                e.copiar(
                  personagemDoMestre: v,
                  dv: v && e.dv < 1 ? 1 : e.dv,
                  conjuraMagias: v && e.conjuraMagias,
                ),
              ),
            ),
            if (e.personagemDoMestre)
              ChaveRotulada(
                'Lança magias',
                e.conjuraMagias,
                (v) => trocar(e.copiar(conjuraMagias: v)),
              ),
          ],
        ),
      ),
    );
  }
}
