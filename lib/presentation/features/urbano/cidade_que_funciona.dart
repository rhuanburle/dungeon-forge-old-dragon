import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/secoes.dart';
import '../../../models/documento.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/comercio.dart';
import '../../../services/urban/impostos.dart';
import '../../../services/urban/lei.dart';
import '../../../services/urban/taverna.dart';
import '../../../services/urban/urban_enums.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/parchment.dart';

// A cidade que funciona: mercado, impostos, taverna, guarda e tribunal
// (Guia de Campanha Urbana pp. 22–47).

Documento _documento(String nome, List<Ficha> fichas) => documentoDeFichas(
  nome: nome,
  subtitulo: '$nome, Guia de Campanha Urbana',
  fichas: fichas,
);

/// Preços do mercado pelo tamanho do grupo urbano (Tabelas 2.2 a 2.4).
class CartaoMercado extends StatefulWidget {
  /// Grupo da última localidade gerada, que o cartão adota.
  final GrupoUrbano? grupoDaLocalidade;

  /// Conta as localidades roladas: cada uma nova repõe o grupo, mesmo que
  /// seja do tamanho da anterior e o Mestre tenha mudado à mão.
  final int localidades;
  final DiceRoller? dados;

  const CartaoMercado({
    super.key,
    this.grupoDaLocalidade,
    this.localidades = 0,
    this.dados,
  });

  @override
  State<CartaoMercado> createState() => _CartaoMercadoState();
}

class _CartaoMercadoState extends State<CartaoMercado> {
  late final _dados = widget.dados ?? DiceRoller();
  late GrupoUrbano _grupo = widget.grupoDaLocalidade ?? GrupoUrbano.vila;
  Disponibilidade _disponibilidade = Disponibilidade.normal;
  CategoriaDeMercado? _categoria;
  bool _desabastecido = false;
  int _dias = 0;
  bool _verPrecos = false;
  TesteDeMotim? _motim;

  @override
  void didUpdateWidget(CartaoMercado antigo) {
    super.didUpdateWidget(antigo);
    final novo = widget.grupoDaLocalidade;
    if (novo != null && widget.localidades != antigo.localidades) {
      _grupo = novo;
      _motim = null;
    }
  }

  Mercado get _mercado => Mercado(
    grupo: _grupo,
    disponibilidade: _disponibilidade,
    desabastecido: _desabastecido,
    diasSemAbastecimento: _dias,
  );

  void _mudar(VoidCallback f) => setState(() {
    f();
    _motim = null;
  });

  @override
  Widget build(BuildContext context) {
    final m = _mercado;
    final fichas = [if (_verPrecos) ...m.lista(_categoria).fichas, ?_motim];
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Mercado',
      fonte: 'Teto de preços e disponibilidade, p. 22 a 26',
      controles: [
        Seletor<GrupoUrbano>(
          // A chave refaz o campo quando uma localidade nova muda o grupo.
          key: ValueKey('grupo-${_grupo.name}'),
          rotulo: 'Grupo urbano',
          valor: _grupo,
          opcoes: GrupoUrbano.values,
          nome: (g) => g.rotulo,
          aoMudar: (v) => _mudar(() => _grupo = v),
        ),
        const SizedBox(height: 10),
        Seletor<CategoriaDeMercado?>(
          rotulo: 'Mercadorias',
          valor: _categoria,
          opcoes: [null, ...CategoriaDeMercado.values],
          nome: (c) => c?.rotulo ?? 'Todas',
          aoMudar: (v) => _mudar(() => _categoria = v),
        ),
        if (!_desabastecido) ...[
          const SizedBox(height: 10),
          Seletor<Disponibilidade>(
            rotulo: 'Disponibilidade',
            valor: _disponibilidade,
            opcoes: Disponibilidade.values,
            nome: (d) => '${d.rotulo}, ${d.efeito}',
            aoMudar: (v) => _mudar(() => _disponibilidade = v),
          ),
        ],
        ChaveRotulada(
          'Desabastecido (peste, cerco, isolamento)',
          _desabastecido,
          (v) => _mudar(() => _desabastecido = v),
        ),
        if (_desabastecido)
          Contador(
            texto: 'Dias sem abastecimento: $_dias',
            valor: _dias,
            maximo: 60,
            oQue: 'dias',
            aoMudar: (v) => _mudar(() => _dias = v),
          ),
      ],
      botoes: {
        'Ver preços': () => setState(() => _verPrecos = true),
        if (m.chanceDeMotim != null)
          'Testar motim': () => setState(() => _motim = testarMotim(m, _dados)),
      },
      resultados: fichas.isEmpty ? null : fichas,
      documento: (rs) => _documento('Mercado', rs),
    );
  }
}

/// Pedágio, armas, carga e docas de quem chega (pp. 26–29).
class CartaoImpostos extends StatefulWidget {
  const CartaoImpostos({super.key});

  @override
  State<CartaoImpostos> createState() => _CartaoImpostosState();
}

