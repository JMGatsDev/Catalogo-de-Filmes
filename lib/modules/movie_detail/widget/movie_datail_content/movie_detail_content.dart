import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/application/ui/widgets/tmdb_image.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_controller.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_datail_content/movie_cast.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_datail_content/movie_detail_content_watch.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MovieDetailContent extends GetView<MovieDetailController> {
  const MovieDetailContent({super.key, required this.movieDetailModel});
  final MovieDetailModel movieDetailModel;

  @override
  Widget build(BuildContext context) {
    final movie = movieDetailModel;
    final trailerUrl = movie.trailerUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (trailerUrl != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Ver trailer'),
              onPressed: () => controller.openTrailer(trailerUrl),
            ),
          ),
        if (movie.overview.isNotEmpty)
          MovieDetailSection(
            title: 'Sinopse',
            child: Text(movie.overview,
                style: const TextStyle(fontSize: 15, height: 1.45)),
          ),
        MovieDetailSection(
          title: 'Onde assistir',
          child: MovieDetailContentWatch(movieDetailModel: movie),
        ),
        if (movie.cast.isNotEmpty)
          MovieDetailSection(
            title: 'Elenco',
            fullWidth: true,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: movie.cast
                    .take(20)
                    .map((c) => MovieCast(castModel: c))
                    .toList(),
              ),
            ),
          ),
        if (movie.urlImages.isNotEmpty)
          MovieDetailSection(
            title: 'Pôsteres',
            fullWidth: true,
            child: SizedBox(
              height: 180,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: movie.urlImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                      width: 120, child: TmdbImage(movie.urlImages[index])),
                ),
              ),
            ),
          ),
        if (movie.productionCompanies.isNotEmpty)
          MovieDetailSection(
            title: 'Produção',
            child: Text(movie.productionCompanies.join(', '),
                style: TextStyle(color: context.ThemeGrey)),
          ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class MovieDetailSection extends StatelessWidget {
  const MovieDetailSection(
      {super.key,
      required this.title,
      required this.child,
      this.fullWidth = false});
  final String title;
  final Widget child;

  /// Listas horizontais vão até a borda da tela.
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          fullWidth
              ? child
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: child),
        ],
      ),
    );
  }
}
