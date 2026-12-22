import 'package:app_filmes/application/ui/widgets/empty_message.dart';
import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/modules/favorites/favorites_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class FavoritesPage extends GetView<FavoritesController> {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false, //Retirar o botão de voltar
        title: const Text('Meus Favoritos'),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.loadFailed.value) {
          return EmptyMessage(
            icon: Icons.cloud_off,
            title: 'Não foi possível carregar os favoritos',
            onRetry: controller.getFavorites,
          );
        }
        final movies = controller.movies;
        if (movies.isEmpty) {
          return const EmptyMessage(
            icon: Icons.favorite_border,
            title: 'Você ainda não tem favoritos',
            text: 'Toque no coração de um filme para guardá-lo aqui.',
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: movieGridDelegate,
          itemCount: movies.length,
          itemBuilder: (_, index) {
            final movie = movies[index];
            return MovieCard(
              movie: movie,
              favoriteCallBack: () => controller.removeFavorite(movie),
            );
          },
        );
      }),
    );
  }
}
