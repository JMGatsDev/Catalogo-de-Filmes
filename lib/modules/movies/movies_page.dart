import 'package:app_filmes/application/ui/widgets/empty_message.dart';
import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:app_filmes/modules/movies/widgets/movies_credits.dart';
import 'package:app_filmes/modules/movies/widgets/movies_filters.dart';
import 'package:app_filmes/modules/movies/widgets/movies_grup.dart';
import 'package:app_filmes/modules/movies/widgets/movies_header.dart';
import 'package:app_filmes/modules/movies/widgets/movies_highlights.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoviesPage extends GetView<MoviesController> {
  const MoviesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          const SliverToBoxAdapter(child: MoviesHeader()),
          const SliverToBoxAdapter(child: MoviesFilters()),
          Obx(() {
            final results = controller.searchResults.value;
            if (results != null) return _searchResults(results);
            return SliverToBoxAdapter(
              child: controller.loadFailed.value
                  ? EmptyMessage(
                      icon: Icons.cloud_off,
                      title: 'Não foi possível carregar os filmes',
                      text: 'Verifique sua conexão.',
                      onRetry: controller.loadMovies,
                    )
                  : _lists(),
            );
          }),
          const SliverToBoxAdapter(child: MoviesCredits()),
        ],
      ),
    );
  }

  Widget _lists() {
    final popular = controller.popularMovies.value;
    final topRated = controller.topRatedMovies.value;
    return Column(
      children: [
        const SizedBox(height: 16),
        MoviesHighlights(key: ValueKey(popular), movies: popular),
        MoviesGrup(
            key: ObjectKey(popular), title: 'Mais Populares', movies: popular),
        MoviesGrup(
            key: ObjectKey(topRated), title: 'Top Filmes', movies: topRated),
      ],
    );
  }

  Widget _searchResults(PagedMovies results) {
    final movies = results.visible;
    if (movies.isEmpty) {
      return const SliverToBoxAdapter(
        child: EmptyMessage(
          icon: Icons.search_off,
          title: 'Nenhum filme encontrado',
          text: 'Confira o nome ou tente outro gênero.',
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverGrid.builder(
        key: ObjectKey(results),
        gridDelegate: movieGridDelegate,
        itemCount: movies.length,
        itemBuilder: (_, index) {
          if (index == movies.length - 1) controller.loadMore(results);
          final movie = movies[index];
          return MovieCard(
            movie: movie,
            favoriteCallBack: () => controller.favoriteMovie(movie),
          );
        },
      ),
    );
  }
}
