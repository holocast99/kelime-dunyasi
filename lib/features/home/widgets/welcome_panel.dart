import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/turkish_text.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/toy_button.dart';
import '../../../data/models/word.dart';

class WelcomePanel extends StatelessWidget {
  const WelcomePanel({
    super.key,
    required this.popularWords,
    required this.recentQueries,
    required this.wordCount,
    required this.onWordTap,
    required this.onQueryTap,
  });

  final List<Word> popularWords;
  final List<String> recentQueries;
  final int wordCount;
  final ValueChanged<Word> onWordTap;
  final ValueChanged<String> onQueryTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 820;
        final left = _Greeting(
          wordCount: wordCount,
          recentQueries: recentQueries,
          onQueryTap: onQueryTap,
        );
        final shownWords = popularWords.take(wide ? 8 : 12).toList(growable: false);
        final right = _QuickWords(words: shownWords, onWordTap: onWordTap);
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: SoftCard(
            padding: EdgeInsets.all(wide ? 26 : 20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFFFF9F0)],
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: left),
                      const SizedBox(width: 26),
                      Expanded(flex: 6, child: right),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      left,
                      const SizedBox(height: 20),
                      right,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.wordCount,
    required this.recentQueries,
    required this.onQueryTap,
  });

  final int wordCount;
  final List<String> recentQueries;
  final ValueChanged<String> onQueryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: const BoxDecoration(
                color: AppColors.sun,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x66FFD166), blurRadius: 12)],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'MERHABA!',
              style: AppType.label(12, color: AppColors.inkSoft, letterSpacing: 2),
            ),
          ],
        ),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Hadi bir ',
                style: AppType.display(34, color: AppColors.ink, height: 1),
              ),
              TextSpan(
                text: 'kelime',
                style: AppType.display(34, color: AppColors.coral, height: 1),
              ),
              TextSpan(
                text: ' keşfedelim.',
                style: AppType.display(34, color: AppColors.ink, height: 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'İngilizce ya da Türkçe yaz, anlamını hemen bul. Mikrofonla söylemen de yeterli.',
          style: AppType.body(14, color: AppColors.inkSoft, height: 1.35, weight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _InfoPill(
              icon: Icons.menu_book_rounded,
              text: '${TurkishText.formatNumber(wordCount)} kelime',
              color: AppColors.mint,
            ),
            const _InfoPill(
              icon: Icons.wifi_off_rounded,
              text: 'Çevrimdışı',
              color: AppColors.sky,
            ),
            const _InfoPill(
              icon: Icons.volume_up_rounded,
              text: 'Sesli okuma',
              color: AppColors.lilac,
            ),
          ],
        ),
        if (recentQueries.isNotEmpty) ...[
          const SizedBox(height: 18),
          const SectionLabel('SON ARAMALAR', color: AppColors.inkFaint),
          const SizedBox(height: 8),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final query in recentQueries.take(6))
                _RecentChip(query: query, onTap: () => onQueryTap(query)),
            ],
          ),
        ],
      ],
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color == AppColors.mint ? AppColors.mintDeep : color),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppType.body(
              11,
              color: color == AppColors.mint ? AppColors.mintDeep : AppColors.inkSoft,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({required this.query, required this.onTap});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: const Color(0xFFEDE4D6)),
          boxShadow: const [
            BoxShadow(color: Color(0x0A24304A), blurRadius: 5, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history_rounded, size: 13, color: AppColors.inkFaint),
            const SizedBox(width: 5),
            Text(
              query,
              style: AppType.body(12, color: AppColors.inkSoft, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickWords extends StatelessWidget {
  const _QuickWords({required this.words, required this.onWordTap});

  final List<Word> words;
  final ValueChanged<Word> onWordTap;

  static const colors = [
    (Color(0xFFFFE39A), Color(0xFFE8B94D)),
    (Color(0xFFFFC9DF), Color(0xFFEE9AB8)),
    (Color(0xFFB8F1DA), Color(0xFF77D2B7)),
    (Color(0xFFC5E0FF), Color(0xFF82B5EF)),
    (Color(0xFFDED2FF), Color(0xFFAA94EF)),
    (Color(0xFFFFC9A9), Color(0xFFE39A70)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SectionLabel('HIZLI KELİMELER', color: AppColors.coral),
        const SizedBox(height: 10),
        Wrap(
          spacing: 9,
          runSpacing: 12,
          children: [
            for (var i = 0; i < words.length; i++)
              ToyButton(
                onPressed: () => onWordTap(words[i]),
                width: 156,
                height: 46,
                borderRadius: 14,
                color: colors[i % colors.length].$1,
                baseColor: colors[i % colors.length].$2,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                semanticLabel: '${words[i].english}, ${words[i].primaryTurkish}',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      words[i].displayEnglish,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.display(15, color: AppColors.ink, height: 1.05),
                    ),
                    Text(
                      words[i].shortTurkish,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        10,
                        color: AppColors.inkSoft,
                        weight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
