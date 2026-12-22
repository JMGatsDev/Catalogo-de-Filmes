import 'package:flutter/material.dart';
import 'package:transparent_image/transparent_image.dart';

/// Imagem do TMDB, com um ícone no lugar quando ela não existe.
class TmdbImage extends StatelessWidget {
  const TmdbImage(this.url, {super.key, this.fallback = Icons.movie_outlined});
  final String url;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: SizedBox.expand(
        child: FadeInImage.memoryNetwork(
          placeholder: kTransparentImage,
          image: url,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          imageErrorBuilder: (_, __, ___) =>
              Icon(fallback, size: 32, color: Colors.grey),
        ),
      ),
    );
  }
}
