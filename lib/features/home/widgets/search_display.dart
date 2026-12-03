import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/turkish_text.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/toy_button.dart';
import '../../../state/settings_controller.dart';

class SearchDisplay extends StatelessWidget {
  const SearchDisplay({
    super.key,
    required this.query,
    required this.language,
    required this.fontSize,
    required this.onClear,
    required this.onMicrophone,
  });

  final String query;
  final KeyboardLanguage language;
  final double fontSize;
  final VoidCallback onClear;
  final VoidCallback onMicrophone;

  String get _displayQuery =>
      language.isTurkish ? TurkishText.upper(query) : query.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.isNotEmpty;
    return Semantics(
      textField: true,
      label: 'Arama alanı',
      value: query,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, Color(0xFFFFFCF7)],
          ),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: hasQuery ? AppColors.coral.withOpacity(.55) : Colors.white,
            width: hasQuery ? 2 : 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: hasQuery
                  ? AppColors.coral.withOpacity(.16)
                  : const Color(0x1424304A),
              blurRadius: hasQuery ? 28 : 20,
              offset: const Offset(0, 10),
            ),
            const BoxShadow(
              color: Color(0x0A24304A),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            _SearchIconBubble(active: hasQuery),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          hasQuery ? 'ARADIĞIN KELİME' : 'HADİ BİR KELİME ARA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.label(
                            11,
                            color: hasQuery ? AppColors.coral : AppColors.inkFaint,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TinyBadge(
                        language.isTurkish ? 'TR Q' : 'EN Q',
                        color: language.isTurkish
                            ? AppColors.mint.withOpacity(.16)
                            : AppColors.sky.withOpacity(.16),
                        textColor: language.isTurkish
                            ? AppColors.mintDeep
                            : AppColors.skyDeep,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Expanded(
                    child: hasQuery
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _displayQuery,
                                  style: AppType.display(
                                    fontSize,
                                    color: AppColors.ink,
                                    weight: FontWeight.w800,
                                    height: .95,
                                    letterSpacing: .3,
                                  ),
                                ),
                                const _BlinkingCaret(),
                              ],
                            ),
                          )
                        : Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Bir kelime yaz…',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppType.display(
                                    fontSize * .72,
                                    color: AppColors.inkFaint.withOpacity(.65),
                                    weight: FontWeight.w700,
                                    height: .95,
                                  ),
                                ),
                              ),
                              const _BlinkingCaret(),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            if (hasQuery) ...[
              const SizedBox(width: 8),
              ToyButton(
                key: const ValueKey('search-clear'),
                onPressed: onClear,
                width: 52,
                height: 52,
                borderRadius: 16,
                color: AppColors.surfaceSoft,
                baseColor: const Color(0xFFE2D9CB),
                padding: EdgeInsets.zero,
                semanticLabel: 'Aramayı temizle',
                child: const Icon(Icons.close_rounded, color: AppColors.inkSoft, size: 25),
              ),
            ],
            const SizedBox(width: 10),
            ToyButton(
              key: const ValueKey('search-mic'),
              onPressed: onMicrophone,
              width: 62,
              height: 62,
              borderRadius: 20,
              color: AppColors.coral,
              baseColor: AppColors.coralDeep,
              padding: EdgeInsets.zero,
              semanticLabel: 'Mikrofonla ara',
              child: const Icon(Icons.mic_rounded, color: Colors.white, size: 30),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchIconBubble extends StatelessWidget {
  const _SearchIconBubble({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: active
              ? const [Color(0xFFFFB18F), AppColors.coral]
              : const [Color(0xFFFFE4C1), Color(0xFFFFC281)],
        ),
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: (active ? AppColors.coralDeep : AppColors.orange)
                .withOpacity(.22),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(
        Icons.search_rounded,
        color: active ? Colors.white : AppColors.inkSoft,
        size: 30,
      ),
    );
  }
}

class _BlinkingCaret extends StatefulWidget {
  const _BlinkingCaret();

  @override
  State<_BlinkingCaret> createState() => _BlinkingCaretState();
}

class _BlinkingCaretState extends State<_BlinkingCaret>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: .2, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: Container(
        width: 4,
        height: 36,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: AppColors.coral,
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}
