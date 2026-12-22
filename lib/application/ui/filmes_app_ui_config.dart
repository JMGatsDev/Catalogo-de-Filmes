import 'package:flutter/material.dart';
// thema do aplicativo
class FilmesAllUiConfig {
//Não Permite que a class seja instaciada
  FilmesAllUiConfig._();

  static String get title => 'Catálogo de Filmes';

  /// Fundo da abertura e do login: preto com um brilho laranja do logo.
  static const background = BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(0, -0.6),
      radius: 1.2,
      colors: [Color(0xff4a2a00), Colors.black],
    ),
  );

  static const _orange = Color(0xffffa400);
  static const _background = Color(0xff0f0f12);

  static ThemeData get theme {
    final colors = ColorScheme.fromSeed(
      seedColor: _orange,
      brightness: Brightness.dark,
    ).copyWith(
      primary: _orange,
      onPrimary: Colors.black,
      surface: _background,
      surfaceContainer: const Color(0xff17171b),
      surfaceContainerHigh: const Color(0xff212126),
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: _background,
      appBarTheme: const AppBarTheme(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
            color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        contentPadding: EdgeInsets.zero,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
