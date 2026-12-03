import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/toy_button.dart';
import '../../../data/models/word.dart';

Color posColor(String pos) {
  switch (pos) {
    case 'noun':
      return AppColors.sky;
    case 'verb':
      return AppColors.coral;
    case 'adjective':
      return AppColors.mint;
    case 'adverb':
      return AppColors.lilac;
    case 'pronoun':
      return AppColors.orange;
    case 'preposition':
      return AppColors.pink;
    case 'conjunction':
      return AppColors.skyDeep;
    case 'number':
      return AppColors.mintDeep;
    default:
      return AppColors.inkSoft;
  }
}

class WordResultCard extends StatelessWidget {
  const WordResultCard({
    super.key,
    required this.word,
    required this.onTap,
  });

  final Word word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = posColor(word.pos);
    final letter = word.english.isEmpty ? '?' : word.english[0].toUpperCase();
    return ToyButton(
      onPressed: onTap,
      height: 90,
      borderRadius: 20,
      color: AppColors.surface,
      baseColor: const Color(0xFFE3DACD),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      semanticLabel: '${word.english}, ${word.primaryTurkish}',
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(color, Colors.white, .42)!, color],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(.18),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                letter,
                style: AppType.display(25, color: Colors.white, height: .9),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word.displayEnglish,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.display(25, height: .95),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        word.posLabelTr,
                        style: AppType.label(8, color: color, letterSpacing: .8),
                      ),
                    ),
                  ],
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
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    const Icon(Icons.record_voice_over_rounded, size: 12, color: AppColors.inkFaint),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        word.reading,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(
                          11,
                          color: AppColors.inkFaint,
                          weight: FontWeight.w700,
                          height: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        word.ipa,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(
                          10,
                          color: AppColors.inkFaint,
                          weight: FontWeight.w600,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkFaint, size: 24),
        ],
      ),
    );
  }
}
