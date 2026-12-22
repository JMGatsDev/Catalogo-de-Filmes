import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/application/ui/widgets/empty_message.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_datail_content/movie_detail_content.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_detail_header.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import './movie_detail_controller.dart';

class MovieDetailPage extends GetView<MovieDetailController> {
  const MovieDetailPage({super.key});

  // Fundo escuro para os ícones aparecerem sobre qualquer imagem.
  static final _overImage =
      IconButton.styleFrom(backgroundColor: Colors.black54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            leading: IconButton(
              tooltip: 'Voltar',
              style: _overImage,
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              Obx(() {
                final favorite = controller.selectedMovie.value.favorite;
                return IconButton(
                  tooltip: favorite
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                  style: _overImage,
                  icon: Icon(favorite ? Icons.favorite : Icons.favorite_border,
                      color: favorite ? context.ThemeRed : null),
                  onPressed: controller.toggleFavorite,
                );
              }),
              const SizedBox(width: 8),
            ],
            flexibleSpace: const FlexibleSpaceBar(
              background: MovieDetailBackdrop(),
            ),
          ),
          SliverToBoxAdapter(
            child: Obx(() {
              final movie = controller.movie.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MovieDetailHeader(
                    selectedMovie: controller.selectedMovie.value,
                    movieDetailModel: movie,
                  ),
                  if (movie != null)
                    MovieDetailContent(movieDetailModel: movie)
                  else if (controller.loadFailed.value)
                    EmptyMessage(
                      icon: Icons.cloud_off,
                      title: 'Não foi possível carregar os detalhes',
                      text: 'Verifique sua conexão.',
                      onRetry: controller.loadDetail,
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
