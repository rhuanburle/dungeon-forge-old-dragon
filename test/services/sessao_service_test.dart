import 'dart:io';

import 'package:dungeon_forge/enums/exploration_enums.dart';
import 'package:dungeon_forge/models/dungeon.dart';
import 'package:dungeon_forge/models/room.dart';
import 'package:dungeon_forge/presentation/features/dungeon/dungeon_documento.dart';
import 'package:dungeon_forge/presentation/features/ermos/ermos_achados.dart';
import 'package:dungeon_forge/presentation/features/solo_dragon/solo_sessao.dart';
import 'package:dungeon_forge/presentation/shared/widgets/edicao.dart';
import 'package:dungeon_forge/services/relogio_turnos.dart';
import 'package:dungeon_forge/services/dungeon_generator_refactored.dart';
import 'package:dungeon_forge/services/sessao_service.dart';
import 'package:dungeon_forge/services/solo_dragon/solo_dragon_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  group('Sessão guardada no navegador', () {
    late Directory pasta;

    setUp(() async {
      pasta = await Directory.systemTemp.createTemp('sessao_test');
      Hive.init(pasta.path);
      SessaoService.instance.usarCaixa(await Hive.openBox<String>('sessao'));
    });

    tearDown(() async {
      SessaoService.instance.usarCaixa(null);
      await Hive.deleteFromDisk();
      await pasta.delete(recursive: true);
    });

    test('grava e lê; versão diferente é descartada', () async {
      final s = SessaoService.instance;
      s.gravar('solo', {'a': 1});
      expect(s.ler('solo')?['a'], 1);
      expect(s.ler('ermos'), isNull);
      await Hive.box<String>('sessao').put('velha', '{"v": 0, "a": 1}');
      expect(s.ler('velha'), isNull);
      s.apagar('solo');
      expect(s.ler('solo'), isNull);
    });
  });

  test('sem armazenamento, ler devolve nulo e gravar não falha', () {
    SessaoService.instance.usarCaixa(null);
    SessaoService.instance.gravar('solo', {'a': 1});
    expect(SessaoService.instance.ler('solo'), isNull);
  });

  test('Solo Dragon: a aventura volta igual depois de recarregar', () {
    final s = SessaoSolo(SoloDragonService.withSeed(5));
    for (var i = 0; i < 12; i++) {
      s.avancar();
      s.procurarPortaSecreta();
    }
    s.novoAjudante();
    s.ferir(3);
    s.mudarBarulho(true);
    s.acender(FonteDeLuz.lamparina);
    s.passarTurno();
    s.passarTurno();
    s.perguntar('Há alguém aqui?');
    final json = s.toJson();

    final volta = SessaoSolo(SoloDragonService.withSeed(99));
    expect(volta.restaurar(json), isTrue);
    expect(volta.toJson(), json);
    expect(volta.comodos.length, s.comodos.length);
    expect(volta.quadro.remainingA, s.quadro.remainingA);
    expect(volta.diario.first.titulo, s.diario.first.titulo);
  });

  test('Solo Dragon: sessão de antes do relógio volta com os turnos', () {
    final s = SessaoSolo(SoloDragonService.withSeed(5))
      ..avancar()
      ..passarTurno()
      ..passarTurno()
      ..passarTurno();
    final antiga = s.toJson()
      ..remove('relogio')
      ..['turnos'] = 3;
    final volta = SessaoSolo(SoloDragonService.withSeed(99));
    expect(volta.restaurar(antiga), isTrue);
    expect(volta.turnos, 3);
    expect(volta.relogio.barulho, isFalse);
    expect(volta.comodos.length, s.comodos.length);
  });

  test('Solo Dragon: JSON estragado não muda a aventura atual', () {
    final s = SessaoSolo(SoloDragonService.withSeed(5))..avancar();
    final antes = s.toJson();
    expect(s.restaurar({'masmorra': 'nada'}), isFalse);
    expect(s.toJson(), antes);
  });

  test('Ermos: Hex com achado e trechos seguidos voltam iguais', () {
    final gerador = GeradorDeAchados();
    final rio = gerador.curso(
      gerador.servico.generateRiversRoadsIslandsWithRolls(
        isOcean: false,
        hasRiver: false,
        typeRoll: 1,
        directionRoll: 1,
      ),
      HexTerrain.forest,
    );
    gerador.seguir(rio);
    final hex = HexExplorado(
      numero: 4,
      terreno: HexTerrain.forest,
      selvagem: true,
      teste: const Rolagem('Teste de Explorar', 6, 1),
      tipo: const Rolagem('Tabela 4.3', 6, 5),
      achado: rio,
    );
    final volta = HexExplorado.fromJson(hex.toJson());
    expect(volta.toJson(), hex.toJson());
    expect(volta.achado!.trechos, rio.trechos);
    expect(volta.achado!.curso, rio.curso);
  });

  test('Masmorra: salas e edições do Mestre voltam iguais', () {
    final d = DungeonGeneratorRefactored().generate(level: 3, theme: '');
    final volta = Dungeon.fromJson(d.toJson());
    expect(volta.toJson(), d.toJson());

    final sala = Room.fromJson({
      ...d.rooms.first.toJson(),
      'trap': 'Fosso',
      'specialTrap': '',
    });
    final edicoes = EdicoesMasmorra()
      ..gravarSala(
        sala,
        'Cripta',
        const [CampoEditavel('Armadilha', '')],
        const ['Porta secreta atrás do quadro'],
      );
    final copia = EdicoesMasmorra()..restaurar(edicoes.toJson());
    expect(copia.toJson(), edicoes.toJson());
    expect(copia.salasComPortaSecreta([sala]), [sala.index]);
    expect(copia.tipoSala(sala), 'Cripta');
  });
}
