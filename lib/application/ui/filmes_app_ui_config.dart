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

  static ThemeData get theme => ThemeData(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          color: Colors.white,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
              color: Color(0xff222222),
              fontSize: 18,
              fontWeight: FontWeight.w500),
        ),
      );
}
