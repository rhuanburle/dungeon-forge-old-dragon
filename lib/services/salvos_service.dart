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

  /// Cópia de um item importado cujo id já tinha outro conteúdo aqui.
  ItemSalvo copiaDoArquivo(String novoId) {
    final nome = '$titulo (do arquivo)';
    return ItemSalvo(
      id: novoId,
      secao: secao,
      titulo: nome,
      criadoEm: criadoEm,
      documento: _comTitulo(documento, nome),
    );
  }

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

/// O que aconteceu com cada item de um arquivo importado.
class ResultadoImportacao {
  /// Novos aqui.
  final int importados;

  /// Mesmo id de um item daqui com outro conteúdo: entraram como cópia.
  final int copias;

  /// Já estavam aqui iguais.
  final int iguais;
  final int ilegiveis;

  const ResultadoImportacao({
    required this.importados,
    required this.copias,
    required this.iguais,
    required this.ilegiveis,
  });

  /// "2 itens entraram nos Salvos; 1 já estava igual."
  String get resumo {
    final novos = importados + copias;
    final partes = [
      novos == 1
          ? '1 item entrou nos Salvos'
          : '$novos itens entraram nos Salvos',
      if (copias == 1)
        '1 já existia diferente e entrou como cópia "(do arquivo)"'
      else if (copias > 1)
        '$copias já existiam diferentes e entraram como cópia "(do arquivo)"',
      if (iguais == 1)
        '1 já estava igual'
      else if (iguais > 1)
        '$iguais já estavam iguais',
      if (ilegiveis > 0) '$ilegiveis não deu para ler',
    ];
    return '${partes.join('; ')}.';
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
  void usarCaixa(Box<String>? caixa) => _caixa = caixa;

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

  /// Todos os salvos num JSON só, para levar a outro navegador ou guardar
  /// uma cópia.
  String exportarTudo() => const JsonEncoder.withIndent('  ').convert({
    'formato': formatoArquivo,
    'v': ItemSalvo.versaoFormato,
    'salvos': [for (final i in todos()) i.toJson()],
  });

  static const formatoArquivo = 'dungeon-forge-salvos';

  /// Lê um arquivo de [exportarTudo] e grava os itens. Nada guardado aqui
  /// é sobrescrito: um item igual ao que já existe é pulado, e um com o
  /// mesmo id e conteúdo diferente (editado depois de baixar o arquivo)
  /// entra como cópia "(do arquivo)". Lança [FormatException] se o arquivo
  /// não é deste app.
  Future<ResultadoImportacao> importar(String texto) async {
    final Object? json;
    try {
      json = jsonDecode(texto);
    } on FormatException {
      throw const FormatException('O arquivo não é um JSON.');
    }
    if (json is! Map || json['formato'] != formatoArquivo) {
      throw const FormatException('O arquivo não veio do Dungeon Forge.');
    }
    final versaoArquivo = json['v'];
    if (versaoArquivo is! int || versaoArquivo > ItemSalvo.versaoFormato) {
      throw const FormatException(
        'O arquivo é de uma versão mais nova do app.',
      );
    }
    var importados = 0;
    var copias = 0;
    var iguais = 0;
    var ilegiveis = 0;
    final lista = json['salvos'];
    for (final bruto in lista is List ? lista : const []) {
      final ItemSalvo item;
      try {
        item = ItemSalvo.fromJson(Map<String, dynamic>.from(bruto as Map));
      } catch (_) {
        ilegiveis++;
        continue;
      }
      final texto = jsonEncode(item.toJson());
      final guardado = _box.get(item.id);
      if (guardado == null) {
        await _box.put(item.id, texto);
        importados++;
      } else if (guardado == texto) {
        iguais++;
      } else if (_copiaGuardada(item)) {
        iguais++;
      } else {
        final copia = item.copiaDoArquivo(_idLivre(item.id));
        await _box.put(copia.id, jsonEncode(copia.toJson()));
        copias++;
      }
    }
    versao.value++;
    return ResultadoImportacao(
      importados: importados,
      copias: copias,
      iguais: iguais,
      ilegiveis: ilegiveis,
    );
  }

  /// Ids das cópias de [base]: "id-arquivo", "id-arquivo2", ...
  static String _idDaCopia(String base, int n) =>
      n == 1 ? '$base-arquivo' : '$base-arquivo$n';

  String _idLivre(String base) {
    var n = 1;
    while (_box.containsKey(_idDaCopia(base, n))) {
      n++;
    }
    return _idDaCopia(base, n);
  }

  /// Esta versão de [item] já entrou como cópia numa importação anterior.
  bool _copiaGuardada(ItemSalvo item) {
    for (var n = 1; _box.containsKey(_idDaCopia(item.id, n)); n++) {
      final id = _idDaCopia(item.id, n);
      if (_box.get(id) == jsonEncode(item.copiaDoArquivo(id).toJson())) {
        return true;
      }
    }
    return false;
  }

  Future<void> _gravar(ItemSalvo item) async {
    await _box.put(item.id, jsonEncode(item.toJson()));
    versao.value++;
  }
}
