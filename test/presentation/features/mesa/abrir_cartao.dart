import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Abre um cartão sozinho numa tela de [tamanho], rolável.
Future<void> abrirCartao(
  WidgetTester tester,
  Size tamanho,
  Widget cartao,
) async {
  tester.view.physicalSize = tamanho;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: SingleChildScrollView(child: cartao)),
    ),
  );
  await tester.pump();
}

/// Toca no primeiro texto igual a [texto], rolando até ele.
Future<void> tocar(WidgetTester tester, String texto) async {
  final f = find.text(texto).first;
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// As duas larguras que todo cartão tem de aguentar.
const tamanhosDeTela = [Size(1400, 1000), Size(420, 900)];

/// Escolhe [opcao] no primeiro seletor de tipo [T].
Future<void> escolher<T>(WidgetTester tester, String opcao) async {
  final campo = find.byType(DropdownButtonFormField<T>).first;
  await tester.ensureVisible(campo);
  await tester.tap(campo);
  await tester.pumpAndSettle();
  await tester.tap(find.text(opcao).last);
  await tester.pumpAndSettle();
}
