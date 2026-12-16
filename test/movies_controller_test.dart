import 'dart:async';

import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/genre_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:app_filmes/modules/movies/widgets/movies_grup.dart';
import 'package:app_filmes/services/genres/genres_services.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

MovieModel _movie(int id) => MovieModel.fromMap({
      'id': id,
      'title': 'Filme $id',
      'genre_ids': [id.isEven ? 2 : 1],
    });

class _MoviesService extends Fake implements MoviesService {
  final searches = <String>[];
  var offline = false;

  // Páginas 1 e 2 repetem o filme 2; a página 3 é vazia.
  static const _pages = {
    1: [1, 2],
    2: [2, 3],
  };

  @override
  Future<List<MovieModel>> getPopularMovies(int page, {int? genreId}) async {
    if (offline) throw Exception('sem rede');
    if (genreId != null) return page == 1 ? [_movie(100 + genreId)] : [];
    return (_pages[page] ?? []).map(_movie).toList();
  }

  @override
  Future<List<MovieModel>> getTopRated(int page, {int? genreId}) =>
      getPopularMovies(page, genreId: genreId);

  @override
  Future<List<MovieModel>> searchMovies(String title, int page) async {
    searches.add('$title/$page');
    return page == 1 ? [_movie(10), _movie(11)] : [];
  }
}

class _GenresServices extends Fake implements GenresServices {
  @override
  Future<List<GenreModel>> getGenres() async => [GenreModel(id: 1, name: 'A')];
}

void main() {
  late _MoviesService service;
  late MoviesController controller;
  List<int> ids(PagedMovies m) => m.visible.map((e) => e.id).toList();

  Future<void> start(WidgetTester tester, {bool offline = false}) async {
    service = _MoviesService()..offline = offline;
    controller = Get.put(MoviesController(
      moviesService: service,
      genresServices: _GenresServices(),
      authService: AuthService(),
    ));
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    await tester.pump();
    await tester.pump();
  }

  tearDown(Get.reset);

  testWidgets('carrega as páginas sem repetir filmes e para no fim',
      (tester) async {
    await start(tester);
    final popular = controller.popularMovies.value;
    expect(ids(popular), [1, 2]);

    await controller.loadMore(popular);
    expect(ids(popular), [1, 2, 3]);

    await controller.loadMore(popular);
    await controller.loadMore(popular);
    expect(popular.page, 3);
  });

  testWidgets('gênero busca no catálogo, filtra a busca e volta ao desmarcar',
      (tester) async {
    await start(tester);
    final genre = controller.genres.first;
    controller.search('duna');
    await tester.pump(const Duration(milliseconds: 600));

    await controller.filterMoviesByGenre(genre);
    expect(ids(controller.popularMovies.value), [101]);
    expect(ids(controller.topRatedMovies.value), [101]);
    expect(ids(controller.searchResults.value!), [11]);

    await controller.filterMoviesByGenre(genre);
    expect(ids(controller.popularMovies.value), [1, 2]);
    expect(ids(controller.searchResults.value!), [10, 11]);
  });

  testWidgets('falha na carga inicial permite tentar de novo', (tester) async {
    await start(tester, offline: true);
    expect(controller.loadFailed.value, isTrue);

    service.offline = false;
    await controller.loadMovies();
    expect(controller.loadFailed.value, isFalse);
    expect(ids(controller.popularMovies.value), [1, 2]);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('busca só o último texto digitado e volta ao limpar',
      (tester) async {
    await start(tester);
    controller.search('du');
    await tester.pump(const Duration(milliseconds: 100));
    controller.search('duna ');
    await tester.pump(const Duration(milliseconds: 600));
    expect(service.searches, ['duna/1']);
    expect(ids(controller.searchResults.value!), [10, 11]);

    controller.search('');
    await tester.pump(const Duration(milliseconds: 600));
    expect(controller.searchResults.value, isNull);
  });

  testWidgets('mostra o carregamento antes de dizer que não há filmes',
      (tester) async {
    await start(tester);
    final response = Completer<List<MovieModel>>();
    final movies = PagedMovies((_) => response.future);
    await tester.pumpWidget(GetMaterialApp(
        home: Scaffold(body: MoviesGrup(title: 'Filmes', movies: movies))));
    final loading = controller.loadMore(movies);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Nenhum filme encontrado'), findsNothing);

    response.complete([]);
    await loading;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Nenhum filme encontrado'), findsOneWidget);
  });

  testWidgets('mostra filme sem pôster e sem data', (tester) async {
    await tester.pumpWidget(GetMaterialApp(
        home: Scaffold(
            body: MovieCard(movie: _movie(1), favoriteCallBack: () {}))));
    await tester.pumpAndSettle();
    expect(find.text('Filme 1'), findsOneWidget);
    expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
  });
}
