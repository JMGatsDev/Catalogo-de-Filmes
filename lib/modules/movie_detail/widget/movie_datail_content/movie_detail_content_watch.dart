import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Trailer e onde assistir.
class MovieDetailContentWatch extends GetView<MovieDetailController> {
  const MovieDetailContentWatch({super.key, required this.movieDetailModel});
  final MovieDetailModel? movieDetailModel;

  @override
  Widget build(BuildContext context) {
    final movie = movieDetailModel;
    if (movie == null) return const SizedBox.shrink();
    final trailerUrl = movie.trailerUrl;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trailerUrl != null)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: context.ThemeRed,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Ver trailer'),
              onPressed: () => controller.openTrailer(trailerUrl),
            ),
          const SizedBox(height: 12),
          const Text('Onde assistir', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 8),
          if (movie.watchProviders.isEmpty)
            const Text('Não disponível em streaming no Brasil')
          else ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: movie.watchProviders
                  .map((p) => Chip(
                        avatar: Image.network(
                          p.logo,
                          errorBuilder: (_, __, ___) => const Icon(Icons.tv),
                        ),
                        label: Text(p.name),
                      ))
                  .toList(),
            ),
            Text(
              'Fonte: JustWatch',
              style: TextStyle(fontSize: 11, color: context.ThemeGrey),
            ),
          ],
        ],
      ),
    );
  }
}
