import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/tts_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/turkish_text.dart';
import '../../core/widgets/soft_card.dart';
import '../../core/widgets/speaking_bars.dart';
import '../../core/widgets/toy_button.dart';
import '../../data/models/word.dart';
import '../../state/dictionary_controller.dart';
import '../../state/settings_controller.dart';
import '../home/widgets/word_result_card.dart' show posColor;

class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({super.key, required this.word});

  final Word word;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  TtsController? _tts;

  Word get word => widget.word;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tts ??= context.read<TtsController>();
  }

  @override
  void dispose() {
    _tts?.stop();
    super.dispose();
  }

  Future<void> _speak({
    required String text,
    required String language,
    required String key,
    bool slow = false,
  }) async {
    final tts = context.read<TtsController>();
    final ok = await tts.speak(
      text: text,
      language: language,
      key: key,
      slow: slow,
    );
    if (!ok && mounted) {
      final detail = tts.lastError?.trim();
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              detail != null && detail.isNotEmpty
                  ? 'Seslendirme başlatılamadı. Cihazın konuşma motorunu kontrol et.'
                  : 'Seslendirme başlatılamadı.',
            ),
          ),
        );
    }
  }

  Future<void> _toggleFavorite() async {
    final added = await context.read<DictionaryController>().toggleFavorite(word);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1400),
          content: Text(
            added ? 'Favorilere eklendi.' : 'Favorilerden çıkarıldı.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final tts = context.watch<TtsController>();
    final dictionary = context.watch<DictionaryController>();
    final favorite = dictionary.isFavorite(word.id);
    final wide = MediaQuery.sizeOf(context).width > 1000;

    final hero = _HeroCard(word: word);
    final meanings = _MeaningCard(word: word);
    final reading = _PronunciationCard(word: word);
    final audio = _AudioPanel(
      word: word,
      accent: settings.accent,
      speakingKey: tts.speakingKey,
      onAccent: settings.setAccent,
      onEnglish: () => _speak(
        text: word.english,
        language: settings.accent.ttsLanguage,
        key: 'word-en',
      ),
      onTurkish: () => _speak(
        text: word.primaryTurkish,
        language: 'tr-TR',
        key: 'word-tr',
      ),
      onSlow: () => _speak(
        text: word.english,
        language: settings.accent.ttsLanguage,
        key: 'word-slow',
        slow: true,
      ),
    );
    final hasExample = word.exampleEn.trim().isNotEmpty && word.exampleTr.trim().isNotEmpty;
    final example = hasExample
        ? _ExampleCard(
            word: word,
            speakingKey: tts.speakingKey,
            onEnglish: () => _speak(
              text: word.exampleEn,
              language: settings.accent.ttsLanguage,
              key: 'example-en',
            ),
            onTurkish: () => _speak(
              text: word.exampleTr,
              language: 'tr-TR',
              key: 'example-tr',
            ),
          )
        : null;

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
              _TopBar(
                favorite: favorite,
                onFavorite: _toggleFavorite,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: Column(
                                    children: [
                                      hero,
                                      const SizedBox(height: 18),
                                      meanings,
                                      const SizedBox(height: 18),
                                      reading,
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    children: [
                                      audio,
                                      if (example != null) ...[
                                        const SizedBox(height: 18),
                                        example,
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                hero,
                                const SizedBox(height: 16),
                                meanings,
                                const SizedBox(height: 16),
                                reading,
                                const SizedBox(height: 16),
                                audio,
                                if (example != null) ...[
                                  const SizedBox(height: 16),
                                  example,
                                ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.favorite, required this.onFavorite});

  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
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
            'KELİME KARTI',
            style: AppType.label(12, color: AppColors.inkSoft, letterSpacing: 2.2),
          ),
          const Spacer(),
          ToyButton(
            onPressed: onFavorite,
            width: 52,
            height: 48,
            borderRadius: 16,
            color: favorite ? AppColors.pink : AppColors.surface,
            baseColor: favorite ? AppColors.pinkDeep : const Color(0xFFE2D9CB),
            padding: EdgeInsets.zero,
            semanticLabel: favorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
            child: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? Colors.white : AppColors.pinkDeep,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final color = posColor(word.pos);
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 26),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF34405F), AppColors.navyDeep],
      ),
      border: false,
      shadows: const [
        BoxShadow(color: Color(0x3324304A), blurRadius: 30, offset: Offset(0, 16)),
      ],
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: -26,
            child: Text(
              word.english.isEmpty ? 'Aa' : word.english[0].toUpperCase(),
              style: AppType.display(
                140,
                color: Colors.white.withOpacity(.045),
                height: 1,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TinyBadge(
                    word.posLabelEn,
                    color: color,
                    textColor: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  TinyBadge(
                    word.posLabelTr,
                    color: Colors.white.withOpacity(.14),
                    textColor: Colors.white.withOpacity(.88),
                  ),
                  const Spacer(),
                  Text(
                    'İNGİLİZCE',
                    style: AppType.label(
                      10,
                      color: Colors.white.withOpacity(.45),
                      letterSpacing: 1.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    word.displayEnglish,
                    maxLines: 1,
                    style: AppType.display(
                      108,
                      color: Colors.white,
                      weight: FontWeight.w800,
                      height: .88,
                      letterSpacing: .5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 5,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      word.ipa,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        21,
                        color: const Color(0xFFCBE8DE),
                        weight: FontWeight.w700,
                        letterSpacing: .3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    word.reading,
                    style: AppType.display(
                      20,
                      color: AppColors.sun,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MeaningCard extends StatelessWidget {
  const _MeaningCard({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final meanings = word.meanings;
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionLabel('TÜRKÇESİ', icon: Icons.translate_rounded),
              const Spacer(),
              if (word.posAll.length > 1)
                Text(
                  word.posAll
                      .take(3)
                      .map((p) => partOfSpeechLabelTr(p))
                      .join(' · '),
                  style: AppType.label(9, color: AppColors.inkFaint, letterSpacing: 1),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (meanings.length == 1)
            Text(
              TurkishText.capitalize(meanings.first.turkish),
              style: AppType.display(44, color: AppColors.ink, height: 1.05),
            )
          else
            for (var i = 0; i < meanings.length; i++) ...[
              if (i > 0) const Divider(height: 18, color: Color(0xFFF0EADF)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: _meaningColor(i).withOpacity(.16),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: AppType.body(
                          12,
                          color: _meaningColor(i),
                          weight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TurkishText.capitalize(meanings[i].turkish),
                          style: AppType.display(
                            i == 0 ? 34 : 28,
                            color: AppColors.ink,
                            height: 1.08,
                          ),
                        ),
                        if (meanings[i].pos != word.pos)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              partOfSpeechLabelTr(meanings[i].pos),
                              style: AppType.label(
                                9,
                                color: _meaningColor(i),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Color _meaningColor(int index) {
    const colors = [AppColors.coral, AppColors.mint, AppColors.sky, AppColors.lilac];
    return colors[index % colors.length];
  }
}

class _PronunciationCard extends StatelessWidget {
  const _PronunciationCard({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFBF2), Color(0xFFFFF2D8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(
            'TÜRKÇE OKUNUŞU',
            icon: Icons.record_voice_over_rounded,
            color: AppColors.orange,
          ),
          const SizedBox(height: 8),
          Text(
            TurkishText.capitalize(word.reading),
            style: AppType.display(44, color: AppColors.coralDeep, height: 1),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'IPA',
                style: AppType.label(9, color: AppColors.inkFaint, letterSpacing: 1.4),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  word.ipa,
                  style: AppType.body(
                    18,
                    color: AppColors.inkSoft,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Yaklaşık okunuş, kelimeyi çocukların rahatça söyleyebilmesi için hazırlandı.',
            style: AppType.body(11, color: AppColors.inkFaint, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _AudioPanel extends StatelessWidget {
  const _AudioPanel({
    required this.word,
    required this.accent,
    required this.speakingKey,
    required this.onAccent,
    required this.onEnglish,
    required this.onTurkish,
    required this.onSlow,
  });

  final Word word;
  final EnglishAccent accent;
  final String? speakingKey;
  final ValueChanged<EnglishAccent> onAccent;
  final VoidCallback onEnglish;
  final VoidCallback onTurkish;
  final VoidCallback onSlow;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SectionLabel('DİNLE', icon: Icons.volume_up_rounded, color: AppColors.coral),
              const Spacer(),
              _AccentToggle(accent: accent, onChanged: onAccent),
            ],
          ),
          const SizedBox(height: 14),
          _AudioButton(
            color: AppColors.coralDeep,
            base: const Color(0xFFB63F28),
            icon: Icons.volume_up_rounded,
            title: 'İngilizce Dinle',
            subtitle: accent == EnglishAccent.american ? 'Amerikan aksanı' : 'İngiliz aksanı',
            active: speakingKey == 'word-en',
            onTap: onEnglish,
          ),
          const SizedBox(height: 10),
          _AudioButton(
            color: AppColors.mintDeep,
            base: const Color(0xFF0E7B67),
            icon: Icons.translate_rounded,
            title: 'Türkçe Dinle',
            subtitle: 'Türkçe anlamı',
            active: speakingKey == 'word-tr',
            onTap: onTurkish,
          ),
          const SizedBox(height: 10),
          _AudioButton(
            color: AppColors.lilacDeep,
            base: const Color(0xFF4C3CA8),
            icon: Icons.slow_motion_video_rounded,
            title: 'Yavaş Dinle',
            subtitle: 'Daha yavaş telaffuz',
            active: speakingKey == 'word-slow',
            onTap: onSlow,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, size: 13, color: AppColors.inkFaint),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Seslendirme cihazın kendi metin-konuşma motoruyla yapılır.',
                  style: AppType.body(10.5, color: AppColors.inkFaint, height: 1.25),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AudioButton extends StatelessWidget {
  const _AudioButton({
    required this.color,
    required this.base,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.onTap,
  });

  final Color color;
  final Color base;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ToyButton(
      onPressed: onTap,
      height: 64,
      color: color,
      baseColor: base,
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      semanticLabel: title,
      child: Row(
        children: [
          SizedBox(
            width: 38,
            height: 38,
            child: active
                ? const Center(child: SpeakingBars(height: 22))
                : Icon(icon, color: Colors.white, size: 27),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppType.display(20, color: Colors.white, height: 1),
                ),
                Text(
                  subtitle,
                  style: AppType.body(
                    11,
                    color: Colors.white.withOpacity(.82),
                    weight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.play_arrow_rounded, color: Colors.white.withOpacity(.85), size: 25),
        ],
      ),
    );
  }
}

class _AccentToggle extends StatelessWidget {
  const _AccentToggle({required this.accent, required this.onChanged});

  final EnglishAccent accent;
  final ValueChanged<EnglishAccent> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F1E8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('US', EnglishAccent.american),
          _segment('UK', EnglishAccent.british),
        ],
      ),
    );
  }

  Widget _segment(String label, EnglishAccent value) {
    final selected = accent == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: selected
              ? const [
                  BoxShadow(color: Color(0x1424304A), blurRadius: 8, offset: Offset(0, 3)),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppType.label(
            10,
            color: selected ? AppColors.coralDeep : AppColors.inkFaint,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({
    required this.word,
    required this.speakingKey,
    required this.onEnglish,
    required this.onTurkish,
  });

  final Word word;
  final String? speakingKey;
  final VoidCallback onEnglish;
  final VoidCallback onTurkish;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF8FBFF), Color(0xFFEFF6FF)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(
            'ÖRNEK CÜMLE',
            icon: Icons.format_quote_rounded,
            color: AppColors.skyDeep,
          ),
          const SizedBox(height: 10),
          Text(
            word.exampleEn,
            style: AppType.display(28, color: AppColors.ink, height: 1.15),
          ),
          const SizedBox(height: 8),
          Text(
            word.exampleTr,
            style: AppType.body(
              19,
              color: AppColors.inkSoft,
              height: 1.32,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniSpeaker(
                active: speakingKey == 'example-en',
                label: 'Cümleyi İngilizce dinle',
                onTap: onEnglish,
              ),
              const SizedBox(width: 9),
              _MiniSpeaker(
                active: speakingKey == 'example-tr',
                label: 'Cümleyi Türkçe dinle',
                onTap: onTurkish,
                color: AppColors.mint,
                base: AppColors.mintDeep,
              ),
              const Spacer(),
              Text(
                word.exampleSource == 'Tatoeba' ? 'Tatoeba' : 'Özgün örnek',
                style: AppType.body(9.5, color: AppColors.inkFaint, weight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSpeaker extends StatelessWidget {
  const _MiniSpeaker({
    required this.active,
    required this.label,
    required this.onTap,
    this.color = AppColors.sky,
    this.base = AppColors.skyDeep,
  });

  final bool active;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color base;

  @override
  Widget build(BuildContext context) {
    return ToyButton(
      onPressed: onTap,
      width: 48,
      height: 44,
      borderRadius: 14,
      color: color,
      baseColor: base,
      padding: EdgeInsets.zero,
      semanticLabel: label,
      child: active
          ? const Center(child: SpeakingBars(height: 18))
          : const Icon(Icons.volume_up_rounded, color: Colors.white, size: 23),
    );
  }
}
