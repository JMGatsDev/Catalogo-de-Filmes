import 'package:app_filmes/modules/home/home_controller.dart';
import 'package:app_filmes/modules/movies/movies_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MoviesHeader extends StatefulWidget {
  const MoviesHeader({super.key});

  @override
  State<MoviesHeader> createState() => _MoviesHeaderState();
}

class _MoviesHeaderState extends State<MoviesHeader> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final search = Get.find<MoviesController>().search;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'O que vamos assistir?',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Sair da conta',
                icon: const Icon(Icons.logout),
                onPressed: () => Get.find<HomeController>()
                    .goToPage(HomeController.INDEX_PAGE_EXIT),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (_, value, __) => TextField(
              controller: _text,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Procurar filmes',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _text.clear();
                          search('');
                        },
                      ),
              ),
              onChanged: search,
            ),
          ),
        ],
      ),
    );
  }
}
