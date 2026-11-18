import 'package:flutter/material.dart';

/// Cores do app. Para mudar a cara do app, comece por aqui.
class AppColors {
  static const ink = Color(0xFF1B1A2E); // texto principal
  static const muted = Color(0xFF5B5A6E); // texto secundário
  static const indigo = Color(0xFF4338CA); // cor principal
  static const indigoDark = Color(0xFF1E1B4B);
  static const violet = Color(0xFF7C3AED);
  static const amber = Color(0xFFFFC83D); // destaque
  static const background = Color(0xFFF6F5F1); // fundo das telas
  static const outline = Color(0xFFE4E2DA); // bordas
  static const danger = Color(0xFFC92A2A); // erros e exclusão

  /// Degradê dos cabeçalhos.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF312E81), indigo, violet],
  );
}

/// Tema geral: fonte, cores, campos de texto, botões e cards.
ThemeData buildTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: AppColors.outline, width: 1.5),
  );

  return ThemeData(
    useMaterial3: true,
    // Atkinson Hyperlegible: fonte feita para leitura fácil (assets/fonts).
    fontFamily: 'Atkinson',
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.indigo,
      primary: AppColors.indigo,
      error: AppColors.danger,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.indigo, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(
          fontFamily: 'Atkinson',
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.outline),
      ),
    ),
    chipTheme: const ChipThemeData(
      labelStyle: TextStyle(
        fontFamily: 'Atkinson',
        color: AppColors.ink,
        fontWeight: FontWeight.bold,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// `context.isWide` é true em telas largas (notebook). As telas usam isso
/// para escolher entre o layout de celular e o de notebook.
extension TamanhoDaTela on BuildContext {
  bool get isWide => MediaQuery.sizeOf(this).width >= 900;
}
