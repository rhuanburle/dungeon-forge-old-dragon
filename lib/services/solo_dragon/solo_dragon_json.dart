// JSON dos modelos do Solo Dragon, para guardar a aventura em andamento.

import 'solo_dragon_models.dart';
import 'solo_dragon_party.dart';

typedef Json = Map<String, dynamic>;

Json _mapa(Object? o) => Map<String, dynamic>.from(o as Map);

T? _ou<T>(Object? o, T Function(Json) ler) => o == null ? null : ler(_mapa(o));

T _enum<T extends Enum>(List<T> valores, Object? nome) =>
    valores.firstWhere((v) => v.name == nome);

T? _enumOu<T extends Enum>(List<T> valores, Object? nome) =>
    nome == null ? null : _enum(valores, nome);

Json rumorEntryParaJson(RumorEntry r) => {
  'a': r.createdBy,
  'b': r.purpose,
  'c': r.target,
  'ra': r.rollA,
  'rb': r.rollB,
  'rc': r.rollC,
};

RumorEntry rumorEntryDeJson(Json j) => RumorEntry(
  createdBy: j['a'] as String,
  purpose: j['b'] as String,
  target: j['c'] as String,
  rollA: j['ra'] as int?,
  rollB: j['rb'] as int?,
  rollC: j['rc'] as int?,
);

Json rumorCellParaJson(RumorCell c) => {'col': c.column.name, 'row': c.row};

RumorCell rumorCellDeJson(Json j) =>
    RumorCell(_enum(ColumnId.values, j['col']), j['row'] as int);

Json rumorBoardParaJson(RumorBoard q) => {
  'rumores': [for (final r in q.rumors) rumorEntryParaJson(r)],
  'fora': [
    for (final c in ColumnId.values)
      [for (var i = 0; i < 3; i++) q.isEliminated(c, i)],
  ],
};

RumorBoard rumorBoardDeJson(Json j) {
  final q = RumorBoard.fromRumors([
    for (final r in j['rumores'] as List) rumorEntryDeJson(_mapa(r)),
  ]);
  final fora = j['fora'] as List;
  final colunas = [q.eliminatedA, q.eliminatedB, q.eliminatedC];
  for (var c = 0; c < 3; c++) {
    final linha = fora[c] as List;
    for (var i = 0; i < 3; i++) {
      colunas[c][i] = linha[i] as bool;
    }
  }
  return q;
}

Json dungeonSetupParaJson(DungeonSetup m) => {
  'tipo': m.type,
  'entrada': m.entrance,
  'rolagem': m.typeRoll,
  'quadro': rumorBoardParaJson(m.rumorBoard),
  'dadoLinha': m.entranceEliminationRoll,
  'linha': m.entranceEliminatedRow,
};

DungeonSetup dungeonSetupDeJson(Json j) => DungeonSetup(
  type: j['tipo'] as String,
  entrance: j['entrada'] as String,
  typeRoll: j['rolagem'] as int,
  rumorBoard: rumorBoardDeJson(_mapa(j['quadro'])),
  entranceEliminationRoll: j['dadoLinha'] as int?,
  entranceEliminatedRow: j['linha'] as int?,
);

Json investigacaoParaJson(InvestigationResult r) => {
  'achou': r.found,
  'descricao': r.description,
  'teste': r.testRoll,
  'coluna': r.columnRoll,
  'linha': r.rowRoll,
  'alvo': r.target == null ? null : rumorCellParaJson(r.target!),
  'eliminado': r.eliminated == null ? null : rumorCellParaJson(r.eliminated!),
  'texto': r.eliminatedText,
};

InvestigationResult investigacaoDeJson(Json j) => InvestigationResult(
  found: j['achou'] as bool,
  description: j['descricao'] as String?,
  testRoll: j['teste'] as int?,
  columnRoll: j['coluna'] as int?,
  rowRoll: j['linha'] as int?,
  target: _ou(j['alvo'], rumorCellDeJson),
  eliminated: _ou(j['eliminado'], rumorCellDeJson),
  eliminatedText: j['texto'] as String?,
);

Json portaSecretaParaJson(SecretDoorSearchResult r) => {
  'dado': r.roll,
  'chance': r.chanceIn6,
  'achou': r.found,
};

SecretDoorSearchResult portaSecretaDeJson(Json j) => SecretDoorSearchResult(
  roll: j['dado'] as int,
  chanceIn6: j['chance'] as int,
  found: j['achou'] as bool,
);

Json tesouroParaJson(TreasureResult t) => {
  'rolagem': t.roll,
  'tipo': t.type,
  'checagens': [
    for (final c in t.checks)
      {
        'coluna': c.column,
        'chance': c.chanceIn6,
        'dado': c.roll,
        'ok': c.success,
        'recompensa': c.reward,
        'dados': c.quantityDice,
        'quantia': c.amount,
      },
  ],
};

