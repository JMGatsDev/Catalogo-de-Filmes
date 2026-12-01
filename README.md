# 🎬 Catálogo de Filmes

App Flutter para descobrir filmes: busca, filtro por gênero, detalhes completos de cada título e lista de favoritos sincronizada na nuvem.
Os dados vêm da API do [The Movie Database (TMDB)](https://www.themoviedb.org/).

<!-- Prints: adicionar imagens em docs/prints/ e descomentar
<p align="center">
  <img src="docs/prints/home.png" width="230">
  <img src="docs/prints/detalhe.png" width="230">
  <img src="docs/prints/favoritos.png" width="230">
</p>
-->

## ✨ Funcionalidades
- **Login com Google** (Firebase Authentication)
- **Listas de filmes** populares e mais bem avaliados
- **Busca** por nome e **filtro por gênero**
- **Detalhes do filme:** sinopse, nota em estrelas, elenco principal e produtoras
- **Favoritos** salvos no Cloud Firestore, por usuário

## 🛠️ Tecnologias
| Área | Pacotes |
|---|---|
| Estado, rotas e injeção de dependência | `get` (GetX) |
| Backend as a service | `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_remote_config` |
| Interface | `flutter_rating_stars`, `transparent_image`, `flutter_signin_button`, `intl` |

## 🧱 Arquitetura
Organização em camadas com **GetX** (módulos + bindings):

```
lib/
├── application/   # bindings globais, auth, models, rest client, tema e mixins de UI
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
2. No Firebase, ative o **login com Google** (Authentication) e o **Cloud Firestore**.
3. No **Remote Config**, crie o parâmetro `api_token` com a sua chave do TMDB.
4. Rode o app:
   ```bash
   flutter pub get
   flutter run
   ```

## 📚 O que aprendi
Aprofundei o uso do **GetX** para estado, rotas e ciclo de vida, a integração com **Firebase** (Auth, Firestore e Remote Config) e o consumo de uma API REST real, mantendo a chave fora do código.

---
Desenvolvido por **João Marcos Gatis**. [Portfólio](https://jmgatsdev.github.io) · [LinkedIn](https://www.linkedin.com/in/joaomarcosgatis/)
