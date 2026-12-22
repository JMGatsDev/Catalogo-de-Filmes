import 'package:app_filmes/services/login/login_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  static const NAVIGATOR_KEY = 1;
  static const INDEX_PAGE_EXIT = 2;
  final LoginService _loginService;

  HomeController({required LoginService loginService})
      : _loginService = loginService;

  final _pages = ['/movies', '/favorites'];

  final _pageIndex = 0.obs;

  //encapsulando
  int get pageIndex => _pageIndex.value;

  Future<void> goToPage(int page) async {
    if (page == INDEX_PAGE_EXIT) {
      final exit = await Get.dialog<bool>(AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Você vai precisar entrar com o Google de novo.'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Sair')),
        ],
      ));
      if (exit == true) await _loginService.logout();
    } else {
      _pageIndex(page);
      Get.offNamed(_pages[page],
          id: NAVIGATOR_KEY); //navegando entre as paginas
    }
  }
}
