// services/urban/impostos.dart
//
// Impostos e taxas de um grupo urbano (Guia de Campanha Urbana pp. 26–29).

import '../../models/ficha.dart';
import '../../utils/money_format.dart';

/// O que se faz com a carga que entra na cidade.
enum DestinoDaCarga {
  nenhuma('Sem carga'),
  venda('Para vender (imposto comercial)'),
  guarda('Só para guardar (armazenagem)');

  const DestinoDaCarga(this.rotulo);
  final String rotulo;
}

/// Pedágio, armas, carga e docas de quem chega (pp. 27–29).
class EntradaNaCidade implements Ficha {
  final int pessoas;
  final int cavalos;
  final int animais;
  final int eixos;
  final int armas;

  /// Valor declarado da carga, em PO.
  final int cargaPo;
  final DestinoDaCarga destino;

  /// Meses de armazenagem (mínimo 1 quando há carga guardada).
  final int meses;
  final int mastros;
  final int dias;

  /// Fundeado ao largo em vez de atracado nas docas.
  final bool fundeado;

  const EntradaNaCidade({
    this.pessoas = 0,
    this.cavalos = 0,
    this.animais = 0,
    this.eixos = 0,
    this.armas = 0,
    this.cargaPo = 0,
    this.destino = DestinoDaCarga.nenhuma,
    this.meses = 1,
    this.mastros = 0,
    this.dias = 1,
    this.fundeado = false,
  });

  // Pedágio (p. 29), em PC.
  static const _pessoa = 1;
  static const _cavalo = 10;
  static const _animal = 1;
  static const _eixo = 50;

  int get pedagio =>
      pessoas * _pessoa + cavalos * _cavalo + animais * _animal + eixos * _eixo;

  /// 1 PO por arma registrada (p. 28).
  int get taxaDeArmas => armas * 100;

  /// 10% do declarado, uma vez para vender ou por mês para guardar
  /// (pp. 27–28), em PC.
  int get taxaDaCarga => switch (destino) {
    DestinoDaCarga.nenhuma => 0,
    DestinoDaCarga.venda => cargaPo * 10,
    DestinoDaCarga.guarda => cargaPo * 10 * meses,
  };

  /// 50 PO por mastro ao dia atracado, 10 PO fundeado (p. 28), em PC.
  int get taxaDasDocas => mastros * dias * (fundeado ? 1000 : 5000);

  int get total => pedagio + taxaDeArmas + taxaDaCarga + taxaDasDocas;

  bool get vazia => total == 0;

  @override
  String get titulo => 'Na entrada: ${formatarPc(total)}';

  String _vezes(int n, String um, String varios, String preco) =>
      '$n ${n == 1 ? um : varios} a $preco';

  @override
  List<MapEntry<String, String>> campos() => [
    if (pedagio > 0)
      MapEntry(
        'Pedágio',
        '${[if (pessoas > 0) _vezes(pessoas, 'pessoa', 'pessoas', '1 PC'), if (cavalos > 0) _vezes(cavalos, 'cavalo', 'cavalos', '1 PP'), if (animais > 0) _vezes(animais, 'cabeça', 'cabeças', '1 PC'), if (eixos > 0) _vezes(eixos, 'eixo', 'eixos', '5 PP')].join(', ')}: ${formatarPc(pedagio)}',
      ),
    if (armas > 0)
      MapEntry(
        'Taxa de armas',
        '${_vezes(armas, 'arma registrada', 'armas registradas', '1 PO')}: '
            '${formatarPc(taxaDeArmas)}',
      ),
    if (taxaDaCarga > 0)
      MapEntry(
        destino == DestinoDaCarga.venda
            ? 'Imposto comercial'
            : 'Taxa de armazenagem',
        destino == DestinoDaCarga.venda
            ? '10% de ${formatMilhar(cargaPo)} PO: ${formatarPc(taxaDaCarga)}'
            : '10% de ${formatMilhar(cargaPo)} PO por mês, '
                  '$meses ${meses == 1 ? 'mês' : 'meses'}: '
                  '${formatarPc(taxaDaCarga)}',
      ),
    if (taxaDasDocas > 0)
      MapEntry(
        fundeado ? 'Taxa da âncora' : 'Taxa de atracagem',
        '$mastros ${mastros == 1 ? 'mastro' : 'mastros'} por '
        '$dias ${dias == 1 ? 'dia' : 'dias'} a '
        '${fundeado ? '10' : '50'} PO: ${formatarPc(taxaDasDocas)}',
      ),
    if (pedagio > 0)
      const MapEntry(
        'Quem paga pedágio',
        'Em cidades muradas é a taxa de portão; nos grupos menores, só os '
            'de fora pagam pela estrada ou pela ponte.',
      ),
  ];
}

/// Os outros impostos, para consulta (pp. 27–29).
class TabelaDeImpostos implements Ficha {
  const TabelaDeImpostos();

  @override
  String get titulo => 'Impostos e taxas';

  @override
  List<MapEntry<String, String>> campos() => const [
    MapEntry(
      'Propriedade, por ano',
      'Imóvel comercial 3%, residencial 5%. Fora das muralhas de cidades e '
          'metrópoles, taxa fixa de 2%. Há cidades que cobram por piso e por '
          'janela.',
    ),
    MapEntry('Comercial', '10% do valor declarado da mercadoria que entra.'),
    MapEntry('Feira, por mês', 'De 1 a 5 PO por barraca.'),
    MapEntry(
      'Ferramentas (guildas), por ano',
      '10% da renda da guilda. Cada membro paga 12% a 15% do que ganha; '
          'de fora, 20% de cada serviço.',
    ),
    MapEntry('Cerveja, por mês', '10% do que a casa vende de bebida própria.'),
    MapEntry('Armazenagem, por mês', '10% do declarado.'),
    MapEntry('Atracagem, por dia', '50 PO por mastro; fundeado, 10 PO.'),
    MapEntry('Armas', '1 PO por arma registrada na entrada.'),
    MapEntry('Funerária', 'Enterro 3 PO, cremação 10 PO.'),
    MapEntry(
      'Pedágio',
      'Pessoa a pé 1 PC, cavalo 1 PP, cabeça de animal 1 PC, eixo de carro '
          'ou carroça 5 PP.',
    ),
    MapEntry(
      'Extras',
      'Depois de catástrofes, crimes demais ou secas, o governo cria '
          'cobranças novas ou sobe as alíquotas.',
    ),
  ];
}
