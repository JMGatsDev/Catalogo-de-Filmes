import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoviesFilters extends GetView<MoviesController> {
  const MoviesFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Obx(() => Row(
            children: controller.genres.map((g) {
              final selected = controller.genreSelected.value?.id == g.id;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(g.name),
                  labelStyle: TextStyle(
                      color: selected ? colors.onPrimary : colors.onSurface),
                  selected: selected,
                  selectedColor: colors.primary,
                  showCheckmark: false,
                  onSelected: (_) => controller.filterMoviesByGenre(g),
                ),
              );
            }).toList(),
          )),
    );
  }
}
