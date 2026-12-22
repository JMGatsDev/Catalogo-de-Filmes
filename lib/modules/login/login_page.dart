import 'package:app_filmes/application/ui/filmes_app_ui_config.dart';
import 'package:app_filmes/modules/login/login_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: FilmesAllUiConfig.background,
        child: SafeArea(
          minimum: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Image.asset('assets/images/logo.png',
                            semanticLabel: 'Filmes'),
                        const SizedBox(height: 32),
                        const Text(
                          'Sua próxima sessão começa aqui',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Descubra filmes, veja onde assistir e guarde seus favoritos.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: Image.asset('assets/images/google.png', height: 32),
                label: const Text('Entrar com Google',
                    style: TextStyle(fontSize: 16)),
                onPressed: controller.login,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
