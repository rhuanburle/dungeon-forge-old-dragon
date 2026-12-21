import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../models/documento.dart';
import '../../../models/ficha.dart';
import '../../../services/urban/comercio.dart';
import '../../../services/urban/status.dart';
import '../../../services/urban/urban_service.dart';
import '../../../utils/dice_roller.dart';
import '../../shared/widgets/cartao_gerador.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import 'cidade_que_funciona.dart';

/// Geradores do Guia de Campanha Urbana, um cartão por tabela.
class UrbanoPage extends StatefulWidget {
  const UrbanoPage({super.key});

  @override
  State<UrbanoPage> createState() => _UrbanoPageState();
}

class _UrbanoPageState extends State<UrbanoPage> {
  final _servico = UrbanService();
  final _dados = DiceRoller();

  TipoLocalidade _tipo = TipoLocalidade.pequenaAleatoria;

  /// Dado (1 a 7) que caiu fora da Ficha de Cidades; 0 = nenhum (p. 88).
  int _dadoFora = 0;
  StatusDistrito _statusRua = StatusDistrito.status3;
  StatusDistrito _statusTeste = StatusDistrito.status3;
  PeriodoDoDia _periodo = PeriodoDoDia.dia;
  bool _testarChance = true;
  bool _crimeNaListaDiurna = false;
  StatusDistrito _statusConstrucao = StatusDistrito.status3;
  bool _procurar = true;
  NivelDoGrupo _nivel = NivelDoGrupo.iniciante;
  DificuldadeEncontro _dificuldade = DificuldadeEncontro.mediano;
  NivelDaAgua _nivelDaAgua = NivelDaAgua.tibia;
  bool _perdidos = false;
  StatusDistrito _statusTelhado = StatusDistrito.status3;

  final Map<String, List<Ficha>> _resultados = {};

  /// Grupo da última localidade, que o Mercado adota.
  GrupoUrbano? _grupoDaLocalidade;
  int _localidades = 0;

  void _rolar(String chave, List<Ficha> Function() gerar) {
    setState(() => _resultados[chave] = gerar());
  }

  List<Ficha> _localidade() {
    final l = _servico.gerarLocalidade(
      tipo: _tipo,
      dadoForaDaFolha: _dadoFora == 0 ? null : _dadoFora,
    );
    _grupoDaLocalidade = GrupoUrbano.doTipo(l.tipo) ?? _grupoDaLocalidade;
    _localidades++;
    return [l];
  }

  List<Ficha> _galeria() {
    final r = _servico.gerarGaleria(
      nivel: _nivel,
      dificuldade: _dificuldade,
      nivelDaAgua: _nivelDaAgua,
      perdidos: _perdidos,
    );
    _nivelDaAgua = r.nivelDaAguaDepois;
    _perdidos = r.perdidosDepois;
    return [r];
  }

