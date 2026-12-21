import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/services/mapa/mapa_masmorra.dart';
import 'package:flutter_test/flutter_test.dart';

import 'foto.dart';

/// Os Salvos guardam só a receita do mapa (semente, salas, porte) e refazem
/// a planta ao abrir. Se o gerador mudar, o mapa salvo muda junto: esta foto
/// torna essa mudança deliberada.
void main() {
  String descrever(String nome, MapaMasmorra m) {
    String n(double v) => v.toStringAsFixed(3);
    final b = StringBuffer()
      ..writeln('# $nome')
      ..writeln('tamanho ${m.largura}x${m.altura} principal ${m.salaPrincipal}')
      ..writeln('escada ${m.escada}');
    for (final s in m.salas) {
      final rotulo = s.rotulo == null ? '' : ' rotulo ${n(s.rotulo!.$1)},${n(s.rotulo!.$2)}';
      b.writeln(
        'sala ${s.numero} ${s.x},${s.y} ${s.largura}x${s.altura}'
        ' colunas ${s.colunas.length}$rotulo',
      );
    }
    for (final p in m.portas) {
      b.writeln('porta ${p.x},${p.y} ${p.vertical ? 'v' : 'h'} ${p.tipo.name}');
    }
    final piso = m.piso.toList()..sort();
    b
      ..writeln('piso ${piso.length} ${resumo(piso)}')
      ..writeln(
        'paredes ${m.paredes.length} '
        '${resumo([for (final p in m.paredes) '${n(p.x1)},${n(p.y1)},${n(p.x2)},${n(p.y2)}'])}',
      )
      ..writeln('hachura ${m.hachura.length} ${resumo(m.hachura.map(n))}');
    return b.toString();
  }

  test('masmorras com semente fixa saem sempre iguais', () {
    final b = StringBuffer();
    for (final porte in ['Pequena', 'Média', 'Grande']) {
      for (final salas in [1, 6, 25, 80]) {
        for (final semente in [1, 104729]) {
          final receita = ReceitaMapa(
            salas: salas,
            porte: porte,
            secretas: [if (salas > 2) 2, if (salas > 4) salas],
            semente: semente,
          );
          b.write(descrever('$porte $salas salas, semente $semente', gerarMapaDe(receita)));
        }
      }
    }
    // Salas com tamanho fixo (as salas sorteadas na Tabela 9.2).
    for (final semente in [3, 31337]) {
      final receita = ReceitaMapa(
        salas: 6,
        porte: 'Média',
        secretas: const [3],
        semente: semente,
        tamanhos: const [(4, 6), (2, 2), (8, 5), (3, 3), (6, 6), (2, 4)],
      );
      b.write(descrever('tamanhos fixos, semente $semente', gerarMapaDe(receita)));
    }
    conferirFoto('mapa_masmorra', b.toString());
  });

  test('cavernas com semente fixa saem sempre iguais', () {
    const camaras = [
      CamaraPlanta(pai: null, forma: FormaCamara.larga, largura: 12, comprimento: 9),
      CamaraPlanta(pai: 0, forma: FormaCamara.tunelEstreito, comprimento: 15),
      CamaraPlanta(pai: 1, forma: FormaCamara.pequena, largura: 4, comprimento: 6),
      CamaraPlanta(pai: 1, forma: FormaCamara.curvaEsquerda, comprimento: 9),
      CamaraPlanta(pai: 3, forma: FormaCamara.larga, largura: 20, comprimento: 12),
      CamaraPlanta(pai: 0, forma: FormaCamara.curvaDireita, comprimento: 6),
      CamaraPlanta(pai: 5, forma: FormaCamara.tunelBaixo, comprimento: 12),
      CamaraPlanta(pai: 6, forma: FormaCamara.pequena, largura: 3, comprimento: 3),
    ];
    final b = StringBuffer();
    for (final semente in [1, 7919, 104729, 31337]) {
      final receita = ReceitaMapa(
        salas: camaras.length,
        porte: 'Média',
        secretas: const [],
        semente: semente,
        camaras: camaras,
      );
      b.write(descrever('caverna, semente $semente', gerarMapaDe(receita)));
    }
    conferirFoto('mapa_caverna', b.toString());
  });
}
