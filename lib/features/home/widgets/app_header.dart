import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/toy_button.dart';
import '../../../state/settings_controller.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.language,
    required this.favoriteCount,
    required this.onLanguageChanged,
    required this.onMicrophone,
    required this.onFavorites,
    required this.onHistory,
    required this.onSettings,
    this.compact = false,
    this.markOnly = false,
  });

  final KeyboardLanguage language;
  final int favoriteCount;
  final ValueChanged<KeyboardLanguage> onLanguageChanged;
  final VoidCallback onMicrophone;
  final VoidCallback onFavorites;
  final VoidCallback onHistory;
  final VoidCallback onSettings;
  final bool compact;
  final bool markOnly;

  @override
  Widget build(BuildContext context) {
    final titleSize = compact ? 22.0 : 28.0;
    final buttonHeight = compact ? 46.0 : 52.0;
    return Row(
      children: [
        _Logo(titleSize: titleSize, compact: compact, markOnly: markOnly),
        const Spacer(),
        _LanguageToggle(
          language: language,
          onChanged: onLanguageChanged,
          compact: compact,
        ),
        SizedBox(width: compact ? 8 : 12),
        _RoundAction(
          icon: Icons.mic_rounded,
          label: 'Mikrofonla ara',
          color: AppColors.coral,
          baseColor: AppColors.coralDeep,
          iconColor: Colors.white,
          height: buttonHeight,
          onTap: onMicrophone,
          compact: compact,
        ),
        SizedBox(width: compact ? 7 : 10),
        _RoundAction(
          icon: Icons.favorite_rounded,
          label: 'Favoriler',
          color: AppColors.surface,
          baseColor: const Color(0xFFE2D9CB),
          iconColor: AppColors.pinkDeep,
          height: buttonHeight,
          onTap: onFavorites,
          compact: compact,
          badge: favoriteCount > 0 ? favoriteCount : null,
        ),
        SizedBox(width: compact ? 7 : 10),
        _RoundAction(
          icon: Icons.history_rounded,
          label: 'Arama geçmişi',
          color: AppColors.surface,
          baseColor: const Color(0xFFE2D9CB),
          iconColor: AppColors.skyDeep,
          height: buttonHeight,
          onTap: onHistory,
          compact: compact,
        ),
        SizedBox(width: compact ? 7 : 10),
        _RoundAction(
          icon: Icons.settings_rounded,
          label: 'Ayarlar',
          color: AppColors.surface,
          baseColor: const Color(0xFFE2D9CB),
          iconColor: AppColors.inkSoft,
          height: buttonHeight,
          onTap: onSettings,
          compact: compact,
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({
    required this.titleSize,
    required this.compact,
    required this.markOnly,
  });

  final double titleSize;
  final bool compact;
  final bool markOnly;

  @override
  Widget build(BuildContext context) {
    final mark = markOnly ? 38.0 : (compact ? 42.0 : 50.0);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: mark,
          height: mark,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFB08C), AppColors.coral],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(.6), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.coralDeep.withOpacity(.22),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'K',
              style: AppType.display(
                mark * .58,
                color: Colors.white,
                weight: FontWeight.w800,
                height: .9,
              ),
            ),
          ),
        ),
        if (!markOnly) ...[
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'KELİME ',
                      style: AppType.display(
                        titleSize,
                        color: AppColors.ink,
                        weight: FontWeight.w800,
                        height: .95,
                      ),
                    ),
                    TextSpan(
                      text: 'DÜNYASI',
                      style: AppType.display(
                        titleSize,
                        color: AppColors.coral,
                        weight: FontWeight.w800,
                        height: .95,
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'İngilizce • Türkçe · Çocuklar için',
                    style: AppType.body(
                      12,
                      color: AppColors.inkSoft,
                      weight: FontWeight.w700,
                      letterSpacing: .2,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({
    required this.language,
    required this.onChanged,
    required this.compact,
  });

  final KeyboardLanguage language;
  final ValueChanged<KeyboardLanguage> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 46.0 : 52.0;
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 1.2),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('TR', KeyboardLanguage.turkish, height - 8),
          _segment('EN', KeyboardLanguage.english, height - 8),
        ],
      ),
    );
  }

  Widget _segment(String label, KeyboardLanguage value, double height) {
    final active = language == value;
    return Semantics(
      button: true,
      selected: active,
      label: value.isTurkish ? 'Türkçe klavye' : 'İngilizce klavye',
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: compact ? 42 : 48,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF7FE5D0), AppColors.mint],
                  )
                : null,
            borderRadius: BorderRadius.circular(13),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.mintDeep.withOpacity(.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppType.display(
                compact ? 16 : 18,
                color: active ? Colors.white : AppColors.inkFaint,
                weight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.baseColor,
    required this.iconColor,
    required this.height,
    required this.onTap,
    required this.compact,
    this.badge,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color baseColor;
  final Color iconColor;
  final double height;
  final VoidCallback onTap;
  final bool compact;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    return ToyButton(
      width: height + 4,
      height: height,
      borderRadius: 18,
      color: color,
      baseColor: baseColor,
      padding: EdgeInsets.zero,
      onPressed: onTap,
      semanticLabel: label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(icon, color: iconColor, size: compact ? 23 : 26),
          if (badge != null)
            Positioned(
              right: -10,
              top: -9,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                padding: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    badge! > 99 ? '99+' : '$badge',
                    style: AppType.body(
                      10,
                      color: Colors.white,
                      weight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