TreasureResult tesouroDeJson(Json j) => TreasureResult(
  roll: j['rolagem'] as int,
  type: j['tipo'] as String,
  checks: [
    for (final o in j['checagens'] as List)
      if (_mapa(o) case final c)
        TreasureCheck(
          column: c['coluna'] as String,
          chanceIn6: c['chance'] as int,
          roll: c['dado'] as int,
          success: c['ok'] as bool,
          reward: c['recompensa'] as String,
          quantityDice: c['dados'] as String?,
          amount: c['quantia'] as int?,
        ),
  ],
);

Json soloRoomParaJson(SoloRoom s) => {
  'tipo': s.type,
  'portas': s.doors,
  'conteudo': s.content,
  'armadilha': s.trap,
  'encontro': s.encounter,
  'dadoConteudo': s.contentDice,
  'tesouro': s.treasure,
  'tesouroRolado': s.treasureResult == null
      ? null
      : tesouroParaJson(s.treasureResult!),
  'rTipo': s.roomTypeRoll,
  'rPortas': s.doorsRoll,
  'rConteudo': s.contentRoll,
  'rArmadilha': s.trapRoll,
  'rEncontro': s.encounterRoll,
  'rTesouro': s.treasureRoll,
  'corPortas': s.doorsColor.name,
  'corConteudo': s.contentColor?.name,
  'corArmadilha': s.trapColor?.name,
  'conteudoDasPortas': s.contentTriggeredFromDoors,
  'armadilhaDoConteudo': s.trapTriggeredFromContent,
  'encontroDaArmadilha': s.encounterTriggeredFromTrap,
  'tesouroDoConteudo': s.treasureTriggeredFromContent,
  'encontroNoTexto': s.encounterFromTrapText,
  'secretaPossivel': s.secretDoorPossible,
  'investigacao': s.investigation == null
      ? null
      : investigacaoParaJson(s.investigation!),
  'portaSecreta': s.secretDoorSearch == null
      ? null
      : portaSecretaParaJson(s.secretDoorSearch!),
};

SoloRoom soloRoomDeJson(Json j) => SoloRoom(
  type: j['tipo'] as String,
  doors: j['portas'] as String,
  content: j['conteudo'] as String,
  trap: j['armadilha'] as String,
  encounter: j['encontro'] as String,
  contentDice: j['dadoConteudo'] as String?,
  treasure: j['tesouro'] as String,
  treasureResult: _ou(j['tesouroRolado'], tesouroDeJson),
  roomTypeRoll: j['rTipo'] as int,
  doorsRoll: j['rPortas'] as int,
  contentRoll: j['rConteudo'] as int?,
  trapRoll: j['rArmadilha'] as int?,
  encounterRoll: j['rEncontro'] as int?,
  treasureRoll: j['rTesouro'] as int?,
  doorsColor: _enum(CellColor.values, j['corPortas']),
  contentColor: _enumOu(CellColor.values, j['corConteudo']),
  trapColor: _enumOu(CellColor.values, j['corArmadilha']),
  contentTriggeredFromDoors: j['conteudoDasPortas'] as bool,
  trapTriggeredFromContent: j['armadilhaDoConteudo'] as bool,
  encounterTriggeredFromTrap: j['encontroDaArmadilha'] as bool,
  treasureTriggeredFromContent: j['tesouroDoConteudo'] as bool,
  encounterFromTrapText: j['encontroNoTexto'] as bool,
  secretDoorPossible: j['secretaPossivel'] as bool,
  investigation: _ou(j['investigacao'], investigacaoDeJson),
  secretDoorSearch: _ou(j['portaSecreta'], portaSecretaDeJson),
);

Json camaraFinalParaJson(FinalChamberResult r) => {
  'a': r.aRoll,
  'textoA': r.aText,
  'tabela': r.subTable,
  'sub': r.subRoll,
  'textoSub': r.subText,
};

FinalChamberResult camaraFinalDeJson(Json j) => FinalChamberResult(
  aRoll: j['a'] as int,
  aText: j['textoA'] as String,
  subTable: j['tabela'] as String,
  subRoll: j['sub'] as int,
  subText: j['textoSub'] as String,
);

Json ajudanteParaJson(SoloHelper h) => {
  'nome': h.name,
  'pv': h.hp,
  'postura': h.stance.name,
};

SoloHelper ajudanteDeJson(Json j) => SoloHelper(
  name: j['nome'] as String,
  hp: j['pv'] as int,
  stance: _enum(HelperStance.values, j['postura']),
);

SoloPartyComposition composicaoDeJson(Object? nome) =>
    _enum(SoloPartyComposition.values, nome);
