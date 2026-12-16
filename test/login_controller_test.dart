import 'package:app_filmes/modules/login/login_controller.dart';
import 'package:app_filmes/services/login/login_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

class _LoginServiceComFalha extends Fake implements LoginService {
  @override
  Future<Never> login() async => throw Exception('falha');
}

void main() {
  testWidgets('mostra aviso quando o login falha', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final controller =
        Get.put(LoginController(loginService: _LoginServiceComFalha()));

    controller.login();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Error ao realizar o Login'), findsOneWidget);

    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
