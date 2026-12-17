import 'dart:math';

import 'package:dungeon_forge/constants/image_path.dart';
import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/documento.dart';
import 'package:dungeon_forge/models/receita_mapa.dart';
import 'package:dungeon_forge/presentation/features/ermos/covil_page.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/presentation/features/ermos/widgets/ficha_achado.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Achado caverna(LairOccupation ocupacao) => Achado(
  tipo: DiscoveryType.lairs,
  titulo: 'Caverna',
  resumo: 'Habitada por ogros.',
  imagem: Ilustracoes.salaCovil,
  terreno: HexTerrain.forest,
  ocupacao: ocupacao,
  plantas: const [
    ReceitaMapa(
      salas: 2,
      porte: 'Média',
      secretas: [],
      semente: 3,
      camaras: [
        CamaraPlanta(
          pai: null,
          forma: FormaCamara.pequena,
          largura: 6,
          comprimento: 6,
        ),
        CamaraPlanta(pai: 0, forma: FormaCamara.tunelBaixo),
      ],
    ),
  ],
  blocos: const [
    Bloco(
      'Câmaras',
      paragrafos: [
        'Câmara 1: Câmara pequena (6 x 6 metros). Vazio.',
        'Câmara 2: Túnel baixo (50 cm de altura). Sem saída.',
      ],
    ),
  ],
);

void main() {
  test('quem volta ao covil e com que chance (Guia Ermos, Tabela 4.13)', () {
    expect(chanceDeVolta(LairOccupation.empty), 1);
    expect(chanceDeVolta(LairOccupation.halfOccupied), 1);
    expect(chanceDeVolta(LairOccupation.halfOccupiedNests), 2);
    expect(chanceDeVolta(LairOccupation.emptyAndAbandoned), isNull);
    expect(chanceDeVolta(LairOccupation.occupied), isNull);
  });

  test('covis com planta: só masmorra (4.14) e caverna (4.16)', () {
    final g = GeradorDeAchados();
    final vistos = <String>{};
    for (var i = 0; i < 200; i++) {
      final a = g.gerar(DiscoveryType.lairs, HexTerrain.forest);
      if (a.titulo == 'Masmorra' || a.titulo == 'Caverna') {
        expect(a.plantas, isNotEmpty, reason: a.titulo);
        expect(a.ocupacao, isNotNull);
        vistos.add(a.titulo);
      } else {
        expect(a.plantas, isEmpty, reason: a.titulo);
      }
    }
    expect(vistos, {'Masmorra', 'Caverna'});
  });

  test('o achado guarda as plantas e a ocupação', () {
    final a = caverna(LairOccupation.halfOccupiedNests);
    final volta = Achado.fromJson(a.toJson());
    expect(volta.ocupacao, LairOccupation.halfOccupiedNests);
    expect(volta.plantas.single.camaras, hasLength(2));
  });

  Future<void> abrir(WidgetTester tester, Achado a, {Random? sorteio}) async {
    tester.view.physicalSize = const Size(1300, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CovilPage(achado: a, sorteio: sorteio),
      ),
    );
    await tester.pump();
  }

  testWidgets('a caverna abre com o mapa, as câmaras e o relógio', (
    tester,
  ) async {
    await abrir(tester, caverna(LairOccupation.empty));
    expect(find.text('Câmaras'), findsWidgets);
    expect(find.textContaining('Túnel baixo'), findsOneWidget);
    expect(
      find.textContaining('1 em 1d6, o dono volta ao covil'),
      findsOneWidget,
    );
  });

  testWidgets('o dono volta ao covil num 1 em 1d6 e não se rola mais', (
    tester,
  ) async {
    await abrir(tester, caverna(LairOccupation.empty), sorteio: Random(1));
    final passar = find.text('Passar um turno');
    for (
      var i = 0;
      i < 40 && find.textContaining('chega!').evaluate().isEmpty;
      i++
    ) {
      await tester.ensureVisible(passar);
      await tester.tap(passar);
      await tester.pump();
    }
    expect(find.textContaining('o dono chega!'), findsOneWidget);
    expect(find.textContaining('já voltou ao covil'), findsOneWidget);
    final antes = find.textContaining('Volta ao covil').evaluate().length;
    await tester.ensureVisible(passar);
    await tester.tap(passar);
    await tester.pump();
    // O registro guarda 8 linhas: a nova não tem rolagem de volta.
    expect(
      find.textContaining('Volta ao covil').evaluate().length,
      lessThanOrEqualTo(antes),
    );
    expect(find.textContaining('Turno').evaluate(), isNotEmpty);
  });

  testWidgets('covil ocupado não rola volta', (tester) async {
    await abrir(tester, caverna(LairOccupation.occupied), sorteio: Random(2));
    final passar = find.text('Passar um turno');
    await tester.ensureVisible(passar);
    await tester.tap(passar);
    await tester.pump();
    expect(find.textContaining('Volta ao covil'), findsNothing);
  });

  testWidgets('a ficha do covil leva à caverna com mapa', (tester) async {
    tester.view.physicalSize = const Size(1300, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: FichaAchado(achado: caverna(LairOccupation.empty)),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Explorar a caverna com mapa'));
    await tester.pumpAndSettle();
    expect(find.byType(CovilPage), findsOneWidget);
  });
}