class _CartaoImpostosState extends State<CartaoImpostos> {
  int _pessoas = 0;
  int _cavalos = 0;
  int _animais = 0;
  int _eixos = 0;
  int _armas = 0;
  int _carga = 0;
  DestinoDaCarga _destino = DestinoDaCarga.nenhuma;
  int _meses = 1;
  int _mastros = 0;
  int _dias = 1;
  bool _fundeado = false;
  bool _verTabela = false;
  final _campoCarga = TextEditingController();

  @override
  void dispose() {
    _campoCarga.dispose();
    super.dispose();
  }

  Widget _contador(
    String texto,
    int valor,
    String oQue,
    ValueChanged<int> aoMudar, {
    int minimo = 0,
  }) => Contador(
    texto: '$texto: $valor',
    valor: valor,
    minimo: minimo,
    oQue: oQue,
    aoMudar: (v) => setState(() => aoMudar(v)),
  );

  @override
  Widget build(BuildContext context) {
    final entrada = EntradaNaCidade(
      pessoas: _pessoas,
      cavalos: _cavalos,
      animais: _animais,
      eixos: _eixos,
      armas: _armas,
      cargaPo: _carga,
      destino: _destino,
      meses: _meses,
      mastros: _mastros,
      dias: _dias,
      fundeado: _fundeado,
    );
    final fichas = [
      if (!entrada.vazia) entrada,
      if (_verTabela) const TabelaDeImpostos(),
    ];
    return CartaoGerador(
      secao: Secao.urbano,
      titulo: 'Impostos e taxas',
      fonte: 'Na entrada da cidade e nas docas, p. 26 a 29',
      controles: [
        _contador('Pessoas a pé', _pessoas, 'pessoas', (v) => _pessoas = v),
        _contador('Cavalos', _cavalos, 'cavalos', (v) => _cavalos = v),
        _contador('Outros animais', _animais, 'animais', (v) => _animais = v),
        _contador('Eixos de carroça', _eixos, 'eixos', (v) => _eixos = v),
        _contador('Armas', _armas, 'armas', (v) => _armas = v),
        const SizedBox(height: 10),
        Seletor<DestinoDaCarga>(
          rotulo: 'Carga',
          valor: _destino,
          opcoes: DestinoDaCarga.values,
          nome: (d) => d.rotulo,
          aoMudar: (v) => setState(() => _destino = v),
        ),
        if (_destino != DestinoDaCarga.nenhuma) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _campoCarga,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Valor declarado da carga, em PO',
            ),
            onChanged: (v) => setState(() => _carga = int.tryParse(v) ?? 0),
          ),
          if (_destino == DestinoDaCarga.guarda)
            _contador(
              'Meses guardada',
              _meses,
              'meses',
              (v) => _meses = v,
              minimo: 1,
            ),
        ],
        _contador('Mastros no porto', _mastros, 'mastros', (v) => _mastros = v),
        if (_mastros > 0) ...[
          _contador(
            'Dias no porto',
            _dias,
            'dias',
            (v) => _dias = v,
            minimo: 1,
          ),
          ChaveRotulada(
            'Fundeado, sem atracar',
            _fundeado,
            (v) => setState(() => _fundeado = v),
          ),
        ],
      ],
      botoes: {
        _verTabela ? 'Esconder os outros impostos' : 'Ver os outros impostos':
            () => setState(() => _verTabela = !_verTabela),
      },
      resultados: fichas.isEmpty ? null : fichas,
      documento: (rs) => _documento('Impostos e taxas', rs),
    );
  }
}

/// Uma casa da cidade: salão, hospedagem, informação, apostas e rinhas.
class CartaoTaverna extends StatefulWidget {
  /// Quadro de avisos da casa, das tabelas que já existem.
  final Ficha Function() quadroDeAvisos;
  final DiceRoller? dados;

  const CartaoTaverna({super.key, required this.quadroDeAvisos, this.dados});

  @override
  State<CartaoTaverna> createState() => _CartaoTavernaState();
}

class _CartaoTavernaState extends State<CartaoTaverna> {
  late final _gerador = GeradorDeTaverna(widget.dados);
  TipoDeTaverna _tipo = TipoDeTaverna.estalagem;
  CategoriaDeTaverna _categoria = CategoriaDeTaverna.padrao;
  List<Ficha>? _fichas;

  void _abrir() => setState(
    () => _fichas = [
      ..._gerador.abrir(tipo: _tipo, categoria: _categoria),
      // Casa de luxo não tem quadro de avisos (p. 31).
      if (_categoria != CategoriaDeTaverna.luxo) widget.quadroDeAvisos(),
    ],
  );

