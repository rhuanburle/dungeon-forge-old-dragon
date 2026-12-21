import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

/// Guarda no navegador a sessão em andamento de cada seção (Solo Dragon,
/// diário dos Ermos, masmorra com as edições do Mestre), para ela voltar
/// depois de recarregar a página ou de o celular descartar a aba.
///
/// Cada seção grava um JSON com a chave dela e a versão do formato dela:
/// mudar o formato de uma seção não descarta a sessão das outras. Sem
/// armazenamento (modo privado, testes), ler devolve nulo e gravar não faz
/// nada.
class SessaoService {
  SessaoService._();
  static final SessaoService instance = SessaoService._();

  static const _nomeCaixa = 'sessao';

  /// Versão do formato de uma seção que nunca mudou o dela.
  static const versaoInicial = 1;

  Box<String>? _caixa;

  Future<void> abrir() async {
    _caixa = await Hive.openBox<String>(_nomeCaixa);
  }

  /// Para testes: usa uma caixa já aberta, ou nenhuma.
  @visibleForTesting
  void usarCaixa(Box<String>? caixa) => _caixa = caixa;

  /// Onde fica a última sessão de [chave] na [versao] dela que não deu
  /// para abrir. Uma por versão: um build velho em cache que descarta a
  /// sessão nova não apaga, depois, a cópia da nova. Sem versão (texto que
  /// nem é JSON), fica em `chave.anterior`.
  static String chaveAnterior(String chave, [Object? versao]) =>
      versao is int ? '$chave.anterior.v$versao' : '$chave.anterior';

  /// A sessão guardada em [chave], ou nulo se não há uma que dê para ler
  /// na [versao] pedida. A que não dá para ler fica guardada em
  /// [chaveAnterior] antes de a seção gravar outra por cima.
  Map<String, dynamic>? ler(String chave, {int versao = versaoInicial}) {
    final bruto = _caixa?.get(chave);
    if (bruto == null) return null;
    try {
      final json = jsonDecode(bruto) as Map<String, dynamic>;
      if (json['v'] == versao) return json;
      debugPrint('Sessão $chave de outra versão: ${json['v']}');
    } catch (erro) {
      debugPrint('Sessão $chave ilegível: $erro');
    }
    guardarAnterior(chave);
    return null;
  }

  /// A seção leu a sessão mas não conseguiu montá-la: ela fica guardada em
  /// [chaveAnterior] em vez de sumir quando a seção gravar outra.
  void guardarAnterior(String chave) {
    final bruto = _caixa?.get(chave);
    if (bruto == null) return;
    Object? versao;
    try {
      versao = (jsonDecode(bruto) as Map)['v'];
    } catch (_) {
      versao = null;
    }
    _put(chaveAnterior(chave, versao), bruto);
  }

  /// Grava a sessão de [chave] na [versao] do formato dela. Falhar aqui
  /// não pode travar a mesa: o erro só vai para o console.
  void gravar(
    String chave,
    Map<String, dynamic> json, {
    int versao = versaoInicial,
  }) {
    if (_caixa == null) return;
    try {
      _put(chave, jsonEncode({...json, 'v': versao}));
    } catch (erro) {
      debugPrint('Sessão $chave: $erro');
    }
  }

  void _put(String chave, String valor) {
    try {
      _caixa
          ?.put(chave, valor)
          .catchError((Object erro) => debugPrint('Sessão $chave: $erro'));
    } catch (erro) {
      debugPrint('Sessão $chave: $erro');
    }
  }

  void apagar(String chave) => _caixa?.delete(chave);
}