  Documento _documento(String nome, List<Ficha> rs) => Documento(
    titulo: rs.length == 1 ? rs.first.titulo : nome,
    subtitulo: '$nome, Guia de Campanha Urbana',
    blocos: [
      for (final r in rs)
        Bloco(
          r.titulo,
          campos: [for (final c in r.campos()) Campo(c.key, c.value)],
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Pagina(
      capa: CapaPagina(
        imagem: Ilustracoes.capaUrbano,
        recolhida: _resultados.isNotEmpty,
        titulo: 'Cidades',
        abertura:
            'Quando o grupo chega à cidade, ninguém fica parado: role quem '
            'mora ali, o que se comenta nas tavernas e o que espera em cada '
            'esquina. Tabelas do Guia de Campanha Urbana.',
        acoes: [
          FilledButton(
            onPressed: () => _rolar('localidade', _localidade),
            child: const Text('Nova localidade'),
          ),
        ],
      ),
      corpo: Grade(
        larguraMinima: 340,
        espaco: 20,
        children: [
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Localidade',
            fonte: 'Grupos urbanos, p. 88 a 95',
            controles: [
              Seletor<TipoLocalidade>(
                rotulo: 'Tamanho',
                valor: _tipo,
                opcoes: TipoLocalidade.values,
                nome: (t) => t.rotulo,
                aoMudar: (v) => setState(() => _tipo = v),
              ),
              if (_tipo == TipoLocalidade.cidade) ...[
                const SizedBox(height: 10),
                Seletor<int>(
                  rotulo: 'Dado que caiu fora da folha',
                  valor: _dadoFora,
                  opcoes: const [0, 1, 2, 3, 4, 5, 6, 7],
                  nome: (n) => switch (n) {
                    0 => 'Nenhum, os sete caíram na folha',
                    1 => 'Dado 1, o diferente',
                    _ => 'Dado $n',
                  },
                  aoMudar: (v) => setState(() => _dadoFora = v),
                ),
              ],
            ],
            botoes: {
              'Rolar localidade': () => _rolar('localidade', _localidade),
            },
            resultados: _resultados['localidade'],
            documento: (rs) => _documento('Localidade', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Habitante',
            fonte: 'Classe social e ocupação, p. 16',
            botoes: {
              'Rolar habitante': () =>
                  _rolar('npc', () => [_servico.gerarNpc()]),
            },
            resultados: _resultados['npc'],
            documento: (rs) => _documento('Habitante', rs),
          ),
          CartaoMercado(
            grupoDaLocalidade: _grupoDaLocalidade,
            localidades: _localidades,
          ),
          const CartaoImpostos(),
          CartaoTaverna(quadroDeAvisos: _servico.gerarQuadroDeAnuncios),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Rumores e sussurros',
            fonte: 'Rumor tradicional e sussurros, p. 19 a 21',
            botoes: {
              'Rumor': () => _rolar('rumor', () => [_servico.gerarRumor()]),
              'Noite na taverna': () =>
                  _rolar('rumor', _servico.gerarRumoresDaNoite),
              'Sussurro': () =>
                  _rolar('rumor', () => [_servico.gerarSussurro()]),
            },
            resultados: _resultados['rumor'],
            documento: (rs) => _documento('Rumores', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Quadro de avisos',
            fonte: 'Tavernas rústicas e padrão, p. 31 a 33',
            botoes: {
              'Um anúncio': () =>
                  _rolar('avisos', () => [_servico.gerarAnuncio()]),
              'Quadro inteiro': () =>
                  _rolar('avisos', () => [_servico.gerarQuadroDeAnuncios()]),
            },
            resultados: _resultados['avisos'],
            documento: (rs) => _documento('Quadro de avisos', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Testando Status',
            fonte: 'Chance em 1d6 pelo Status do distrito, p. 11',
            controles: [
              Seletor<StatusDistrito>(
                rotulo: 'Distrito',
                valor: _statusTeste,
                opcoes: StatusDistrito.values,
                nome: (s) => s.rotulo,
                aoMudar: (v) => setState(() => _statusTeste = v),
              ),
            ],
            botoes: {
              'Testar Status': () =>
                  _rolar('status', () => [testarStatus(_statusTeste, _dados)]),
            },
            resultados: _resultados['status'],
            documento: (rs) => _documento('Testando Status', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Pelas ruas',
            fonte: 'Eventos urbanos, p. 58 a 68',
            controles: [
              Seletor<StatusDistrito>(
                rotulo: 'Distrito',
                valor: _statusRua,
                opcoes: StatusDistrito.values,
                nome: (s) => s.rotulo,
                aoMudar: (v) => setState(() => _statusRua = v),
              ),
              const SizedBox(height: 10),
              Seletor<PeriodoDoDia>(
                rotulo: 'Período',
                valor: _periodo,
                opcoes: PeriodoDoDia.values,
                nome: (p) => p.rotulo,
                aoMudar: (v) => setState(() => _periodo = v),
              ),
              ChaveRotulada(
                'Testar se algo acontece',
                _testarChance,
                (v) => setState(() => _testarChance = v),
              ),
              if (_periodo == PeriodoDoDia.noite)
                ChaveRotulada(
                  'Crime noturno na lista de Crime do dia',
                  _crimeNaListaDiurna,
                  (v) => setState(() => _crimeNaListaDiurna = v),
                ),
            ],
            botoes: {
              'Rolar evento': () => _rolar(
                'rua',
                () => [
                  _servico.gerarEncontro(
                    status: _statusRua,
                    periodo: _periodo,
                    testarChance: _testarChance,
                    crimeNoturnoNaListaDiurna: _crimeNaListaDiurna,
                  ),
                ],
              ),
            },
            resultados: _resultados['rua'],
            documento: (rs) => _documento('Pelas ruas', rs),
          ),
          const CartaoGuarda(),
          const CartaoJulgamento(),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Construção abandonada',
            fonte: 'Construções, p. 55 a 57',
            controles: [
              Seletor<StatusDistrito>(
                rotulo: 'Distrito',
                valor: _statusConstrucao,
                opcoes: StatusDistrito.values,
                nome: (s) => s.rotulo,
                aoMudar: (v) => setState(() => _statusConstrucao = v),
              ),
              ChaveRotulada(
                'Rolar a procura antes',
                _procurar,
                (v) => setState(() => _procurar = v),
              ),
            ],
            botoes: {
              'Rolar construção': () => _rolar(
                'construcao',
                () => [
                  _servico.gerarConstrucao(
                    status: _statusConstrucao,
                    procurar: _procurar,
                  ),
                ],
              ),
            },
            resultados: _resultados['construcao'],
            documento: (rs) => _documento('Construção', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Galerias e esgotos',
            fonte: 'Reconhecimento, água e encontros, p. 49 a 55',
            controles: [
              Seletor<NivelDoGrupo>(
                rotulo: 'Nível do grupo',
                valor: _nivel,
                opcoes: NivelDoGrupo.values,
                nome: (n) => n.rotulo,
                aoMudar: (v) => setState(() => _nivel = v),
              ),
              const SizedBox(height: 10),
              Seletor<DificuldadeEncontro>(
                rotulo: 'Dificuldade',
                valor: _dificuldade,
                opcoes: DificuldadeEncontro.values,
                nome: (d) => d.rotulo,
                aoMudar: (v) => setState(() => _dificuldade = v),
              ),
              const SizedBox(height: 10),
              Seletor<NivelDaAgua>(
                // A chave refaz o campo quando um evento muda o nível.
                key: ValueKey('agua-${_nivelDaAgua.name}'),
                rotulo: 'Nível da água',
                valor: _nivelDaAgua,
                opcoes: NivelDaAgua.values,
                nome: (n) => n.rotulo,
                aoMudar: (v) => setState(() => _nivelDaAgua = v),
              ),
              ChaveRotulada(
                'Grupo perdido',
                _perdidos,
                (v) => setState(() => _perdidos = v),
              ),
            ],
            botoes: {'Reconhecer galeria': () => _rolar('galeria', _galeria)},
            resultados: _resultados['galeria'],
            documento: (rs) => _documento('Galerias', rs),
          ),
          CartaoGerador(
            secao: Secao.urbano,
            titulo: 'Telhados',
            fonte: 'Tipos de telhado, p. 48',
            controles: [
              Seletor<StatusDistrito>(
                rotulo: 'Distrito',
                valor: _statusTelhado,
                opcoes: StatusDistrito.values,
                nome: (s) => s.rotulo,
                aoMudar: (v) => setState(() => _statusTelhado = v),
              ),
            ],
            botoes: {
              'Rolar telhado': () => _rolar(
                'telhado',
                () => [_servico.gerarTelhado(status: _statusTelhado)],
              ),
            },
            resultados: _resultados['telhado'],
            documento: (rs) => _documento('Telhados', rs),
          ),
        ],
      ),
    );
  }
}
