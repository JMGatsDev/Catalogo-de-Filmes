import 'dart:convert';

import 'package:app_filmes/application/models/cast_model.dart';
import 'package:app_filmes/application/models/genre_model.dart';
import 'package:app_filmes/application/models/watch_provider_model.dart';

class MovieDetailModel {
  final String title;
  final double stars;
  final String backdropPath;

  /// Duração em minutos; 0 quando o TMDB não informa.
  final int runtime;
  final List<GenreModel> genres;
  final List<String> urlImages;
  final DateTime? releaseDate;
  final String overview;
  final List<String> productionCompanies;
  final String originalLanguage;
  final List<CastModel> cast;
  final String? trailerUrl;

  /// Onde assistir no Brasil sem alugar nem comprar.
  final List<WatchProviderModel> watchProviders;
  MovieDetailModel({
    required this.title,
    required this.stars,
    required this.backdropPath,
    required this.runtime,
    required this.genres,
    required this.urlImages,
    required this.releaseDate,
    required this.overview,
    required this.productionCompanies,
    required this.originalLanguage,
    required this.cast,
    required this.trailerUrl,
    required this.watchProviders,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'vote_average': stars,
      'backdrop_path': backdropPath,
      'runtime': runtime,
      'genres': genres.map((x) => x.toMap()).toList(),
      'urlImages': urlImages,
      'release_date': releaseDate?.millisecondsSinceEpoch,
      'overview': overview,
      'production_companies': productionCompanies,
      'original_language': originalLanguage,
      'cast': cast.map((x) => x.toMap()).toList(),
      'trailer_url': trailerUrl,
      'watch_providers': watchProviders.map((x) => x.toMap()).toList(),
    };
  }

  factory MovieDetailModel.fromMap(Map<String, dynamic> map) {
    var urlImagesPosters = map['images']['posters'];
    var urlImages = urlImagesPosters
            ?.map<String>(
                (i) => 'https://image.tmdb.org/t/p/w200${i['file_path']}')
            .toList() ??
        const [];
    return MovieDetailModel(
      title: map['title'] ?? '',
      stars: map['vote_average']?.toDouble() ?? 0.0,
      backdropPath: map['backdrop_path'] ?? '',
      runtime: map['runtime'] ?? 0,
      genres: List<GenreModel>.from(
          map['genres']?.map((x) => GenreModel.fromMap(x)) ?? const []),
      urlImages: urlImages,
      releaseDate: DateTime.tryParse(map['release_date'] ?? ''),
      overview: map['overview'] ?? '',
      productionCompanies:
          List<dynamic>.from(map['production_companies'] ?? const [])
              .map<String>((p) => p['name'])
              .toList(),
      originalLanguage: map['original_language'] ?? '',
      cast: List<CastModel>.from(
          map['credits']['cast']?.map((x) => CastModel.fromMap(x)) ?? const []),
      trailerUrl: _trailerUrl(map['videos']?['results'] ?? const []),
      watchProviders:
          _watchProviders(map['watch/providers']?['results']?['BR'] ?? const {}),
    );
  }

  /// Prefere o trailer em português.
  static String? _trailerUrl(List<dynamic> videos) {
    final trailers = List<dynamic>.from(videos)
        .where((v) => v['site'] == 'YouTube' && v['type'] == 'Trailer')
        .toList();
    if (trailers.isEmpty) return null;
    final trailer = trailers.firstWhere((v) => v['iso_639_1'] == 'pt',
        orElse: () => trailers.first);
    return 'https://www.youtube.com/watch?v=${trailer['key']}';
  }

  static List<WatchProviderModel> _watchProviders(Map<String, dynamic> country) {
    final ids = <int>{};
    return [
      for (final type in const ['flatrate', 'free', 'ads'])
        for (final p in country[type] ?? const [])
          if (ids.add(p['provider_id'])) WatchProviderModel.fromMap(p),
    ];
  }

  String toJson() => json.encode(toMap());

  factory MovieDetailModel.fromJson(String source) =>
      MovieDetailModel.fromMap(json.decode(source));
}
