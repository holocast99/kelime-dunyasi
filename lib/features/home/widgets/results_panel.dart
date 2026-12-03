import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/turkish_text.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/toy_button.dart';
import '../../../data/models/word.dart';
import 'word_result_card.dart';

class ResultsPanel extends StatelessWidget {
  const ResultsPanel({
    super.key,
    required this.query,
    required this.results,
    required this.submitted,
    required this.onOpen,
    required this.onMicrophone,
    required this.onClear,
  });

  final String query;
  final List<Word> results;
  final bool submitted;
  final ValueChanged<Word> onOpen;
  final VoidCallback onMicrophone;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return _EmptyResults(
        query: query,
        submitted: submitted,
        onMicrophone: onMicrophone,
        onClear: onClear,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth > 900;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
              child: Row(
                children: [
                  SectionLabel(
                    submitted ? 'ARAMA SONUÇLARI' : 'ÖNERİLER',
                    color: submitted ? AppColors.coral : AppColors.skyDeep,
                    icon: submitted ? Icons.search_rounded : Icons.auto_awesome_rounded,
                  ),
                  const SizedBox(width: 10),
                  TinyBadge(
                    '${results.length}',
                    color: submitted
                        ? AppColors.coral.withOpacity(.14)
                        : AppColors.sky.withOpacity(.14),
                    textColor: submitted ? AppColors.coralDeep : AppColors.skyDeep,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  ),
                  const Spacer(),
                  if (!submitted)
                    Text(
                      'Ara’ya basarak tümünü gör',
                      style: AppType.body(11, color: AppColors.inkFaint, weight: FontWeight.w700),
                    ),
                ],
              ),
            ),
            Expanded(
              child: twoColumns && results.length == 1
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: WordResultCard(
                          word: results.first,
                          onTap: () => onOpen(results.first),
                        ),
                      ),
                    )
                  : twoColumns
                      ? GridView.builder(
                          padding: const EdgeInsets.only(bottom: 10),
                          itemCount: results.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 8,
                            mainAxisExtent: 102,
                          ),
                          itemBuilder: (context, index) => WordResultCard(
                            word: results[index],
                            onTap: () => onOpen(results[index]),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 10),
                          itemCount: results.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) => WordResultCard(
                            word: results[index],
                            onTap: () => onOpen(results[index]),
                          ),
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.query,
    required this.submitted,
    required this.onMicrophone,
    required this.onClear,
  });

  final String query;
  final bool submitted;
  final VoidCallback onMicrophone;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final title = submitted ? 'Bulamadım' : 'Henüz eşleşme yok';
    final message = submitted
        ? '“${TurkishText.capitalize(query)}” için bir sonuç bulamadım. İstersen mikrofonla tekrar dene.'
        : '“${TurkishText.capitalize(query)}” için henüz bir sonuç yok. Yazmaya devam edebilir ya da Ara’ya basabilirsin.';
    return SingleChildScrollView(
      child: SoftCard(
        padding: const EdgeInsets.all(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFFFF8ED)],
        ),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(.12),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 38,
                color: AppColors.coral,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppType.display(30, color: AppColors.ink, height: 1)),
                  const SizedBox(height: 5),
                  Text(
                    message,
                    style: AppType.body(14, color: AppColors.inkSoft, height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      ToyButton(
                        onPressed: onMicrophone,
                        width: 178,
                        height: 44,
                        color: AppColors.coral,
                        baseColor: AppColors.coralDeep,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.mic_rounded, size: 20, color: Colors.white),
                            const SizedBox(width: 7),
                            Text(
                              'MİKROFONLA DENE',
                              style: AppType.label(10, color: Colors.white, letterSpacing: .8),
                            ),
                          ],
                        ),
                      ),
                      ToyButton(
                        onPressed: onClear,
                        width: 100,
                        height: 44,
                        color: AppColors.surfaceSoft,
                        baseColor: const Color(0xFFE3DACD),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'TEMİZLE',
                          style: AppType.label(10, color: AppColors.inkSoft, letterSpacing: .8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
