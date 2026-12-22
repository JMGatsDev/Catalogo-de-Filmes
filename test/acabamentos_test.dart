import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/modules/favorites/favorites_controller.dart';
import 'package:app_filmes/modules/favorites/favorites_page.dart';
import 'package:app_filmes/modules/home/home_controller.dart';
import 'package:app_filmes/services/login/login_service.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _User extends Fake implements User {
  @override
  String get uid => 'u1';
}

class _MoviesService extends Fake implements MoviesService {
  var failing = false;

  @override
  Future<List<MovieModel>> getFavoritiesMovies(String userId) async {
    if (failing) throw Exception('sem rede');
    return [];
  }
}

class _LoginService extends Fake implements LoginService {
  var logouts = 0;

  @override
  Future<void> logout() async => logouts++;
}

void main() {
  tearDown(Get.reset);

  testWidgets('favoritos vazios explicam o que fazer e falha permite tentar',
      (tester) async {
    final service = _MoviesService()..failing = true;
    Get.put(FavoritesController(
        moviesService: service, authService: AuthService()..user = _User()));
    await tester.pumpWidget(const GetMaterialApp(home: FavoritesPage()));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar os favoritos'), findsOneWidget);

    service.failing = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Você ainda não tem favoritos'), findsOneWidget);
  });

  testWidgets('sair pede confirmação', (tester) async {
    final login = _LoginService();
    final controller = HomeController(loginService: login);
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));

    controller.goToPage(HomeController.INDEX_PAGE_EXIT);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(login.logouts, 0);
    expect(controller.pageIndex, 0);

    controller.goToPage(HomeController.INDEX_PAGE_EXIT);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair'));
    await tester.pumpAndSettle();
    expect(login.logouts, 1);
  });
}
