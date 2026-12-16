import 'package:get/get.dart';
import './movie_detail_controller.dart';

class MovieDetailBindings implements Bindings {
  @override
  void dependencies() {
    Get.put(MovieDetailController(
      selectedMovie: Get.arguments,
      moviesService: Get.find(),
      authService: Get.find(),
    ));
  }
}
