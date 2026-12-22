# 🎬 Catálogo de Filmes

[![CI](https://github.com/JMGatsDev/Catalogo-de-Filmes/actions/workflows/ci.yml/badge.svg)](https://github.com/JMGatsDev/Catalogo-de-Filmes/actions/workflows/ci.yml)

App Flutter para descobrir filmes: busca em todo o catálogo do TMDB, trailer, onde assistir no Brasil e favoritos sincronizados na nuvem.
Os dados vêm da API do [The Movie Database (TMDB)](https://www.themoviedb.org/).

<p align="center">
  <img src="docs/prints/login.png" width="230" alt="Tela de login">
  <img src="docs/prints/home.png" width="230" alt="Tela inicial com filmes em destaque">
  <img src="docs/prints/busca.png" width="230" alt="Resultados da busca em grade">
  <img src="docs/prints/detalhe.png" width="230" alt="Detalhes do filme com trailer">
  <img src="docs/prints/onde-assistir.png" width="230" alt="Onde assistir e elenco">
  <img src="docs/prints/favoritos.png" width="230" alt="Filmes favoritos">
</p>

## ✨ Funcionalidades
- **Login com Google** (Firebase Authentication)
- **Início** com filmes em destaque, mais populares e mais bem avaliados, que carregam mais títulos ao rolar
- **Busca** por nome em todo o TMDB
- **Filtro por gênero** no catálogo inteiro
- **Detalhes do filme:** sinopse, nota, duração, elenco e **trailer** no YouTube
- **Onde assistir:** streamings disponíveis no Brasil
- **Favoritos** no Cloud Firestore, visíveis só para o próprio usuário
- **Sem internet?** O app avisa e oferece tentar de novo

## 🛠️ Tecnologias
| Área | Pacotes |
|---|---|
| Estado, rotas e injeção de dependência | `get` (GetX) |
| Backend as a service | `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_remote_config` |
| Interface | Material 3, `transparent_image`, `url_launcher` |

## 🧱 Arquitetura
Organização em camadas com **GetX** (módulos + bindings):

```
lib/
├── application/   # bindings globais, auth, models, rest client, tema e widgets de UI
├── modules/       # telas: splash, login, home, movies, movie_detail, favorites
├── services/      # regras de negócio (interfaces + implementações)
└── repository/    # acesso a dados: TMDB (GetConnect) e Firestore
```

Cada módulo tem **page → controller → binding**. Os controllers falam com **services**, que usam **repositories**.
A **chave da API do TMDB não fica no código**: ela é lida do Firebase Remote Config (`api_token`).

## ▶️ Como rodar
Pré-requisitos: Flutter (Dart ≥ 3.3), uma conta no Firebase e uma chave da API do TMDB.

1. Crie um projeto no Firebase e conecte o app com o [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup):
   ```bash
   flutterfire configure
   ```
2. No Firebase, ative o **login com Google** (Authentication) e o **Cloud Firestore**, com estas regras:
   ```
   rules_version = '2';

   service cloud.firestore {
     match /databases/{database}/documents {
       match /favorities/{userId}/movies/{doc} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
     }
   }
   ```
   No Android, cadastre também o SHA-1 da sua chave de debug no app do Firebase.
3. No **Remote Config**, crie o parâmetro `api_token` com a sua chave do TMDB.
4. Rode o app:
   ```bash
   flutter pub get
   flutter run
   ```

## 🧪 Testes
Cobrem login, paginação, busca, detalhes, favoritos e o layout em tela pequena com letra grande. O CI roda a análise e os testes a cada PR:
```bash
flutter test
```

## 📚 O que aprendi
Aprofundei o uso do **GetX** para estado, rotas e ciclo de vida, a integração com **Firebase** (Auth, Firestore e Remote Config) e o consumo de uma API REST real, mantendo a chave fora do código.

## 🙏 Créditos
Dados e imagens dos filmes: [TMDB](https://www.themoviedb.org/). Onde assistir: [JustWatch](https://www.justwatch.com/).
This product uses the TMDB API but is not endorsed or certified by TMDB.

---
Desenvolvido por **João Marcos Gatis**. [Portfólio](https://jmgatsdev.github.io) · [LinkedIn](https://www.linkedin.com/in/joaomarcosgatis/)