  @override
  Widget build(BuildContext context) => CartaoGerador(
    secao: Secao.urbano,
    titulo: 'Taverna',
    fonte: 'Categoria, comida, hospedagem, informação e rinhas, p. 29 a 37',
    controles: [
      Seletor<TipoDeTaverna>(
        rotulo: 'Tipo',
        valor: _tipo,
        opcoes: TipoDeTaverna.values,
        nome: (t) => t.rotulo,
        aoMudar: (v) => setState(() => _tipo = v),
      ),
      const SizedBox(height: 10),
      Seletor<CategoriaDeTaverna>(
        rotulo: 'Categoria',
        valor: _categoria,
        opcoes: CategoriaDeTaverna.values,
        nome: (c) =>
            c == CategoriaDeTaverna.luxo ? 'Luxo, só em metrópoles' : c.rotulo,
        aoMudar: (v) => setState(() => _categoria = v),
      ),
    ],
    botoes: {
      'Abrir as portas': _abrir,
      'Rinha da noite': () => setState(() => _fichas = [_gerador.rinha()]),
    },
    resultados: _fichas,
    documento: (rs) => _documento('Taverna', rs),
  );
}

/// A guarda: socorro, reação, suborno e reforços (Tabela 2.11).
class CartaoGuarda extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoGuarda({super.key, this.dados});

  @override
  State<CartaoGuarda> createState() => _CartaoGuardaState();
}

class _CartaoGuardaState extends State<CartaoGuarda> {
  late final _lei = GeradorDaLei(widget.dados);
  StatusDistrito _status = StatusDistrito.status3;
  int _modificador = 0;
  List<Ficha>? _fichas;

  void _rolar(Ficha Function() f) => setState(() => _fichas = [f()]);

  @override
  Widget build(BuildContext context) => CartaoGerador(
    secao: Secao.urbano,
    titulo: 'A guarda',
    fonte: 'Socorro, reação e suborno, p. 42 e 43',
    controles: [
      Seletor<StatusDistrito>(
        rotulo: 'Distrito',
        valor: _status,
        opcoes: StatusDistrito.values,
        nome: (s) => s.rotulo,
        aoMudar: (v) => setState(() => _status = v),
      ),
      Contador(
        texto:
            'Modificador da reação: '
            '${_modificador > 0 ? '+' : ''}$_modificador',
        valor: _modificador,
        minimo: -4,
        maximo: 4,
        oQue: 'modificador',
        aoMudar: (v) => setState(() => _modificador = v),
      ),
    ],
    botoes: {
      'Chamar a guarda': () => _rolar(
        () => _lei.chamar(status: _status.valor, modificador: _modificador),
      ),
      'Subornar': () => _rolar(_lei.subornar),
      'Reforços': () => _rolar(_lei.reforcos),
    },
    resultados: _fichas,
    documento: (rs) => _documento('A guarda', rs),
  );
}

/// Julgamento, pena, apelação e fuga (Tabela 2.12 e Livro II, 6.14).
class CartaoJulgamento extends StatefulWidget {
  final DiceRoller? dados;

  const CartaoJulgamento({super.key, this.dados});

  @override
  State<CartaoJulgamento> createState() => _CartaoJulgamentoState();
}

class _CartaoJulgamentoState extends State<CartaoJulgamento> {
  late final _lei = GeradorDaLei(widget.dados);
  GrauDoCrime _grau = GrauDoCrime.leve;
  int _reputacao = 0;
  bool _mesmoAlinhamento = false;
  bool _forasteiro = true;
  List<Ficha>? _fichas;

  void _rolar(Ficha Function() f) => setState(() => _fichas = [f()]);

  ClasseDoLivroII get _classe => ClasseDoLivroII.values[_grau.index];

  @override
  Widget build(BuildContext context) => CartaoGerador(
    secao: Secao.urbano,
    titulo: 'Julgamento',
    fonte: 'Crimes, julgamento, penas e fugitivos, p. 43 a 47',
    controles: [
      Seletor<GrauDoCrime>(
        rotulo: 'Crime',
        valor: _grau,
        opcoes: GrauDoCrime.values,
        nome: (g) => g.rotulo,
        aoMudar: (v) => setState(() => _grau = v),
      ),
      Contador(
        texto: 'Reputação (11º nível ou mais): $_reputacao',
        valor: _reputacao,
        maximo: 10,
        oQue: 'reputação',
        aoMudar: (v) => setState(() => _reputacao = v),
      ),
      ChaveRotulada(
        'Mesmo alinhamento do governo (+1)',
        _mesmoAlinhamento,
        (v) => setState(() => _mesmoAlinhamento = v),
      ),
      ChaveRotulada(
        'Forasteiro (-1)',
        _forasteiro,
        (v) => setState(() => _forasteiro = v),
      ),
    ],
    botoes: {
      'Julgar': () => _rolar(
        () => _lei.julgar(
          grau: _grau,
          modificador: GeradorDaLei.modificadorDoReu(
            reputacao: _reputacao,
            mesmoAlinhamento: _mesmoAlinhamento,
            forasteiro: _forasteiro,
          ),
        ),
      ),
      if (_grau != GrauDoCrime.especial)
        'Apelar': () => _rolar(() => _lei.apelar(_grau)),
      'Pena do Livro II': () => _rolar(() => _lei.penaDoLivroII(_classe)),
      'Fugitivo': () => _rolar(() => _lei.fugitivo(_grau)),
    },
    resultados: _fichas,
    documento: (rs) => _documento('Julgamento', rs),
  );
}
