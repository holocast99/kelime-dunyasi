import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/toy_button.dart';
import '../../data/models/word.dart';
import '../../state/dictionary_controller.dart';
import '../home/widgets/word_result_card.dart';
import '../detail/word_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  Future<void> _open(BuildContext context, Word word) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => WordDetailScreen(word: word)),
    );
  }

  Future<void> _remove(BuildContext context, Word word) async {
    await context.read<DictionaryController>().toggleFavorite(word);
  }

  @override
  Widget build(BuildContext context) {
    final dictionary = context.watch<DictionaryController>();
    final favorites = dictionary.favoriteWords;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: AppColors.pageGradient,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ToyButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      width: 50,
                      height: 46,
                      borderRadius: 16,
                      color: AppColors.surface,
                      baseColor: const Color(0xFFE2D9CB),
                      padding: EdgeInsets.zero,
                      semanticLabel: 'Geri',
                      child: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'FAVORİLERİM',
                      style: AppType.label(13, color: AppColors.inkSoft, letterSpacing: 2),
                    ),
                    const SizedBox(width: 9),
                    TinyBadge(
                      '${favorites.length}',
                      color: AppColors.pink.withOpacity(.16),
                      textColor: AppColors.pinkDeep,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Sevdiğin kelimeler',
                  style: AppType.display(34, color: AppColors.ink, height: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kalplere dokunarak kelimelerini burada saklayabilirsin.',
                  style: AppType.body(14, color: AppColors.inkSoft, weight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: favorites.isEmpty
                      ? const _EmptyFavorites()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final two = constraints.maxWidth > 850;
                            if (two) {
                              return GridView.builder(
                                padding: const EdgeInsets.only(bottom: 24),
                                itemCount: favorites.length,
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisExtent: 112,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemBuilder: (context, index) {
                                  final word = favorites[index];
                                  return _FavoriteCard(
                                    word: word,
                                    onOpen: () => _open(context, word),
                                    onRemove: () => _remove(context, word),
                                  );
                                },
                              );
                            }
                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: favorites.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final word = favorites[index];
                                return _FavoriteCard(
                                  word: word,
                                  onOpen: () => _open(context, word),
                                  onRemove: () => _remove(context, word),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.word,
    required this.onOpen,
    required this.onRemove,
  });

  final Word word;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final color = posColor(word.pos);
    final letter = word.english.isEmpty ? '?' : word.english[0].toUpperCase();
    return Stack(
      children: [
        ToyButton(
          onPressed: onOpen,
          height: 102,
          borderRadius: 22,
          color: AppColors.surface,
          baseColor: const Color(0xFFE3DACD),
          padding: const EdgeInsets.fromLTRB(14, 10, 66, 10),
          semanticLabel: '${word.english}, ${word.primaryTurkish}',
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    letter,
                    style: AppType.display(25, color: color, height: 1),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.displayEnglish,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.display(25, height: 1),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      word.shortTurkish,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        15,
                        color: AppColors.inkSoft,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${word.reading}  ·  ${word.ipa}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        10.5,
                        color: AppColors.inkFaint,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 12,
          top: 14,
          child: ToyButton(
            onPressed: onRemove,
            width: 42,
            height: 40,
            borderRadius: 13,
            color: AppColors.pink,
            baseColor: AppColors.pinkDeep,
            padding: EdgeInsets.zero,
            semanticLabel: 'Favorilerden çıkar',
            child: const Icon(Icons.close_rounded, color: Colors.white, size: 19),
          ),
        ),
      ],
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: SoftCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFC9DF), AppColors.pink],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 42),
              ),
              const SizedBox(height: 18),
              Text(
                'Henüz favorin yok',
                style: AppType.display(28, color: AppColors.ink),
              ),
              const SizedBox(height: 7),
              Text(
                'Bir kelime kartına gir, kalbe dokun; sevdiğin kelimeler burada biriksin.',
                textAlign: TextAlign.center,
                style: AppType.body(14, color: AppColors.inkSoft, height: 1.35),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
