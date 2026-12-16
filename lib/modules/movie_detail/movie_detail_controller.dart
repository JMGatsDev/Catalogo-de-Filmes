import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/movie_detail_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/loader/loader_mixin.dart';
import 'package:app_filmes/application/ui/messages/messages_mixin.dart';
import 'package:app_filmes/modules/favorites/favorites_controller.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class MovieDetailController extends GetxController
    with LoaderMixin, MessagesMixin {
  final MoviesService _moviesService;
  final AuthService _authService;

  /// Filme do cartão tocado, com o favorito atualizado.
  final Rx<MovieModel> selectedMovie;
  var loading = false.obs;
  var message = Rxn<MessageModel>();
  var movie = Rxn<MovieDetailModel>();

  MovieDetailController(
      {required MovieModel selectedMovie,
      required MoviesService moviesService,
      required AuthService authService})
      : selectedMovie = selectedMovie.obs,
        _moviesService = moviesService,
        _authService = authService;

  @override
  void onInit() {
    super.onInit();
    loaderListener(loading);
    messageListener(message);
  }

  @override
  void onReady() async{
    super.onReady();
    try {
  loading(true);
  final moviedetailData = await _moviesService.getDetail(selectedMovie.value.id); 
  movie.value = moviedetailData;
  loading(false);
} on Exception catch (e,s) {
print(e);
print(s);
loading(false);
message(MessageModel.error(title: 'Error', message: 'Erro ao buscar detalhe do filme'));
}

  }

  Future<void> toggleFavorite() async {
    final user = _authService.user;
    if (user == null) return;
    final newMovie =
        selectedMovie.value.copyWith(favorite: !selectedMovie.value.favorite);
    try {
      await _moviesService.addOrRemoveFavorite(user.uid, newMovie);
    } catch (e, s) {
      debugPrint('$e\n$s');
      message(MessageModel.error(
          title: 'Erro', message: 'Não foi possível atualizar os favoritos'));
      return;
    }
    selectedMovie.value = newMovie;
    // A tela que abriu o detalhe continua montada atrás dele.
    if (Get.isRegistered<MoviesController>()) {
      Get.find<MoviesController>().updateFavorite(newMovie);
    }
    if (Get.isRegistered<FavoritesController>()) {
      await Get.find<FavoritesController>().getFavorites();
    }
  }

  Future<void> openTrailer(String url) async {
    try {
      if (await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (e) {
      debugPrint('$e');
    }
    message(MessageModel.error(
        title: 'Erro', message: 'Não foi possível abrir o trailer'));
  }
}
