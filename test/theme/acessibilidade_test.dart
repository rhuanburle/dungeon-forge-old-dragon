import 'dart:math';

import 'package:dungeon_forge/main.dart';
import 'package:dungeon_forge/theme/app_colors.dart';
import 'package:dungeon_forge/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Razão de contraste da WCAG 2.
double _contraste(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  test('texto terciário passa de 4,5:1 nos fundos do app (WCAG AA)', () {
    for (final fundo in [
      AppColors.background,
      AppColors.surface,
      AppColors.surfaceLight,
      AppColors.hover,
    ]) {
      expect(
        _contraste(AppColors.textTertiary, fundo),
        greaterThanOrEqualTo(4.5),
        reason: '$fundo',
      );
    }
    // Continua mais claro que o secundário, para a hierarquia.
    expect(
      AppColors.textTertiary.computeLuminance(),
      greaterThan(AppColors.textSecondary.computeLuminance()),
    );
  });

  test('chip escolhido muda a borda e o rótulo, não só o fundo', () {
    final chip = AppTheme.light.chipTheme;
    const escolhido = {WidgetState.selected};
    final borda = WidgetStateProperty.resolveAs<BorderSide?>(
      chip.side,
      escolhido,
    );
    final rotulo = WidgetStateProperty.resolveAs<TextStyle?>(
      chip.labelStyle,
      escolhido,
    );
    expect(borda!.color, AppColors.primary);
    expect(rotulo!.fontWeight, FontWeight.w700);
    final normal = WidgetStateProperty.resolveAs<TextStyle?>(
      chip.labelStyle,
      const <WidgetState>{},
    );
    expect(normal!.fontWeight, FontWeight.w400);
  });

  testWidgets('os textos do Material saem em português', (tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      MaterialApp(
        locale: idiomaDoApp,
        supportedLocales: const [idiomaDoApp],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (c) {
            contexto = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final textos = MaterialLocalizations.of(contexto);
    expect(textos.cancelButtonLabel, 'Cancelar');
    expect(textos.closeButtonTooltip, 'Fechar');
    expect(Localizations.localeOf(contexto), idiomaDoApp);
  });
}
