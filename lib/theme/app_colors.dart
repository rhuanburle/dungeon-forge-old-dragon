import 'package:flutter/material.dart';

/// Paleta pergaminho: papel, tinta e um único vermelho de rubrica.
class AppColors {
  AppColors._();

  // Rubrica
  static const Color primary = Color(0xFF9E1F1A);
  static const Color primaryLight = Color(0xFFB8463D);
  static const Color primaryDark = Color(0xFF7A1712);

  // Papel
  static const Color background = Color(0xFFF4EDE0);
  static const Color surface = Color(0xFFFAF6EC);
  static const Color surfaceLight = Color(0xFFEAE0CC);
  static const Color surfaceDark = Color(0xFFE0D3BA);

  // Tinta
  static const Color textPrimary = Color(0xFF2B2420);
  static const Color textSecondary = Color(0xFF5C5047);
  // 4,8:1 ou mais sobre os fundos em uso (WCAG AA pede 4,5:1).
  static const Color textTertiary = Color(0xFF6B5E4F);

  // Filetes
  static const Color border = Color(0xFFCDBEA3);
  static const Color borderLight = Color(0xFFDDD0B8);
  static const Color borderAccent = primary;

  // Estados, em tons de terra
  static const Color success = Color(0xFF4E6B3A);
  static const Color warning = Color(0xFFA86B1F);
  static const Color error = primary;

  // Interação
  static const Color hover = Color(0xFFEFE6D4);
  static const Color selected = primary;
  static const Color active = primary;
}
