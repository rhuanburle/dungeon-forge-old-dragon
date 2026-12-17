import 'package:flutter/material.dart';

import '../../../app/secoes.dart';
import '../../../constants/image_path.dart';
import '../../../models/documento.dart';
import '../../../services/urban/urban_service.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_theme.dart';
import '../../shared/widgets/acoes_documento.dart';
import '../../shared/widgets/pagina.dart';
import '../../shared/widgets/parchment.dart';
import '../../../utils/texto.dart';

/// Geradores do Guia de Campanha Urbana, um cartão por tabela.
class UrbanoPage extends StatefulWidget {
  const UrbanoPage({super.key});

  @override
  State<UrbanoPage> createState() => _UrbanoPageState();
}

class _UrbanoPageState extends State<UrbanoPage> {
  final _servico = UrbanService();

  TipoLocalidade _tipo = TipoLocalidade.pequenaAleatoria;

  /// Dado (1 a 7) que caiu fora da Ficha de Cidades; 0 = nenhum (p. 88).
  int _dadoFora = 0;
  StatusDistrito _statusRua = StatusDistrito.status3;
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

  final Map<String, List<ResultadoUrbano>> _resultados = {};

  void _rolar(String chave, List<ResultadoUrbano> Function() gerar) {
    setState(() => _resultados[chave] = gerar());
  }

  List<ResultadoUrbano> _localidade() => [
    _servico.gerarLocalidade(
      tipo: _tipo,
      dadoForaDaFolha: _dadoFora == 0 ? null : _dadoFora,
    ),
  ];

  List<ResultadoUrbano> _galeria() {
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

  Documento _documento(String nome, List<ResultadoUrbano> rs) => Documento(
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
          _Gerador(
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
          _Gerador(
            titulo: 'Habitante',
            fonte: 'Classe social e ocupação, p. 16',
            botoes: {
              'Rolar habitante': () =>
                  _rolar('npc', () => [_servico.gerarNpc()]),
            },
            resultados: _resultados['npc'],
            documento: (rs) => _documento('Habitante', rs),
          ),
          _Gerador(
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
          _Gerador(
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
          _Gerador(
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
              _Chave(
                'Testar se algo acontece',
                _testarChance,
                (v) => setState(() => _testarChance = v),
              ),
              if (_periodo == PeriodoDoDia.noite)
                _Chave(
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
          _Gerador(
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
              _Chave(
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
          _Gerador(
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
              _Chave(
                'Grupo perdido',
                _perdidos,
                (v) => setState(() => _perdidos = v),
              ),
            ],
            botoes: {'Reconhecer galeria': () => _rolar('galeria', _galeria)},
            resultados: _resultados['galeria'],
            documento: (rs) => _documento('Galerias', rs),
          ),
          _Gerador(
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

class _Chave extends StatelessWidget {
  final String texto;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  const _Chave(this.texto, this.valor, this.aoMudar);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(texto, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ],
      ),
    );
  }
}

class _Gerador extends StatelessWidget {
  final String titulo;
  final String fonte;
  final List<Widget> controles;
  final Map<String, VoidCallback> botoes;
  final List<ResultadoUrbano>? resultados;
  final Documento Function(List<ResultadoUrbano>) documento;

  const _Gerador({
    required this.titulo,
    required this.fonte,
    this.controles = const [],
    required this.botoes,
    required this.resultados,
    required this.documento,
  });

  @override
  Widget build(BuildContext context) {
    final rs = resultados;
    final entradas = botoes.entries.toList();
    return Painel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TituloSecao(titulo, subtitulo: fonte),
          ...controles,
          if (controles.isNotEmpty) const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < entradas.length; i++)
                i == 0
                    ? FilledButton(
                        onPressed: entradas[i].value,
                        child: Text(entradas[i].key),
                      )
                    : OutlinedButton(
                        onPressed: entradas[i].value,
                        child: Text(entradas[i].key),
                      ),
            ],
          ),
          if (rs != null && rs.isNotEmpty) ...[
            const Divider(height: 28),
            for (final r in rs) ...[
              Text(
                r.titulo,
                style: AppTheme.display(19, color: AppColors.primary),
              ),
              const SizedBox(height: 8),
              for (final c in r.campos())
                LinhaFicha(c.key, ajustarTexto(c.value)),
              if (r != rs.last) const SizedBox(height: 8),
            ],
            AcoesDocumento(
              secao: Secao.urbano,
              documento: () => documento(rs),
              compacto: true,
            ),
          ],
        ],
      ),
    );
  }
}
