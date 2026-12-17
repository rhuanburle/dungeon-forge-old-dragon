import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tipografia e tema do Dungeon Forge.
///
/// Alegreya SC nos títulos, Alegreya no texto corrido. Cantos vivos,
/// filetes finos e nada de sombra pesada.
class AppFonts {
  AppFonts._();
  static const String body = 'Alegreya';
  static const String display = 'AlegreyaSC';
}

class AppTheme {
  AppTheme._();

  static const BorderRadius radius = BorderRadius.all(Radius.circular(2));

  static TextStyle display(double size, {Color? color, FontWeight? weight}) =>
      TextStyle(
        fontFamily: AppFonts.display,
        fontSize: size,
        fontWeight: weight ?? FontWeight.w500,
        color: color ?? AppColors.textPrimary,
        letterSpacing: 0.4,
        height: 1.15,
      );

  static ThemeData get light {
    const ink = AppColors.textPrimary;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppFonts.body,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Color(0xFFFBF6EC),
        secondary: AppColors.textSecondary,
        onSecondary: Color(0xFFFBF6EC),
        surface: AppColors.surface,
        onSurface: ink,
        surfaceContainerHighest: AppColors.surfaceLight,
        outline: AppColors.border,
        outlineVariant: AppColors.borderLight,
        error: AppColors.primary,
      ),
    );

    final text = base.textTheme.apply(bodyColor: ink, displayColor: ink);

    return base.copyWith(
      textTheme: text.copyWith(
        displaySmall: display(34),
        headlineMedium: display(28),
        headlineSmall: display(24),
        titleLarge: display(21),
        titleMedium: text.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 17, height: 1.45),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 15.5, height: 1.45),
        bodySmall: text.bodySmall?.copyWith(
          fontSize: 13.5,
          color: AppColors.textSecondary,
        ),
        labelLarge: text.labelLarge?.copyWith(
          fontFamily: AppFonts.display,
          fontSize: 15.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 24,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.border),
        ),
        titleTextStyle: display(22),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        labelStyle: TextStyle(color: AppColors.textSecondary),
        hintStyle: TextStyle(color: AppColors.textTertiary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: const Color(0xFFFBF6EC),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: display(16),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: const Color(0xFFFBF6EC),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: display(16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: AppColors.textSecondary),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: display(15.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: display(15.5),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        selectedShadowColor: Colors.transparent,
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.surfaceLight,
        // Sem marca de seleção, o chip escolhido se distingue pela borda
        // vermelha e pelo rótulo em negrito, não só pelo fundo.
        side: WidgetStateBorderSide.resolveWith(
          (estados) => estados.contains(WidgetState.selected)
              ? const BorderSide(color: AppColors.primary, width: 1.5)
              : const BorderSide(color: AppColors.border),
        ),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        labelStyle: WidgetStateTextStyle.resolveWith(
          (estados) => TextStyle(
            fontFamily: AppFonts.body,
            color: estados.contains(WidgetState.selected)
                ? AppColors.primary
                : ink,
            fontWeight: estados.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            fontSize: 14.5,
          ),
        ),
      ),
      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.surface),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(
          fontFamily: AppFonts.body,
          color: Color(0xFFF4EDE0),
          fontSize: 15,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: radius),
      ),
      tooltipTheme: const TooltipThemeData(
        decoration: BoxDecoration(color: ink, borderRadius: radius),
        textStyle: TextStyle(color: Color(0xFFF4EDE0), fontSize: 13),
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(AppColors.border),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? const Color(0xFFFBF6EC)
              : AppColors.textTertiary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.surfaceLight,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.border,
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        shape: Border(),
        collapsedShape: Border(),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textSecondary,
      ),
    );
  }
}
