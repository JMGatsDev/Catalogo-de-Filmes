import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:flutter/material.dart';

class MovieDetailContentWatch extends StatelessWidget {
  const MovieDetailContentWatch({super.key, required this.movieDetailModel});
  final MovieDetailModel movieDetailModel;

  @override
  Widget build(BuildContext context) {
    final providers = movieDetailModel.watchProviders;
    if (providers.isEmpty) {
      return Text('Não disponível em streaming no Brasil',
          style: TextStyle(color: context.ThemeGrey));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: providers
              .map((p) => Chip(
                    avatar: ClipOval(
                      child: Image.network(
                        p.logo,
                        errorBuilder: (_, __, ___) => const Icon(Icons.tv),
                      ),
                    ),
                    label: Text(p.name),
                  ))
              .toList(),
        ),
        const SizedBox(height: 4),
        Text(
          'Fonte: JustWatch',
          style: TextStyle(fontSize: 11, color: context.ThemeGrey),
        ),
      ],
    );
  }
}
