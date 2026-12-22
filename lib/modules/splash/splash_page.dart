import 'package:app_filmes/application/ui/filmes_app_ui_config.dart';
import 'package:app_filmes/modules/splash/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SplashPage extends StatefulWidget {
  SplashPage({super.key});

  final controller = Get.put(SplashController());

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
            width: Get.width,
            height: Get.height,
            decoration: FilmesAllUiConfig.background,
            child: Image.asset('assets/images/logo.png')),
      ),
    );
  }
}
