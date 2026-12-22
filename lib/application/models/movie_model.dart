import 'dart:convert';


class MovieModel {
  final int id;
  final String title;
  final String releaseDate;
  final String posterPath;
  final String backdropPath;
  final double stars;
  final List<int> genres;
  final bool favorite;
    MovieModel({
    required this.id,
    required this.title,
    required this.releaseDate,
    required this.posterPath,
    required this.backdropPath,
    required this.stars,
    required this.genres,
    required this.favorite
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'release_date': releaseDate,
      'poster_path': posterPath,
      'backdrop_path': backdropPath,
      'vote_average': stars,
      'genres_ids': genres,
      'favorite': favorite,
    };
  }

  factory MovieModel.fromMap(Map<String, dynamic> map) {
    return MovieModel(
      id: map['id'] ?? 0,
      title: map['title'] ?? '',
      releaseDate: map['release_date'] ?? '',
      posterPath: map['poster_path'] ?? '',
      backdropPath: map['backdrop_path'] ?? '',
      stars: map['vote_average']?.toDouble() ?? 0.0,
      genres: List<int>.from(map['genre_ids'] ?? const []),
      favorite: map['favorite'] ?? false,
    );
  }

  String toJson()=> json.encode(toMap());
  factory MovieModel.fromJson(String source) => MovieModel.fromMap(json.decode(source));

  MovieModel copyWith({
    int? id,
    String? title,
    String? releaseDate,
    String? posterPath,
    List<int>? genres,
    bool? favorite    
  }) {
    return MovieModel(
          id: id ?? this.id,
      title: title ?? this.title,
      releaseDate: releaseDate ?? this.releaseDate,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath,
      stars: stars,
      genres: genres ?? this.genres,
      favorite: favorite ?? this.favorite
    );
  }
}
