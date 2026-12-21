import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/enums/table_enums.dart';
import 'package:dungeon_forge/models/encounter_generation.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_documento.dart';
import 'package:dungeon_forge/presentation/features/encounters/encounters_documento.dart';
import 'package:dungeon_forge/services/exploration/achados.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_documento.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_documento.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_sessao.dart';
import 'package:dungeon_forge/services/gerador_de_masmorras.dart';
import 'package:dungeon_forge/services/encounter_generation_service.dart';
import 'package:dungeon_forge/services/exploration/jornada_ermos.dart';
import 'package:dungeon_forge/services/exploration_service.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';
import 'package:dungeon_forge/models/ficha.dart';
import 'package:dungeon_forge/services/urban/lei.dart';
import 'package:dungeon_forge/services/urban/taverna.dart';
import 'package:dungeon_forge/services/urban/urban_service.dart';
import 'package:dungeon_forge/utils/dice_roller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'foto.dart';

/// Fotos de cada gerador com sementes fixas, pelo mesmo Markdown que o app
/// exporta. Protegem as refatorações (fórmulas de dados num lugar só, os
/// Ermos em pedaços): a saída tem de continuar idêntica.
///
/// Cada foto tem duas partes: o texto inteiro de poucas sementes, para ver
/// o que mudou, e uma linha de resumo por semente, para pegar mudanças
/// raras.
void main() {
  const detalhadas = 3;
  const sementes = 50;

  /// Junta o texto das primeiras sementes e o resumo de todas.
  String foto(String Function(int semente) gerar) {
    final texto = StringBuffer();
    final resumos = StringBuffer();
    for (var s = 1; s <= sementes; s++) {
      final t = gerar(s);
      if (s <= detalhadas) texto.writeln('### semente $s\n$t');
      resumos.writeln('semente $s ${resumo([t])}');
    }
    return '$texto\n## resumos\n$resumos';
  }

  DiceRoller dados(int s) => DiceRoller.withSeed(s);

  test('Masmorras', () {
    final b = StringBuffer();
    final casos = <String, String Function(int)>{
      'livro I': (s) => dungeonParaDocumento(
        GeradorDeMasmorras(dice: dados(s)).generate(level: 3, theme: ''),
      ).toMarkdown(),
      'tabelas de encontro e tesouro por nível': (s) => dungeonParaDocumento(
        GeradorDeMasmorras(dice: dados(s)).generate(
          level: 3,
          theme: '',
          terrainType: TerrainType.subterranean,
          difficultyLevel: DifficultyLevel.challenging,
          partyLevel: PartyLevel.heroic,
          useEncounterTables: true,
          treasureLevel: TreasureLevel.level4to5,
          useTreasureByLevel: true,
        ),
      ).toMarkdown(),
      '12 salas': (s) => dungeonParaDocumento(
        GeradorDeMasmorras(
          dice: dados(s),
        ).generate(level: 3, theme: '', customRoomCount: 12),
      ).toMarkdown(),
      // Itens das Tabelas 8.2 a 8.11 do LB2; 30 salas para sair item mágico.
      'itens mágicos do livro II': (s) => dungeonParaDocumento(
        GeradorDeMasmorras(dice: dados(s)).generate(
          level: 3,
          theme: '',
          customRoomCount: 30,
          itensMagicosDoLivroII: true,
        ),
      ).toMarkdown(),
    };
    casos.forEach((nome, gerar) => b.write('# $nome\n${foto(gerar)}\n'));
    conferirFoto('masmorras', b.toString());
  });

  test('Encontros', () {
    final b = StringBuffer();
    for (final terreno in TerrainType.values) {
      for (final dificuldade in DifficultyLevel.values) {
        for (final nivel in PartyLevel.values) {
          b.write('# ${terreno.name} ${dificuldade.name} ${nivel.name}\n');
          // Só o resumo: são muitas combinações.
          for (var s = 1; s <= 20; s++) {
            final servico = EncounterGenerationService(diceRoller: dados(s));
            final e = servico.generateEncounter(
              EncounterGenerationRequest(
                terrainType: terreno,
                difficultyLevel: dificuldade,
                partyLevel: nivel,
              ),
            );
            b.writeln(
              'semente $s ${resumo([
                encontrosParaDocumento(e, [e]).toMarkdown(),
              ])}',
            );
          }
        }
      }
    }
    b.write('# texto\n');
    b.write(
      foto((s) {
        final servico = EncounterGenerationService(diceRoller: dados(s));
        final testes = servico.checksForHex(
          terrain: TerrainType.forests,
          danger: DangerLevel.dangerous,
          exploring: true,
          hunting: true,
        );
        final e = servico.generateEncounter(
          const EncounterGenerationRequest(
            terrainType: TerrainType.forests,
            difficultyLevel: DifficultyLevel.medium,
            partyLevel: PartyLevel.beginners,
          ),
        );
        return [
          for (final t in testes) linhaDoTeste(t),
          encontrosParaDocumento(e, [e], testes: testes).toMarkdown(),
        ].join('\n');
      }),
    );
    conferirFoto('encontros', b.toString());
  });

  test('Ermos: descobertas', () {
    final b = StringBuffer();
    for (final tipo in DiscoveryType.values) {
      for (final terreno in HexTerrain.values) {
        b.write('# ${tipo.name} ${terreno.name}\n');
        String gerar(int s) {
          final g = GeradorDeAchados(ExplorationService(dados: dados(s)));
          final a = g.gerar(tipo, terreno, comRio: s.isEven);
          // "Seguir o curso" de rios e estradas continua o mesmo achado.
          final seguiu = a.curso == null ? null : g.seguir(a);
          return '${ermosParaDocumento(a, const []).toMarkdown()}\nseguir: $seguiu';
        }

        if (terreno == HexTerrain.forest) {
          b.write(foto(gerar));
        } else {
          for (var s = 1; s <= sementes; s++) {
            b.writeln('semente $s ${resumo([gerar(s)])}');
          }
        }
      }
    }
    conferirFoto('ermos_descobertas', b.toString());
  });

  test('Ermos: explorar e viajar', () {
    final b = StringBuffer('# explorar\n');
    b.write(
      foto((s) {
        final g = GeradorDeAchados(ExplorationService(dados: dados(s)));
        final linhas = <String>[];
        for (var i = 1; i <= 12; i++) {
          final hex = g.explorar(
            numero: i,
            terreno: HexTerrain.values[i % HexTerrain.values.length],
            selvagem: i % 3 != 0,
            comRio: i.isEven,
          );
          linhas.add(linhaDoDiario(hex));
          if (hex.achado != null) {
            linhas.add(ermosParaDocumento(hex.achado, const []).toMarkdown());
          }
        }
        return linhas.join('\n');
      }),
    );
    b.write('\n# jornada\n');
    b.write(
      foto((s) {
        final j = JornadaErmos(dados(s));
        var atual = HexTerrain.plain;
        var perigo = DangerLevel.normal;
        final linhas = <String>[];
        for (var i = 0; i < 30; i++) {
          final p = j.seguir(
            atual: atual,
            clima: ClimaHex.values[i % 3],
            perigo: perigo,
            caminho: CaminhoHex.values[i % 3],
            marcha: i % 4 == 0,
            navegacaoLivre: i % 5 != 0,
            nevoeiro: i % 7 == 0,
          );
          linhas.add(
            '${p.dadoDoHex} ${p.terreno.name} ${p.perigo.name} '
            '${p.custo} ${p.navegacao?.texto}',
          );
          atual = p.terreno;
          perigo = p.perigo;
        }
        return linhas.join('\n');
      }),
    );
    conferirFoto('ermos_jornada', b.toString());
  });

  test('Cidades', () {
    String texto(ResultadoUrbano r) => [
      r.titulo,
      for (final c in r.campos()) '${c.key}: ${c.value}',
    ].join('\n');

    final b = StringBuffer();
    final casos = <String, String Function(UrbanService)>{
      for (final tipo in TipoLocalidade.values)
        'localidade ${tipo.name}': (u) => texto(u.gerarLocalidade(tipo: tipo)),
      'npc': (u) => texto(u.gerarNpc()),
      'rumor': (u) => texto(u.gerarRumor()),
      'rumores da noite': (u) => u.gerarRumoresDaNoite().map(texto).join('\n'),
      'sussurro': (u) => texto(u.gerarSussurro()),
      'anúncio': (u) => texto(u.gerarAnuncio()),
      'quadro de anúncios': (u) => texto(u.gerarQuadroDeAnuncios()),
      for (final status in StatusDistrito.values) ...{
        'construção ${status.name}': (u) =>
            texto(u.gerarConstrucao(status: status)),
        'construção procurando ${status.name}': (u) =>
            texto(u.gerarConstrucao(status: status, procurar: true)),
        'encontro de dia ${status.name}': (u) =>
            texto(u.gerarEncontro(status: status, testarChance: true)),
        'encontro de noite ${status.name}': (u) =>
            texto(u.gerarEncontro(status: status, periodo: PeriodoDoDia.noite)),
        'telhado ${status.name}': (u) => texto(u.gerarTelhado(status: status)),
      },
      for (final agua in NivelDaAgua.values)
        'galeria ${agua.name}': (u) => texto(
          u.gerarGaleria(
            nivel: NivelDoGrupo.heroico,
            dificuldade: DificuldadeEncontro.desafiador,
            nivelDaAgua: agua,
            perdidos: agua.index.isOdd,
          ),
        ),
      'encontro no esgoto': (u) => texto(u.gerarEncontroEsgoto()),
    };
    casos.forEach((nome, gerar) {
      b.write(
        '# $nome\n${foto((s) => gerar(UrbanService(roller: dados(s))))}\n',
      );
    });
    conferirFoto('cidades', b.toString());
  });

  test('A cidade que funciona', () {
    String texto(Ficha f) => [
      f.titulo,
      for (final c in f.campos()) '${c.key}: ${c.value}',
    ].join('\n');

    final b = StringBuffer();
    final casos = <String, String Function(DiceRoller)>{
      for (final tipo in TipoDeTaverna.values)
        for (final categoria in CategoriaDeTaverna.values)
          '${tipo.name} ${categoria.name}': (d) => GeradorDeTaverna(
            d,
          ).abrir(tipo: tipo, categoria: categoria).map(texto).join('\n'),
      'rinha': (d) => texto(GeradorDeTaverna(d).rinha()),
      'guarda': (d) => texto(GeradorDaLei(d).chamar(status: 3)),
      'suborno': (d) => texto(GeradorDaLei(d).subornar()),
      'reforços': (d) => texto(GeradorDaLei(d).reforcos()),
      for (final grau in GrauDoCrime.values) ...{
        'julgamento ${grau.name}': (d) =>
            texto(GeradorDaLei(d).julgar(grau: grau, modificador: -1)),
        'fugitivo ${grau.name}': (d) => texto(GeradorDaLei(d).fugitivo(grau)),
      },
      for (final classe in ClasseDoLivroII.values)
        'pena do Livro II ${classe.name}': (d) =>
            texto(GeradorDaLei(d).penaDoLivroII(classe)),
    };
    casos.forEach((nome, gerar) {
      b.write('# $nome\n${foto((s) => gerar(dados(s)))}\n');
    });
    conferirFoto('cidade_que_funciona', b.toString());
  });

  test('Solo Dragon', () {
    conferirFoto(
      'solo',
      foto((s) {
        final sessao = SessaoSolo(SoloDragonService.withSeed(s));
        for (var i = 0; i < 2000 && !sessao.misterioDesvendado; i++) {
          sessao.avancar();
        }
        sessao.abrirCamaraFinal();
        return sessaoParaDocumento(sessao).toMarkdown();
      }),
    );
  });
}
