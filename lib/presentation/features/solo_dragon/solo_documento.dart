import '../../../models/documento.dart';
import '../../../services/solo_dragon/solo_dragon_service.dart';
import 'solo_sessao.dart';

/// Aventura de Solo Dragon em forma de documento, para salvar e exportar.
Documento sessaoParaDocumento(SessaoSolo s) {
  final m = s.masmorra;
  final q = s.quadro;
  return Documento(
    titulo: 'Solo Dragon: ${m.entrance}',
    subtitulo:
        'Masmorra ${m.type.toLowerCase()}, ${s.comodos.length} '
        '${s.comodos.length == 1 ? 'cômodo explorado' : 'cômodos explorados'}',
    blocos: [
      Bloco(
        'A masmorra',
        campos: campos({
          'Tipo': '${m.type}, 2d6: ${m.typeRoll}',
          'Entrada': m.entrance,
          'Rumor eliminado na entrada': m.entranceEliminatedRow == null
              ? null
              : 'Linha ${m.entranceEliminatedRow! + 1}, 1d6: '
                    '${m.entranceEliminationRoll}',
        }),
      ),
      Bloco(
        'Quadro de rumores',
        campos: [
          for (int i = 0; i < 3; i++)
            Campo(
              'Linha ${i + 1}',
              [
                for (final c in ColumnId.values) q.rumors[i].textFor(c),
              ].join(' / '),
            ),
          Campo(
            'Descartados',
            [
              for (final cela in RumorBoard.migrationOrder)
                if (q.isEliminated(cela.column, cela.row)) cela.label,
            ].join(', '),
          ),
        ],
        paragrafos: [
          if (q.isFinalMysteryRevealed)
            'Mistério desvendado: a masmorra foi criada por ${q.remainingA} '
                'para ${q.remainingB?.toLowerCase()} ${q.remainingC}',
        ],
      ),
      if (s.camaraFinal != null)
        Bloco('A Câmara Final', paragrafos: [textoCamaraFinal(s.camaraFinal!)]),
      for (int i = 0; i < s.comodos.length; i++)
        comodoParaBloco(i, s.comodos[i]),
      if (s.ajudantes.isNotEmpty)
        Bloco(
          'Ajudantes',
          campos: [
            for (final h in s.ajudantes)
              Campo(h.name, '${nomePostura(h.stance)}, ${h.hp} PV'),
            if (s.danoNoAventureiro > 0)
              Campo('Dano no aventureiro', '${s.danoNoAventureiro}'),
          ],
        ),
      if (s.diario.isNotEmpty)
        Bloco(
          'Diário',
          paragrafos: [
            for (final e in s.diario.reversed) '${e.titulo}. ${e.texto}',
          ],
        ),
    ],
  );
}

Bloco comodoParaBloco(int i, SoloRoom r) {
  final t = r.treasureResult;
  return Bloco(
    'Sala ${i + 1}: ${r.type}',
    campos: campos({
      'Tipo': '2d6: ${r.roomTypeRoll}',
      'Portas': '${r.doors}, d6+d6: ${r.doorsRoll}',
      'Conteúdo': r.contentRoll == null
          ? null
          : '${r.content}, d6+d6: ${r.contentRoll}',
      'Tesouro': t == null ? null : '${t.type}, 2d6: ${t.roll}. ${t.summary}',
      'Armadilha': r.trapRoll == null
          ? null
          : '${r.trap}, d6+d6: ${r.trapRoll}',
      'Encontro': r.encounterRoll == null
          ? null
          : '${r.encounter}, d6+d6: ${r.encounterRoll}',
      'Porta secreta': !r.secretDoorPossible
          ? null
          : r.secretDoorSearch == null
          ? 'Pode haver, ainda não procurada'
          : textoPortaSecreta(r.secretDoorSearch!),
      'Investigação': r.investigation == null
          ? null
          : textoInvestigacao(r.investigation!),
    }),
  );
}
