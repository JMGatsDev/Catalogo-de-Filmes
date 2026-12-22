import 'package:app_filmes/repository/login/login_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginRepositoryImpl implements LoginRepository{
  @override
  Future<UserCredential> login() async{
    final googleUser = await GoogleSignIn().signIn();
    final googleAuth = await googleUser?.authentication;
    if (googleAuth != null) {
      final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
      // Sem resposta do Firebase, a tela de login ficaria presa carregando.
      return FirebaseAuth.instance
          .signInWithCredential(credential)
          .timeout(const Duration(seconds: 30));
    } else {
      throw Exception('Erros ao realizar login com o google');
    }
  }

  @override
  Future<void> logout() async {
    // await GoogleSignIn().signOut();
   await FirebaseAuth.instance.signOut();
  }

}