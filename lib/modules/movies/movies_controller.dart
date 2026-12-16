import 'package:app_filmes/application/auth/auth_service.dart';
import 'package:app_filmes/application/models/genre_model.dart';
import 'package:app_filmes/application/models/movie_model.dart';
import 'package:app_filmes/application/ui/messages/messages_mixin.dart';
import 'package:app_filmes/services/genres/genres_services.dart';
import 'package:app_filmes/services/movies/movies_service.dart';
import 'package:get/get.dart';

/// Lista do TMDB carregada página por página.
class PagedMovies {
  final Future<List<MovieModel>> Function(int page) fetch;

  /// A busca do TMDB não aceita gênero, então o filtro é feito aqui.
  final bool filterByGenre;

  /// Filmes exibidos, já com o filtro de gênero.
  final visible = <MovieModel>[].obs;
  var all = <MovieModel>[];
  var page = 0;
  var loading = false;
  var finished = false;

  PagedMovies(this.fetch, {this.filterByGenre = false});
}

class MoviesController extends GetxController with MessagesMixin {
  final _message = Rxn<MessageModel>();
  final MoviesService _moviesService;
  final GenresServices _genresServices;
  final AuthService _authService;

  final genres = <GenreModel>[].obs;
  late final _allPopular = PagedMovies(_moviesService.getPopularMovies);
  late final _allTopRated = PagedMovies(_moviesService.getTopRated);

  /// Listas na tela: as completas ou as do gênero selecionado.
  late final popularMovies = _allPopular.obs;
  late final topRatedMovies = _allTopRated.obs;

  /// A carga inicial falhou: a tela oferece tentar de novo.
  final loadFailed = false.obs;

  /// Nulo quando não há busca ativa.
  final searchResults = Rxn<PagedMovies>();
  final _searchText = ''.obs;

  var _favoriteIds = <int>{};

  final genreSelected = Rxn<GenreModel>();

  MoviesController(
      {required MoviesService moviesService,
      required GenresServices genresServices,
      required AuthService authService})
      : _genresServices = genresServices,
        _moviesService = moviesService,
        _authService = authService;

  @override
  void onInit() {
    super.onInit();
    messageListener(_message);
    debounce(_searchText, _search, time: const Duration(milliseconds: 500));
  }

  @override
  void onReady() {
    super.onReady();
    loadMovies();
  }

  Future<void> loadMovies() async {
    loadFailed.value = false;
    try {
      final genresData = await _genresServices.getGenres();
      genres.assignAll(genresData);

      _favoriteIds = await _getFavoriteIds();
      await _loadNextPage(_allPopular);
      await _loadNextPage(_allTopRated);
    } catch (e, s) {
      loadFailed.value = true;
      _showError(e, s);
    }
  }

  void _showError(Object e, StackTrace s) {
    print(e);
    print(s);
    _message(
      MessageModel.error(
          title: 'Não foi possível carregar os filmes',
          message: 'Verifique sua conexão e tente de novo.'),
    );
  }

  Future<void> loadMore(PagedMovies movies) async {
    try {
      await _loadNextPage(movies);
    } catch (e, s) {
      _showError(e, s);
    }
  }

  Future<void> _loadNextPage(PagedMovies movies) async {
    if (movies.loading || movies.finished) return;
    movies.loading = true;
    try {
      final newMovies = await movies.fetch(movies.page + 1);
      movies.page++;
      movies.finished = newMovies.isEmpty;
      // O TMDB pode repetir um filme em páginas seguidas.
      final ids = movies.all.map((m) => m.id).toSet();
      movies.all.addAll(newMovies
          .where((m) => ids.add(m.id))
          .map((m) => m.copyWith(favorite: _favoriteIds.contains(m.id))));
    } finally {
      movies.loading = false;
    }
    _applyGenre(movies);
  }

  void search(String title) => _searchText.value = title.trim();

  Future<void> _search(String title) async {
    if (title.isEmpty) {
      searchResults.value = null;
      return;
    }
    final results =
        PagedMovies((page) => _moviesService.searchMovies(title, page),
            filterByGenre: true);
    await loadMore(results);
    // Ignora a busca se ela falhou ou se o texto mudou enquanto ela chegava.
    if (results.page > 0 && title == _searchText.value) {
      searchResults.value = results;
    }
  }

  void _applyGenre(PagedMovies movies) {
    final genre = genreSelected.value;
    movies.visible.assignAll(genre == null || !movies.filterByGenre
        ? movies.all
        : movies.all.where((m) => m.genres.contains(genre.id)));
  }

  Set<PagedMovies> get _lists => {
        _allPopular,
        _allTopRated,
        popularMovies.value,
        topRatedMovies.value,
        if (searchResults.value != null) searchResults.value!,
      };

  Future<void> filterMoviesByGenre(GenreModel genreModel) async {
    if (genreModel.id == genreSelected.value?.id) {
      _clearGenre();
      return;
    }
    genreSelected.value = genreModel;
    _lists.forEach(_applyGenre);

    final popular = PagedMovies((page) =>
        _moviesService.getPopularMovies(page, genreId: genreModel.id));
    final topRated = PagedMovies(
        (page) => _moviesService.getTopRated(page, genreId: genreModel.id));
    try {
      await Future.wait([_loadNextPage(popular), _loadNextPage(topRated)]);
      // Ignora a resposta se o gênero mudou enquanto ela chegava.
      if (genreSelected.value?.id != genreModel.id) return;
      popularMovies.value = popular;
      topRatedMovies.value = topRated;
    } catch (e, s) {
      if (genreSelected.value?.id == genreModel.id) _clearGenre();
      _showError(e, s);
    }
  }

  void _clearGenre() {
    genreSelected.value = null;
    popularMovies.value = _allPopular;
    topRatedMovies.value = _allTopRated;
    _lists.forEach(_applyGenre);
  }

  Future<void> favoriteMovie(MovieModel movieModel) async {
    final user = _authService.user;
    if (user != null) {
      var newMovie = movieModel.copyWith(favorite: !movieModel.favorite);
      await _moviesService.addOrRemoveFavorite(user.uid, newMovie);
      updateFavorite(newMovie);
    }
  }

  /// Reflete nas listas um favorito já salvo.
  void updateFavorite(MovieModel movie) {
    movie.favorite ? _favoriteIds.add(movie.id) : _favoriteIds.remove(movie.id);
    for (final movies in _lists) {
      movies.all = movies.all
          .map((m) => m.id == movie.id ? m.copyWith(favorite: movie.favorite) : m)
          .toList();
      _applyGenre(movies);
    }
  }

  Future<Set<int>> _getFavoriteIds() async {
    var user = _authService.user;
    if (user == null) return {};
    final favorites = await _moviesService.getFavoritiesMovies(user.uid);
    return favorites.map((m) => m.id).toSet();
  }
}
