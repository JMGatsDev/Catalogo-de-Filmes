import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/repository/movies/movies_repository.dart';

import './movies_service.dart';

class MoviesServiceImpl implements MoviesService {
  final MoviesRepository _moviesRepository;

  MoviesServiceImpl({required MoviesRepository moviesRepository})
      : _moviesRepository = moviesRepository;

  @override
  Future<List<MovieModel>> getPopularMovies(int page, {int? genreId}) =>
      _moviesRepository.getPopularMovies(page, genreId: genreId);

  @override
  Future<List<MovieModel>> getTopRated(int page, {int? genreId}) =>
      _moviesRepository.getTopRated(page, genreId: genreId);

  @override
  Future<List<MovieModel>> searchMovies(String title, int page) =>
      _moviesRepository.searchMovies(title, page);

  @override
  Future<MovieDetailModel?> getDetail(int id) =>
      _moviesRepository.getDetail(id);

  @override
  Future<void> addOrRemoveFavorite(String userId, MovieModel movieModel) =>
      _moviesRepository.addOrRemoveFavorite(userId, movieModel);

  @override
  Future<List<MovieModel>> getFavoritiesMovies(String userId) =>
      _moviesRepository.getFavoritiesMovies(userId);
}
