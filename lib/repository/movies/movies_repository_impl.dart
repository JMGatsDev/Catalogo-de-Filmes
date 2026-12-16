import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/rest_client/rest_client.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'movies_repository.dart';

class MoviesRepositoryImpl implements MoviesRepository {
  final RestClient _restClient;

  MoviesRepositoryImpl({required RestClient restClient})
      : _restClient = restClient;

  @override
  Future<List<MovieModel>> getPopularMovies(int page, {int? genreId}) =>
      _getMovies(genreId == null ? '/movie/popular' : '/discover/movie', page,
          'Erro ao buscar Filmes Populares',
          query: genreId == null
              ? const {}
              : {'with_genres': '$genreId', 'sort_by': 'popularity.desc'});

  @override
  Future<List<MovieModel>> getTopRated(int page, {int? genreId}) =>
      _getMovies(genreId == null ? '/movie/top_rated' : '/discover/movie', page,
          'Erro ao buscar Top Filmes',
          query: genreId == null
              ? const {}
              : {
                  'with_genres': '$genreId',
                  'sort_by': 'vote_average.desc',
                  // Sem um mínimo de votos, o topo são filmes com um único voto 10.
                  'vote_count.gte': '200',
                });

  @override
  Future<List<MovieModel>> searchMovies(String title, int page) =>
      _getMovies('/search/movie', page, 'Erro ao procurar Filmes',
          query: {'query': title});

  Future<List<MovieModel>> _getMovies(
      String path, int page, String errorMessage,
      {Map<String, String> query = const {}}) async {
    final results = await _restClient.get<List<MovieModel>>(
      path,
      query: {
        'api_key': await _restClient.apiToken(),
        'language': 'pt-br',
        'page': '$page',
        ...query,
      },
      decoder: (data) {
        final results = data['results'];
        if (results != null) {
          return results.map<MovieModel>((v) => MovieModel.fromMap(v)).toList();
        }
        return <MovieModel>[];
      },
    );
    if (results.hasError) {
      print('$errorMessage [${results.statusText}]');
      throw Exception(errorMessage);
    }
    return results.body ?? <MovieModel>[];
  }

  @override
  Future<MovieDetailModel?> getDetail(int id) async {
    final result = await _restClient.get<MovieDetailModel?>(
      '/movie/$id',
      query: {
        'api_key': await _restClient.apiToken(),
        'language': 'pt-br',
        'page': '1',
        'append_to_response': 'images,credits,videos,watch/providers',
        'include_image_language': 'en,pt-br',
        'include_video_language': 'pt,en'
      },
      decoder: (data) {
        return MovieDetailModel.fromMap(data);
      },
    );
    if (result.hasError) {
      print('Erro ao buscar detalhes do filme [${result.statusText}]');
      throw Exception('Erro ao buscar detalhes do Filme');
    }
    return result.body;
  }

  @override
  Future<void> addOrRemoveFavorite(String userId, MovieModel movieModel) async {
    try {
      var favoriteCollection = FirebaseFirestore.instance
          .collection('favorities')
          .doc(userId)
          .collection('movies');
      if (movieModel.favorite == true) {
        favoriteCollection.add(movieModel.toMap());
      } else {
        var favoriteData = await favoriteCollection
            .where('id', isEqualTo: movieModel.id)
            .limit(1)
            .get();
        for (final doc in favoriteData.docs) {
          doc.reference.delete();
        }
      }
    } catch (e) {
      print('Erro ao Favoritar Filme');
      rethrow;
    }
  }

  @override
  Future<List<MovieModel>> getFavoritiesMovies(String userId) async {
    var favoritesMovies = await FirebaseFirestore.instance
        .collection('favorities')
        .doc(userId)
        .collection('movies')
        .get();

    final listFavorites = <MovieModel>[];
    for (var movie in favoritesMovies.docs) {
      listFavorites.add(
        MovieModel.fromMap(
          movie.data(),
        ),
      );
    }
    return listFavorites;
  }
}
