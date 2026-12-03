import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/turkish_text.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/toy_button.dart';
import '../../state/dictionary_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _clear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text('Geçmişi temizle', style: AppType.display(24)),
        content: Text(
          'Son aramaların silinsin mi?',
          style: AppType.body(16, color: AppColors.inkSoft),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Vazgeç', style: AppType.body(14, weight: FontWeight.w800)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Temizle',
              style: AppType.body(
                14,
                color: AppColors.coralDeep,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<DictionaryController>().clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dictionary = context.watch<DictionaryController>();
    final history = dictionary.history;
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
                      'ARAMA GEÇMİŞİ',
                      style: AppType.label(13, color: AppColors.inkSoft, letterSpacing: 2),
                    ),
                    const SizedBox(width: 9),
                    TinyBadge(
                      '${history.length}',
                      color: AppColors.sky.withOpacity(.16),
                      textColor: AppColors.skyDeep,
                    ),
                    const Spacer(),
                    if (history.isNotEmpty)
                      ToyButton(
                        onPressed: () => _clear(context),
                        width: 132,
                        height: 44,
                        color: AppColors.surface,
                        baseColor: const Color(0xFFE2D9CB),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.coralDeep),
                            const SizedBox(width: 6),
                            Text(
                              'TEMİZLE',
                              style: AppType.label(10, color: AppColors.coralDeep, letterSpacing: .8),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Son aramalar',
                  style: AppType.display(34, color: AppColors.ink, height: 1),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kaldığın yerden devam etmek için bir aramaya dokun.',
                  style: AppType.body(14, color: AppColors.inkSoft, weight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: history.isEmpty
                      ? const _EmptyHistory()
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: history.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 9),
                          itemBuilder: (context, index) {
                            final entry = history[index];
                            return ToyButton(
                              onPressed: () => Navigator.pop(context, entry.query),
                              height: 62,
                              borderRadius: 18,
                              color: AppColors.surface,
                              baseColor: const Color(0xFFE3DACD),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              semanticLabel: '${entry.query} aramasını aç',
                              child: Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.sky.withOpacity(.13),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.history_rounded, color: AppColors.skyDeep, size: 21),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      TurkishText.capitalize(entry.query),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppType.display(21, color: AppColors.ink, height: 1),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    TurkishText.relativeTime(entry.createdAt),
                                    style: AppType.body(
                                      10.5,
                                      color: AppColors.inkFaint,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.chevron_right_rounded, color: AppColors.inkFaint, size: 20),
                                ],
                              ),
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

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SoftCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.sky.withOpacity(.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history_rounded, color: AppColors.skyDeep, size: 42),
            ),
            const SizedBox(height: 16),
            Text('Henüz arama yok', style: AppType.display(27)),
            const SizedBox(height: 6),
            Text(
              'Bir kelime ara; son aramaların burada görünsün.',
              textAlign: TextAlign.center,
              style: AppType.body(14, color: AppColors.inkSoft, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}
