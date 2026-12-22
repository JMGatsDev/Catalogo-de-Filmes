import 'package:app_filmes/modules/login/login_controller.dart';
import 'package:app_filmes/modules/login/login_page.dart';
import 'package:app_filmes/services/login/login_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _LoginServiceComFalha extends Fake implements LoginService {
  @override
  Future<Never> login() async => throw Exception('falha');
}

/// Como no app: a troca de sessão abre a home antes de o login terminar.
class _LoginServiceComSucesso extends Fake implements LoginService {
  @override
  Future<UserCredential> login() async {
    Get.offAllNamed('/home');
    return _Credencial();
  }
}

class _Credencial extends Fake implements UserCredential {}

void main() {
  testWidgets('login com sucesso abre a home e não fica carregando',
      (tester) async {
    Get.put(LoginController(loginService: _LoginServiceComSucesso()));
    await tester.pumpWidget(GetMaterialApp(initialRoute: '/login', getPages: [
      GetPage(name: '/login', page: () => const LoginPage()),
      GetPage(name: '/home', page: () => const Scaffold(body: Text('home'))),
    ]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entrar com Google'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    Get.reset();
  });

  testWidgets('mostra aviso quando o login falha', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final controller =
        Get.put(LoginController(loginService: _LoginServiceComFalha()));

    controller.login();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Não foi possível entrar'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
