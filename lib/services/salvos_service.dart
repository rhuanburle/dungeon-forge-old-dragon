import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../app/secoes.dart';
import '../models/documento.dart';

class ItemSalvo {
  final String id;
  final Secao secao;
  final String titulo;
  final DateTime criadoEm;
  final Documento documento;

  const ItemSalvo({
    required this.id,
    required this.secao,
    required this.titulo,
    required this.criadoEm,
    required this.documento,
  });

  /// Versão do formato gravado em `v`. Registros sem `v` são da versão 1.
  static const versaoFormato = 1;

  /// O nome novo vale também para o documento, que é o que se exporta.
  ItemSalvo renomeado(String novo) => ItemSalvo(
    id: id,
    secao: secao,
    titulo: novo,
    criadoEm: criadoEm,
    documento: _comTitulo(documento, novo),
  );

  static Documento _comTitulo(Documento d, String titulo) => d.titulo == titulo
      ? d
      : Documento(
          titulo: titulo,
          subtitulo: d.subtitulo,
          blocos: d.blocos,
          mapa: d.mapa,
        );

  ItemSalvo comDocumento(Documento novo) => ItemSalvo(
    id: id,
    secao: secao,
    titulo: titulo,
    criadoEm: criadoEm,
    documento: novo,
  );

  Map<String, dynamic> toJson() => {
    'v': versaoFormato,
    'id': id,
    'secao': secao.name,
    'titulo': titulo,
    'criadoEm': criadoEm.toIso8601String(),
    'documento': documento.toJson(),
  };

  /// Lê o formato da versão 1. Itens renomeados antes de o nome ir para o
  /// documento ganham aqui o título certo.
  factory ItemSalvo.fromJson(Map<String, dynamic> json) {
    final titulo = json['titulo'] as String;
    return ItemSalvo(
      id: json['id'] as String,
      secao: Secao.values.firstWhere(
        (s) => s.name == json['secao'],
        orElse: () => Secao.masmorras,
      ),
      titulo: titulo,
      criadoEm: DateTime.parse(json['criadoEm'] as String),
      documento: _comTitulo(
        Documento.fromJson(Map<String, dynamic>.from(json['documento'] as Map)),
        titulo,
      ),
    );
  }
}

/// Guarda os resultados no navegador (Hive sobre IndexedDB).
class SalvosService {
  SalvosService._();
  static final SalvosService instance = SalvosService._();

  static const _nomeCaixa = 'salvos';
  Box<String>? _caixa;

  /// Muda sempre que a lista muda.
  final ValueNotifier<int> versao = ValueNotifier(0);

  Future<void> abrir() async {
    _caixa = await Hive.openBox<String>(_nomeCaixa);
  }

  /// Falso quando o navegador não deixou abrir o armazenamento (modo
  /// privado, cota cheia): o app segue, só não guarda nada.
  bool get disponivel => _caixa != null;

  /// Para testes: usa uma caixa já aberta.
  @visibleForTesting
  void usarCaixa(Box<String> caixa) => _caixa = caixa;

  Box<String> get _box {
    final c = _caixa;
    if (c == null) throw StateError('SalvosService não foi aberto');
    return c;
  }

  List<ItemSalvo> todos() {
    if (!disponivel) return const [];
    final itens = <ItemSalvo>[];
    for (final bruto in _box.values) {
      try {
        itens.add(
          ItemSalvo.fromJson(jsonDecode(bruto) as Map<String, dynamic>),
        );
      } catch (_) {
        // Registro corrompido: ignora em vez de quebrar a lista.
      }
    }
    itens.sort((a, b) => b.criadoEm.compareTo(a.criadoEm));
    return itens;
  }

  Future<ItemSalvo> salvar(Secao secao, Documento documento) async {
    final agora = DateTime.now();
    final item = ItemSalvo(
      id: agora.microsecondsSinceEpoch.toString(),
      secao: secao,
      titulo: documento.titulo,
      criadoEm: agora,
      documento: documento,
    );
    await _gravar(item);
    return item;
  }

  Future<void> renomear(ItemSalvo item, String titulo) =>
      _gravar(item.renomeado(titulo));

  Future<void> atualizar(ItemSalvo item, Documento documento) =>
      _gravar(item.comDocumento(documento));

  Future<void> apagar(ItemSalvo item) async {
    await _box.delete(item.id);
    versao.value++;
  }

  Future<void> _gravar(ItemSalvo item) async {
    await _box.put(item.id, jsonEncode(item.toJson()));
    versao.value++;
  }
}
