import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_datail_content/movie_detail_content.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_detail_header.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import './movie_detail_controller.dart';

class MovieDetailPage extends GetView<MovieDetailController> {
  const MovieDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhe'),
        actions: [
          Obx(() {
            final favorite = controller.selectedMovie.value.favorite;
            return IconButton(
              tooltip: favorite
                  ? 'Remover dos favoritos'
                  : 'Adicionar aos favoritos',
              icon: Icon(favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? context.ThemeRed : null),
              onPressed: controller.toggleFavorite,
            );
          }),
        ],
      ),
      body: SingleChildScrollView(child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MovieDetailHeader(
              movieDetailModel: controller.movie.value,
            ),
            MovieDetailContent(
              movieDetailModel: controller.movie.value,
            )
          ],
        );
      })),
    );
  }
}
