import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoviesGrup extends GetView<MoviesController> {
  const MoviesGrup({super.key, required this.title, required this.movies});
  final PagedMovies movies;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 240,
          child: Obx(() {
            final visible = movies.visible;
            final loading = movies.page == 0;
            if (visible.isEmpty && !loading) {
              return const Center(child: Text('Nenhum filme encontrado'));
            }
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: loading ? 4 : visible.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (loading) return const _LoadingCard();
                if (index == visible.length - 1) controller.loadMore(movies);
                final movie = visible[index];
                return SizedBox(
                  width: 130,
                  child: MovieCard(
                    movie: movie,
                    favoriteCallBack: () => controller.favoriteMovie(movie),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(bottom: 44),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
