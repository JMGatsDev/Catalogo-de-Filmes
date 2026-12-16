import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:app_filmes/modules/movies/widgets/movies_credits.dart';
import 'package:app_filmes/modules/movies/widgets/movies_filters.dart';
import 'package:app_filmes/modules/movies/widgets/movies_grup.dart';
import 'package:app_filmes/modules/movies/widgets/movies_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoviesPage extends GetView<MoviesController> {
  const MoviesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: Get.width,
      child: ListView(
        children: [
           MoviesHeader(),
           MoviesFilters(),
          Obx(() {
            final results = controller.searchResults.value;
            if (results != null) {
              return MoviesGrup(
                key: ObjectKey(results),
                title: 'Resultados da busca',
                movies: results,
              );
            }
            if (controller.loadFailed.value) {
              return Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Text('Não foi possível carregar os filmes'),
                    TextButton(
                      onPressed: controller.loadMovies,
                      child: const Text('Tentar de novo'),
                    ),
                  ],
                ),
              );
            }
            final popular = controller.popularMovies.value;
            final topRated = controller.topRatedMovies.value;
            return Column(
              children: [
                MoviesGrup(
                    key: ObjectKey(popular),
                    title: 'Mais Populares',
                    movies: popular),
                MoviesGrup(
                    key: ObjectKey(topRated),
                    title: 'Top Filmes',
                    movies: topRated),
              ],
            );
          }),
          const MoviesCredits(),
        ],
      ),
    );
  }
}
