import 'package:app_filmes/application/models/cast_model.dart';
import 'package:app_filmes/application/ui/theme_extensions.dart';
import 'package:app_filmes/application/ui/widgets/tmdb_image.dart';
import 'package:flutter/material.dart';

class MovieCast extends StatelessWidget {
  const MovieCast({super.key, required this.castModel});
  final CastModel castModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      margin: const EdgeInsets.only(right: 8),
      child: Column(
        children: [
          ClipOval(
            child: SizedBox.square(
              dimension: 76,
              child: TmdbImage(castModel.image, fallback: Icons.person),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            castModel.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          Text(
            castModel.character,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: context.ThemeGrey),
          ),
        ],
      ),
    );
  }
}
