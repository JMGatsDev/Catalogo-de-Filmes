import 'package:app_filmes/modules/favorites/favorites_page.dart';
import 'package:app_filmes/modules/favorites/favotires_bindings.dart';
import 'package:app_filmes/modules/home/home_controller.dart';
import 'package:app_filmes/modules/movies/movies_bindings.dart';
import 'package:app_filmes/modules/movies/movies_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Obx(() {
        return NavigationBar(
          onDestinationSelected: controller.goToPage,
          selectedIndex: controller.pageIndex,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.local_movies_outlined),
                selectedIcon: Icon(Icons.local_movies),
                label: 'Filmes'),
            NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Favoritos'),
          ],
        );
      }),
      body: Navigator(
        //Navegando entre as paginas
        initialRoute: '/movies',
        key: Get.nestedKey(HomeController.NAVIGATOR_KEY),
        onGenerateRoute: (settings) {
          if (settings.name == '/movies') {
            return GetPageRoute(
                settings: settings,
                page: () => const MoviesPage(),
                binding: MoviesBindings());
          }
          if (settings.name == '/favorites') {
            return GetPageRoute(
                settings: settings, page: () => const FavoritesPage(),binding: FavotiresBindings());
          }
          return null;
        },
      ),
    );
  }
}
