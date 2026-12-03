import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/toy_button.dart';
import '../../state/dictionary_controller.dart';
import '../../state/settings_controller.dart';
import 'about_screen.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final dictionary = context.watch<DictionaryController>();
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SafeArea(
      top: false,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Container(
            margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Color(0x3324304A), blurRadius: 40, offset: Offset(0, -10)),
              ],
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D1C4),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.sky.withOpacity(.13),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.tune_rounded, color: AppColors.skyDeep),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Ayarlar', style: AppType.display(27, height: 1)),
                            Text(
                              'Klavyeyi ve sesleri kendine göre ayarla.',
                              style: AppType.body(12, color: AppColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                      ToyButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        width: 44,
                        height: 42,
                        borderRadius: 14,
                        color: AppColors.surface,
                        baseColor: const Color(0xFFE2D9CB),
                        padding: EdgeInsets.zero,
                        semanticLabel: 'Kapat',
                        child: const Icon(Icons.close_rounded, color: AppColors.inkSoft, size: 21),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _SettingBlock(
                    icon: Icons.keyboard_alt_outlined,
                    iconColor: AppColors.coral,
                    title: 'Klavye dili',
                    subtitle: 'Türkçe Q veya English QWERTY',
                    trailing: _Choice(
                      options: const ['TR', 'EN'],
                      selectedIndex: settings.language.isTurkish ? 0 : 1,
                      onChanged: (index) => settings.setLanguage(
                        index == 0 ? KeyboardLanguage.turkish : KeyboardLanguage.english,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SettingBlock(
                    icon: Icons.record_voice_over_rounded,
                    iconColor: AppColors.mintDeep,
                    title: 'İngilizce aksan',
                    subtitle: 'Seslendirmede kullanılacak aksan',
                    trailing: _Choice(
                      options: const ['US', 'UK'],
                      selectedIndex: settings.accent == EnglishAccent.american ? 0 : 1,
                      onChanged: (index) => settings.setAccent(
                        index == 0 ? EnglishAccent.american : EnglishAccent.british,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SwitchBlock(
                    icon: Icons.volume_up_rounded,
                    iconColor: AppColors.lilac,
                    title: 'Tuş sesi',
                    subtitle: 'Her tuşa basışta hafif bir tık sesi',
                    value: settings.keySound,
                    onChanged: settings.setKeySound,
                  ),
                  const SizedBox(height: 10),
                  _SwitchBlock(
                    icon: Icons.vibration_rounded,
                    iconColor: AppColors.pinkDeep,
                    title: 'Dokunsal geri bildirim',
                    subtitle: 'Tuşlarda hafif bir titreşim',
                    value: settings.haptics,
                    onChanged: settings.setHaptics,
                  ),
                  const SizedBox(height: 16),
                  SoftCard(
                    padding: const EdgeInsets.all(16),
                    color: const Color(0xFFFFF6E4),
                    shadows: const [],
                    border: false,
                    child: Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, color: AppColors.orange, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${dictionary.wordCount} kelime · ${dictionary.meaningCount} anlam · tamamen çevrimdışı',
                            style: AppType.body(
                              12,
                              color: AppColors.inkSoft,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ToyButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                      );
                    },
                    height: 56,
                    color: AppColors.skyDeep,
                    baseColor: const Color(0xFF2069AD),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: Colors.white, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Gizlilik, kaynaklar ve hakkında',
                            style: AppType.display(18, color: Colors.white, height: 1),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      shadows: AppShadows.soft,
      child: Row(
        children: [
          _IconBox(icon: icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.body(15, weight: FontWeight.w800)),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: AppType.body(11.5, color: AppColors.inkSoft, height: 1.25),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}

class _SwitchBlock extends StatelessWidget {
  const _SwitchBlock({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      shadows: AppShadows.soft,
      child: Row(
        children: [
          _IconBox(icon: icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.body(15, weight: FontWeight.w800)),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  style: AppType.body(11.5, color: AppColors.inkSoft, height: 1.25),
                ),
              ],
            ),
          ),
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: color.withOpacity(.13),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EFE7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: selectedIndex == i ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: selectedIndex == i
                      ? const [
                          BoxShadow(color: Color(0x1424304A), blurRadius: 7, offset: Offset(0, 2)),
                        ]
                      : null,
                ),
                child: Text(
                  options[i],
                  style: AppType.label(
                    10.5,
                    color: selectedIndex == i ? AppColors.ink : AppColors.inkFaint,
                    letterSpacing: .8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
