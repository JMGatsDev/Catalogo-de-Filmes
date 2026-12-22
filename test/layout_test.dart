import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/genre_model.dart';
import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/filmes_app_ui_config.dart';
import 'package:app_filmes/application/ui/widgets/movie_card.dart';
import 'package:app_filmes/modules/login/login_controller.dart';
import 'package:app_filmes/modules/login/login_page.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_controller.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_page.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:app_filmes/modules/movies/movies_page.dart';
import 'package:app_filmes/services/genres/genres_services.dart';
import 'package:app_filmes/services/login/login_service.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

const _longTitle = 'Um título de filme bem comprido para caber em pouco espaço';

final _movies = List.generate(
    8,
    (i) => MovieModel.fromMap({
          'id': i,
          'title': _longTitle,
          'release_date': '2026-01-01',
          'vote_average': 8.1,
        }));

class _MoviesService extends Fake implements MoviesService {
  @override
  Future<List<MovieModel>> getPopularMovies(int page, {int? genreId}) async =>
      page == 1 ? _movies : [];

  @override
  Future<List<MovieModel>> getTopRated(int page, {int? genreId}) =>
      getPopularMovies(page);

  @override
  Future<List<MovieModel>> searchMovies(String title, int page) =>
      getPopularMovies(page);

  @override
  Future<MovieDetailModel?> getDetail(int id) async =>
      MovieDetailModel.fromMap({
        'title': _longTitle,
        'vote_average': 8.1,
        'runtime': 169,
        'overview': _longTitle * 5,
        'genres': [
          {'id': 1, 'name': 'Ficção científica'},
          {'id': 2, 'name': 'Aventura'},
        ],
        'images': {
          'posters': [
            {'file_path': '/a.jpg'}
          ]
        },
        'credits': {
          'cast': List.filled(
              3, {'original_name': _longTitle, 'character': _longTitle})
        },
        'videos': {
          'results': [
            {'site': 'YouTube', 'type': 'Trailer', 'key': 'k'}
          ]
        },
      });
}

class _GenresServices extends Fake implements GenresServices {
  @override
  Future<List<GenreModel>> getGenres() async =>
      [GenreModel(id: 1, name: 'Ação')];
}

class _LoginService extends Fake implements LoginService {}

/// Um estouro de layout vira exceção e reprova o teste.
void main() {
  Future<void> show(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(Get.reset);
    await tester.pumpWidget(GetMaterialApp(
        theme: FilmesAllUiConfig.theme, home: Scaffold(body: page)));
    await tester.pumpAndSettle();
  }

  testWidgets('login cabe em tela pequena com letra grande', (tester) async {
    Get.put(LoginController(loginService: _LoginService()));
    await show(tester, const LoginPage());
    expect(find.text('Entrar com Google'), findsOneWidget);
  });

  testWidgets('início e busca cabem em tela pequena com letra grande',
      (tester) async {
    Get.put(MoviesController(
        moviesService: _MoviesService(),
        genresServices: _GenresServices(),
        authService: AuthService()));
    await show(tester, const MoviesPage());
    await tester.enterText(find.byType(TextField), 'duna');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(MovieCard), findsWidgets);
    expect(find.text('Mais Populares'), findsNothing);

    await tester.tap(find.byTooltip('Limpar busca'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Limpar busca'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Mais Populares'), findsOneWidget);
  });

  testWidgets('detalhe cabe em tela pequena com letra grande', (tester) async {
    Get.put(MovieDetailController(
        selectedMovie: _movies.first,
        moviesService: _MoviesService(),
        authService: AuthService()));
    await show(tester, const MovieDetailPage());
    expect(find.text('2026 • 2h 49min'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Elenco'), findsOneWidget);
  });
}
