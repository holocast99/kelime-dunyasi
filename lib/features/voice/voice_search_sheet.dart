import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/speech_recognition_service.dart';
import '../../core/services/tts_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/turkish_text.dart';
import '../../core/widgets/toy_button.dart';
import '../../state/settings_controller.dart';

class VoiceSearchSheet extends StatefulWidget {
  const VoiceSearchSheet({super.key, required this.initialLanguage});

  final KeyboardLanguage initialLanguage;

  @override
  State<VoiceSearchSheet> createState() => _VoiceSearchSheetState();
}

class _VoiceSearchSheetState extends State<VoiceSearchSheet>
    with SingleTickerProviderStateMixin {
  final SpeechRecognitionService _speech = SpeechRecognitionService();
  late KeyboardLanguage _language = widget.initialLanguage;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  String _transcript = '';
  String _status = 'Mikrofon hazırlanıyor…';
  bool _starting = false;
  bool _listening = false;
  bool _failed = false;
  bool _submitting = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    context.read<TtsController>().stop();
    _start();
  }

  Future<void> _start() async {
    if (_starting || _submitting) return;
    setState(() {
      _starting = true;
      _failed = false;
      _listening = false;
      _transcript = '';
      _status = 'Mikrofon hazırlanıyor…';
    });
    _speech.onListeningChanged = (listening) {
      if (!mounted) return;
      setState(() {
        _listening = listening;
        if (listening && !_submitting) _status = 'Dinliyorum…';
      });
    };
    _speech.onError = (message) {
      if (!mounted || _submitting) return;
      final friendly = _friendlyError(message);
      setState(() {
        _failed = true;
        _listening = false;
        _status = friendly;
      });
    };
    final available = await _speech.initialize();
    if (!mounted) return;
    if (!available) {
      setState(() {
        _starting = false;
        _failed = true;
        _status =
            'Mikrofon kullanılamıyor. İzin verildiğinden ve cihazda konuşma tanımanın açık olduğundan emin ol.';
      });
      return;
    }
    final locale = await _speech.localeFor(_language);
    try {
      await _speech.listen(
        localeId: locale,
        onResult: (text, isFinal) {
          if (!mounted || _submitting) return;
          setState(() {
            _transcript = text;
            _status = isFinal ? 'Kelimeyi arıyorum…' : 'Dinliyorum…';
          });
          if (isFinal && text.trim().isNotEmpty) {
            _submit(text);
          }
        },
      );
      if (!mounted) return;
      setState(() {
        _starting = false;
        _status = 'Dinliyorum…';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _failed = true;
        _status = _friendlyError(error.toString());
      });
    }
  }

  String _friendlyError(String? message) {
    final text = (message ?? '').toLowerCase();
    if (text.contains('permission')) {
      return 'Mikrofon izni yok. Ayarlardan Kelime Dünyası’na mikrofon izni verebilirsin.';
    }
    if (text.contains('network')) {
      return 'Konuşma tanıma şu anda çevrimdışı çalışamıyor. İnternet bağlantısını kontrol edip tekrar dene.';
    }
    if (text.contains('not_match') || text.contains('no_match')) {
      return 'Seni tam duyamadım. Tekrar denemek ister misin?';
    }
    if (text.contains('language')) {
      return 'Bu cihazda seçilen dil için konuşma tanıma yok. Diğer dili deneyebilirsin.';
    }
    return 'Seni duyamadım. Biraz daha yakından tekrar dener misin?';
  }

  Future<void> _submit(String text) async {
    final value = text.trim();
    if (value.isEmpty || _submitting) return;
    setState(() {
      _submitting = true;
      _transcript = value;
      _status = 'Kelimeyi arıyorum…';
    });
    await _speech.stop();
    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted) return;
    Navigator.of(context).pop(value);
  }

  Future<void> _stopAndSubmit() async {
    if (_submitting) return;
    await _speech.stop();
    if (_transcript.trim().isNotEmpty) {
      await _submit(_transcript);
    } else {
      if (!mounted) return;
      setState(() {
        _listening = false;
        _failed = false;
        _status = 'Seni duyamadım. Mikrofona dokunup tekrar dene.';
      });
    }
  }

  Future<void> _changeLanguage(KeyboardLanguage language) async {
    if (language == _language || _submitting) return;
    await _speech.cancel();
    if (!mounted) return;
    setState(() {
      _language = language;
      _transcript = '';
      _listening = false;
      _failed = false;
      _status = 'Mikrofon hazırlanıyor…';
    });
    await _start();
  }

  @override
  void dispose() {
    _speech.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canUseTranscript = _transcript.trim().isNotEmpty && !_submitting;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF34405F), AppColors.navyDeep],
            ),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(.14)),
            boxShadow: const [
              BoxShadow(color: Color(0x5524304A), blurRadius: 50, offset: Offset(0, 18)),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'SESLİ ARAMA',
                      style: AppType.label(
                        11,
                        color: Colors.white.withOpacity(.55),
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    ToyButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      width: 42,
                      height: 38,
                      borderRadius: 13,
                      color: Colors.white.withOpacity(.12),
                      baseColor: Colors.black.withOpacity(.25),
                      padding: EdgeInsets.zero,
                      semanticLabel: 'Kapat',
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LanguageChoice(
                  language: _language,
                  onChanged: _changeLanguage,
                ),
                const SizedBox(height: 18),
                _MicOrb(
                  animation: _pulse,
                  active: _listening && !_submitting,
                  failed: _failed,
                ),
                const SizedBox(height: 14),
                Text(
                  _submitting ? 'Aranıyor…' : _status,
                  textAlign: TextAlign.center,
                  style: AppType.body(
                    15,
                    color: Colors.white.withOpacity(.7),
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _transcript.isEmpty ? 'Bir kelime söyle…' : TurkishText.capitalize(_transcript),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.display(
                    _transcript.isEmpty ? 34 : 42,
                    color: _transcript.isEmpty
                        ? Colors.white.withOpacity(.28)
                        : Colors.white,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Türkçe “araba”, İngilizce “apple” ya da okunuşu “epıl” söyleyebilirsin.',
                  textAlign: TextAlign.center,
                  style: AppType.body(
                    12,
                    color: Colors.white.withOpacity(.52),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ToyButton(
                        onPressed: _submitting
                            ? null
                            : (_listening ? _stopAndSubmit : _start),
                        height: 58,
                        color: AppColors.coralDeep,
                        baseColor: const Color(0xFFB63F28),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _listening ? Icons.stop_rounded : Icons.mic_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _listening ? 'DİNLEMEYİ BİTİR' : 'TEKRAR DENE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.label(
                                  12,
                                  color: Colors.white,
                                  letterSpacing: .8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (canUseTranscript)
                      ToyButton(
                        onPressed: () => _submit(_transcript),
                        width: 176,
                        height: 58,
                        color: AppColors.mintDeep,
                        baseColor: const Color(0xFF0E7B67),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'BU KELİMEYİ ARA',
                          style: AppType.label(10.5, color: Colors.white, letterSpacing: .6),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ToyButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  height: 48,
                  color: Colors.white.withOpacity(.1),
                  baseColor: Colors.black.withOpacity(.22),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.keyboard_alt_outlined, color: Colors.white70, size: 18),
                      const SizedBox(width: 7),
                      Text(
                        'YAZARAK ARA',
                        style: AppType.label(10, color: Colors.white70, letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Mikrofon yalnızca bu ekran açıkken çalışır. Ses kaydı oluşturulmaz; tanıma cihazın konuşma servisi tarafından yapılır.',
                  textAlign: TextAlign.center,
                  style: AppType.body(
                    10.5,
                    color: Colors.white.withOpacity(.38),
                    height: 1.35,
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

class _LanguageChoice extends StatelessWidget {
  const _LanguageChoice({required this.language, required this.onChanged});

  final KeyboardLanguage language;
  final ValueChanged<KeyboardLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        _pill(
          label: 'TÜRKÇE',
          active: language.isTurkish,
          onTap: () => onChanged(KeyboardLanguage.turkish),
        ),
        _pill(
          label: 'ENGLISH',
          active: language == KeyboardLanguage.english,
          onTap: () => onChanged(KeyboardLanguage.english),
        ),
      ],
    );
  }

  Widget _pill({required String label, required bool active, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.mint : Colors.white.withOpacity(.08),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active ? Colors.white.withOpacity(.5) : Colors.white.withOpacity(.12),
          ),
        ),
        child: Text(
          label,
          style: AppType.label(
            10.5,
            color: active ? AppColors.ink : Colors.white.withOpacity(.55),
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}

class _MicOrb extends StatelessWidget {
  const _MicOrb({
    required this.animation,
    required this.active,
    required this.failed,
  });

  final Animation<double> animation;
  final bool active;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final value = animation.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (active)
                for (var i = 0; i < 2; i++)
                  Transform.scale(
                    scale: 1.0 + (value + i * .5) % 1.0 * .32,
                    child: Opacity(
                      opacity: (1 - (value + i * .5) % 1.0).clamp(0.0, .3),
                      child: Container(
                        width: 126,
                        height: 126,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.coral,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
              Container(
                width: 106,
                height: 106,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: failed
                        ? const [Color(0xFF8D97AF), Color(0xFF616E88)]
                        : const [Color(0xFFFFB08C), AppColors.coral],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (failed ? AppColors.inkSoft : AppColors.coral)
                          .withOpacity(.35),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Icon(
                  failed ? Icons.mic_off_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 46,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
