import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/cast_model.dart';
import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_controller.dart';
import 'package:app_filmes/modules/movie_detail/movie_detail_page.dart';
import 'package:app_filmes/modules/movie_detail/widget/movie_datail_content/movie_cast.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

Map<String, dynamic> _detail([Map<String, dynamic> extra = const {}]) => {
      'title': 'Duna',
      'images': {'posters': []},
      'credits': {'cast': []},
      ...extra,
    };

Map<String, dynamic> _video(String key, String language,
        {String type = 'Trailer', String site = 'YouTube'}) =>
    {'key': key, 'iso_639_1': language, 'type': type, 'site': site};

class _User extends Fake implements User {
  @override
  String get uid => 'u1';
}

class _MoviesService extends Fake implements MoviesService {
  final saved = <bool>[];

  @override
  Future<MovieDetailModel?> getDetail(int id) async =>
      MovieDetailModel.fromMap(_detail());

  @override
  Future<void> addOrRemoveFavorite(String userId, MovieModel movie) async =>
      saved.add(movie.favorite);
}

void main() {
  test('escolhe o trailer em português e, sem ele, o primeiro', () {
    String? trailer(List<Map<String, dynamic>> videos) =>
        MovieDetailModel.fromMap(_detail({
          'videos': {'results': videos}
        })).trailerUrl;

    expect(
        trailer([
          _video('teaser', 'pt', type: 'Teaser'),
          _video('vimeo', 'pt', site: 'Vimeo'),
          _video('en', 'en'),
          _video('pt', 'pt'),
        ]),
        endsWith('v=pt'));
    expect(trailer([_video('en', 'en')]), endsWith('v=en'));
    expect(trailer([]), isNull);
  });

  test('lista os streamings do Brasil sem repetir nem incluir aluguel', () {
    Map<String, dynamic> provider(int id) =>
        {'provider_id': id, 'provider_name': 'P$id', 'logo_path': '/$id.jpg'};
    final movie = MovieDetailModel.fromMap(_detail({
      'watch/providers': {
        'results': {
          'BR': {
            'flatrate': [provider(1)],
            'ads': [provider(1), provider(2)],
            'rent': [provider(3)],
          },
          'US': {
            'flatrate': [provider(4)]
          },
        }
      }
    }));
    expect(movie.watchProviders.map((p) => p.name), ['P1', 'P2']);
    expect(MovieDetailModel.fromMap(_detail()).watchProviders, isEmpty);
  });

  testWidgets('mostra um ícone quando o ator não tem foto', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: MovieCast(
            castModel: CastModel.fromMap({'original_name': 'Ator'}))));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.text('Ator'), findsOneWidget);
  });

  testWidgets('favorita e desfavorita na tela de detalhes', (tester) async {
    final service = _MoviesService();
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    Get.put(MovieDetailController(
      selectedMovie: MovieModel.fromMap({'id': 1, 'title': 'Duna'}),
      moviesService: service,
      authService: AuthService()..user = _User(),
    ));
    Get.to(() => const MovieDetailPage());
    await tester.pumpAndSettle();
    expect(find.text('Não disponível em streaming no Brasil'), findsOneWidget);
    expect(find.text('Ver trailer'), findsNothing);

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(service.saved, [true, false]);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    Get.reset();
  });
}
