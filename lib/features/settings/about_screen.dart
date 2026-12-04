import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/toy_button.dart';
import '../../state/dictionary_controller.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dictionary = context.watch<DictionaryController>();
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: Row(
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
                      'HAKKINDA & KAYNAKLAR',
                      style: AppType.label(12, color: AppColors.inkSoft, letterSpacing: 1.7),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SoftCard(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF34405F), AppColors.navyDeep],
                            ),
                            border: false,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [Color(0xFFFFB08C), AppColors.coral],
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'K',
                                          style: AppType.display(28, color: Colors.white, height: 1),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Kelime Dünyası',
                                          style: AppType.display(27, color: Colors.white, height: 1),
                                        ),
                                        Text(
                                          'Sürüm 1.1.0 · Çevrimdışı sözlük',
                                          style: AppType.body(
                                            11,
                                            color: Colors.white.withOpacity(.65),
                                            weight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Çocuklar için tasarlanmış, 3D klavyeli, sesli bir İngilizce-Türkçe sözlük. Reklam yok, hesap yok, kişisel veri yok.',
                                  style: AppType.body(
                                    17,
                                    color: Colors.white.withOpacity(.9),
                                    height: 1.35,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    _Stat(
                                      value: '${dictionary.wordCount}',
                                      label: 'kelime',
                                      color: AppColors.sun,
                                    ),
                                    const SizedBox(width: 24),
                                    _Stat(
                                      value: '${dictionary.meaningCount}',
                                      label: 'anlam',
                                      color: AppColors.mint,
                                    ),
                                    const SizedBox(width: 24),
                                    const _Stat(
                                      value: '3D',
                                      label: 'özel klavye',
                                      color: AppColors.pink,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _Section(
                            title: 'Gizlilik',
                            icon: Icons.shield_outlined,
                            color: AppColors.mintDeep,
                            children: const [
                              _Bullet('Reklam, hesap ve kişisel veri toplama yok.'),
                              _Bullet('Mikrofon yalnızca mikrofon düğmesine bastığında açılır.'),
                              _Bullet('Ses kayıtları oluşturulmaz ve saklanmaz.'),
                              _Bullet('Sözlük, favoriler ve geçmiş yalnızca cihazında tutulur.'),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _Section(
                            title: 'Sesli arama',
                            icon: Icons.mic_none_rounded,
                            color: AppColors.coral,
                            children: const [
                              _Bullet('Sesli arama, cihazın konuşma tanıma servisini kullanır.'),
                              _Bullet('Bazı cihazlarda çevrimdışı, bazılarında internet bağlantısı gerekebilir.'),
                              _Bullet('Türkçe, İngilizce ve Türkçe okunuşla arama desteklenir.'),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _Section(
                            title: 'Kaynaklar ve lisanslar',
                            icon: Icons.library_books_outlined,
                            color: AppColors.skyDeep,
                            children: const [
                              _Bullet('Kelime seçimi: New General Service List 1.2 (CC BY-SA 4.0).'),
                              _Bullet('Türkçe karşılıklar ve IPA: English Wiktionary / EnglishPractice derlemesi (MIT depo; veri CC BY-SA 4.0).'),
                              _Bullet('Genişletilmiş kelime listesi: azer/english-turkish-dictionary-db (200.000+ İngilizce-Türkçe eşleşme).'),
                              _Bullet('IPA tamamlama: Carnegie Mellon University Pronouncing Dictionary (BSD benzeri lisans).'),
                              _Bullet('Örnek cümleler: Tatoeba Projesi (CC BY 2.0 FR) ve bu proje için yazılmış özgün cümleler.'),
                              _Bullet('Yazı tipleri: Baloo 2 ve Nunito (SIL Open Font License 1.1).'),
                            ],
                          ),
                          const SizedBox(height: 18),
                          ToyButton(
                            onPressed: () {
                              showLicensePage(
                                context: context,
                                applicationName: 'Kelime Dünyası',
                                applicationVersion: '1.1.0',
                                applicationLegalese:
                                    'Kelime Dünyası · Çocuklar için İngilizce-Türkçe sözlük',
                              );
                            },
                            height: 54,
                            color: AppColors.surface,
                            baseColor: const Color(0xFFE2D9CB),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                const Icon(Icons.description_outlined, color: AppColors.inkSoft, size: 21),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    'Açık kaynak lisanslarını görüntüle',
                                    style: AppType.body(14, weight: FontWeight.w800),
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.inkFaint),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: Text(
                              'Sevgiyle ve çocuklar için yapıldı.',
                              style: AppType.display(17, color: AppColors.inkFaint),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppType.display(28, color: color, height: 1)),
        Text(
          label,
          style: AppType.body(
            10,
            color: Colors.white.withOpacity(.55),
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: AppType.display(20, height: 1)),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 7),
            decoration: BoxDecoration(
              color: AppColors.coral.withOpacity(.7),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: AppType.body(
                13,
                color: AppColors.inkSoft,
                height: 1.35,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
