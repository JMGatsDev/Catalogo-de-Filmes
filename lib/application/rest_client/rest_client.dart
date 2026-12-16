import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get/get.dart';

class RestClient extends GetConnect{
  RestClient(){
    httpClient.baseUrl = 'https://api.themoviedb.org/3';

  }

  /// Chave do TMDB. Na primeira abertura, espera o Remote Config baixá-la.
  Future<String> apiToken() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.ensureInitialized();
    if (remoteConfig.getString('api_token').isEmpty) {
      await remoteConfig.fetchAndActivate();
    }
    return remoteConfig.getString('api_token');
  }

}