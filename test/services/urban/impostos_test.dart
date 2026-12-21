import 'package:dungeon_forge/services/urban/impostos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sem nada para cobrar a entrada fica vazia', () {
    expect(const EntradaNaCidade().vazia, isTrue);
  });

  test('pedágio, armas e imposto comercial', () {
    const e = EntradaNaCidade(
      pessoas: 4,
      cavalos: 2,
      animais: 1,
      eixos: 1,
      armas: 3,
      cargaPo: 200,
      destino: DestinoDaCarga.venda,
    );
    // 4 PC + 2 PP + 1 PC + 5 PP = 7 PP e 5 PC.
    expect(e.pedagio, 75);
    expect(e.taxaDeArmas, 300);
    expect(e.taxaDaCarga, 2000);
    expect(e.titulo, 'Na entrada: 23 PO, 7 PP e 5 PC');
    final campos = Map.fromEntries(e.campos());
    expect(
      campos['Pedágio'],
      '4 pessoas a 1 PC, 2 cavalos a 1 PP, 1 cabeça a 1 PC, 1 eixo a 5 PP: '
      '7 PP e 5 PC',
    );
    expect(campos['Taxa de armas'], '3 armas registradas a 1 PO: 3 PO');
    expect(campos['Imposto comercial'], '10% de 200 PO: 20 PO');
  });

  test('armazenagem é por mês', () {
    const e = EntradaNaCidade(
      cargaPo: 150,
      destino: DestinoDaCarga.guarda,
      meses: 3,
    );
    expect(e.taxaDaCarga, 4500);
    expect(
      Map.fromEntries(e.campos())['Taxa de armazenagem'],
      '10% de 150 PO por mês, 3 meses: 45 PO',
    );
  });

  test('docas: 50 PO por mastro ao dia, 10 PO fundeado', () {
    const atracado = EntradaNaCidade(mastros: 2, dias: 3);
    expect(atracado.taxaDasDocas, 30000);
    expect(
      Map.fromEntries(atracado.campos())['Taxa de atracagem'],
      '2 mastros por 3 dias a 50 PO: 300 PO',
    );
    const fundeado = EntradaNaCidade(mastros: 1, fundeado: true);
    expect(
      Map.fromEntries(fundeado.campos())['Taxa da âncora'],
      '1 mastro por 1 dia a 10 PO: 10 PO',
    );
  });

  test('a tabela de consulta traz todos os impostos', () {
    final chaves = const TabelaDeImpostos().campos().map((c) => c.key);
    expect(chaves, contains('Funerária'));
    expect(chaves, contains('Pedágio'));
    expect(chaves, hasLength(11));
  });

  test('propriedade fora das muralhas: 2% ao ano, não uma vez só (p.27)', () {
    final propriedade = const TabelaDeImpostos()
        .campos()
        .firstWhere((c) => c.key == 'Propriedade, por ano')
        .value;
    expect(propriedade, contains('2%'));
    expect(propriedade, isNot(contains('uma vez só')));
  });
}
