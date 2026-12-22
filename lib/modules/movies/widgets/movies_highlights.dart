import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/application/ui/widgets/tmdb_image.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Os cinco primeiros populares, em imagem grande.
class MoviesHighlights extends StatefulWidget {
  const MoviesHighlights({super.key, required this.movies});
  final PagedMovies movies;

  @override
  State<MoviesHighlights> createState() => _MoviesHighlightsState();
}

class _MoviesHighlightsState extends State<MoviesHighlights> {
  // A ponta do próximo destaque aparece e mostra que dá para deslizar.
  final _pages = PageController(viewportFraction: 0.9);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.75,
      child: Obx(() {
        final movies = widget.movies.visible.take(5).toList();
        return PageView.builder(
          controller: _pages,
          padEnds: false,
          itemCount: movies.isEmpty ? 1 : movies.length,
          itemBuilder: (context, index) {
            final movie = movies.isEmpty ? null : movies[index];
            return Padding(
              padding: const EdgeInsets.only(left: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: movie == null
                    ? ColoredBox(
                        color:
                            Theme.of(context).colorScheme.surfaceContainerHigh)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          TmdbImage(
                              'https://image.tmdb.org/t/p/w780${movie.backdropPath}'),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.center,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                if (movie.stars > 0)
                                  MovieStars(movie.stars, size: 14),
                              ],
                            ),
                          ),
                          Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: () => Get.toNamed('/movie/detail',
                                  arguments: movie),
                            ),
                          ),
                        ],
                      ),
              ),
            );
          },
        );
      }),
    );
  }
}
