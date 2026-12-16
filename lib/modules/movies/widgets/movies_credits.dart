import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:flutter/material.dart';

/// Créditos exigidos pelos termos da API do TMDB. O aviso em inglês é o
/// texto oficial, e o logo não pode ser alterado.
class MoviesCredits extends StatelessWidget {
  const MoviesCredits({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text('Créditos', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Image.asset('assets/images/tmdb.png', semanticLabel: 'TMDB'),
          const SizedBox(height: 12),
          Text(
            'Dados e imagens dos filmes: TMDB. Onde assistir: JustWatch.\n'
            'This product uses the TMDB API but is not endorsed or '
            'certified by TMDB.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: context.ThemeGrey),
          ),
        ],
      ),
    );
  }
}
