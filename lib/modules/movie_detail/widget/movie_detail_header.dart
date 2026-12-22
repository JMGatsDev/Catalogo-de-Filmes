import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/application/ui/widgets/tmdb_image.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Imagem larga do filme, que se mistura ao fundo da tela.
class MovieDetailBackdrop extends GetView<MovieDetailController> {
  const MovieDetailBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    return Stack(
      fit: StackFit.expand,
      children: [
        Obx(() {
          // Favoritos antigos foram salvos sem esta imagem.
          final saved = controller.selectedMovie.value.backdropPath;
          final path = saved.isNotEmpty
              ? saved
              : controller.movie.value?.backdropPath ?? '';
          return path.isEmpty
              ? ColoredBox(color: background)
              : TmdbImage('https://image.tmdb.org/t/p/w780$path');
        }),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.center,
              end: Alignment.bottomCenter,
              colors: [background.withAlpha(0), background],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pôster, título, ano, duração, nota e gêneros. O que já veio do cartão
/// aparece antes de o detalhe carregar.
class MovieDetailHeader extends StatelessWidget {
  const MovieDetailHeader(
      {super.key, required this.selectedMovie, required this.movieDetailModel});
  final MovieModel selectedMovie;
  final MovieDetailModel? movieDetailModel;

  static String _duration(int minutes) =>
      minutes < 60 ? '${minutes}min' : '${minutes ~/ 60}h ${minutes % 60}min';

  @override
  Widget build(BuildContext context) {
    final detail = movieDetailModel;
    final year = DateTime.tryParse(selectedMovie.releaseDate)?.year;
    final runtime = detail?.runtime ?? 0;
    final stars = detail?.stars ?? selectedMovie.stars;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 110,
              height: 165,
              child: TmdbImage(
                  'https://image.tmdb.org/t/p/w342${selectedMovie.posterPath}'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedMovie.title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    if (year != null) '$year',
                    if (runtime > 0) _duration(runtime),
                  ].join(' • '),
                  style: TextStyle(color: context.ThemeGrey),
                ),
                if (stars > 0) ...[
                  const SizedBox(height: 6),
                  MovieStars(stars, size: 16),
                ],
                if (detail != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    detail.genres.map((g) => g.name).join(', '),
                    style: TextStyle(fontSize: 13, color: context.ThemeGrey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
