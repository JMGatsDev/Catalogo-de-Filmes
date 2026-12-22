import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/application/ui/widgets/tmdb_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Três colunas no celular e mais em telas largas.
const movieGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 140,
  childAspectRatio: 0.54,
  crossAxisSpacing: 12,
  mainAxisSpacing: 16,
);

/// Ocupa o espaço que receber: o pôster cresce e o texto fica embaixo.
class MovieCard extends StatelessWidget {
  const MovieCard(
      {super.key, required this.movie, required this.favoriteCallBack});
  final MovieModel movie;
  final VoidCallback favoriteCallBack;

  @override
  Widget build(BuildContext context) {
    final year = DateTime.tryParse(movie.releaseDate)?.year;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Get.toNamed('/movie/detail', arguments: movie),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TmdbImage(
                      'https://image.tmdb.org/t/p/w342${movie.posterPath}'),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: movie.favorite
                          ? 'Remover dos favoritos'
                          : 'Adicionar aos favoritos',
                      onPressed: favoriteCallBack,
                      icon: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.black54,
                        child: Icon(
                          movie.favorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 17,
                          color:
                              movie.favorite ? context.ThemeRed : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (movie.stars > 0)
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          child: MovieStars(movie.stars),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            movie.title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          Text(
            year == null ? '' : '$year',
            style: TextStyle(fontSize: 12, color: context.ThemeGrey),
          ),
        ],
      ),
    );
  }
}

/// Nota de 0 a 10.
class MovieStars extends StatelessWidget {
  const MovieStars(this.stars, {super.key, this.size = 12});
  final double stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded,
            size: size + 3, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 2),
        Text(
          stars.toStringAsFixed(1).replaceAll('.', ','),
          style: TextStyle(
              fontSize: size, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }
}
