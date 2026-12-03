import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/turkish_text.dart';
import '../../state/settings_controller.dart';
import 'keyboard_key.dart';
import 'keyboard_layouts.dart';

/// The app's own child-friendly, 3D toy keyboard. It never invokes the system
/// keyboard: the search field is a display and all input arrives here.
class CustomKeyboard extends StatelessWidget {
  const CustomKeyboard({
    super.key,
    required this.language,
    required this.soundOn,
    required this.hapticsOn,
    required this.onCharacter,
    required this.onBackspace,
    required this.onSpace,
    required this.onEnter,
    required this.onSearch,
    required this.onMicrophone,
    required this.onLanguage,
  });

  final KeyboardLanguage language;
  final bool soundOn;
  final bool hapticsOn;
  final ValueChanged<String> onCharacter;
  final VoidCallback onBackspace;
  final VoidCallback onSpace;
  final VoidCallback onEnter;
  final VoidCallback onSearch;
  final VoidCallback onMicrophone;
  final VoidCallback onLanguage;

  void _feedback() {
    if (soundOn) {
      unawaited(SystemSound.play(SystemSoundType.click));
    }
    if (hapticsOn) {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = KeyboardLayouts.rows(language);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF35415F), AppColors.navyDeep],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(.14), width: 1.1),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4424304A),
            blurRadius: 34,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            final side = math.max(12.0, math.min(width * .018, 26.0));
            final isNarrow = width < 620;
            final specialHeight = isNarrow
                ? math.min(120.0, math.max(86.0, height * .26))
                : math.min(92.0, math.max(62.0, height * .20));
            final topBar = 22.0;
            final gap = math.max(5.0, math.min(width * .006, 10.0));
            final twoRowSpecial = isNarrow;
            return Column(
              children: [
                SizedBox(
                  height: topBar + 10,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(side + 4, 10, side + 4, 0),
                    child: _TopBar(language: language),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: LayoutBuilder(
                      builder: (context, letterConstraints) {
                        final letterHeight = letterConstraints.maxHeight;
                        final keyCount = language.isTurkish ? 12 : 10;
                        final keyWidth = math.min(
                          112.0,
                          math.max(24.0, (width - side * 2 - gap * (keyCount - 1)) / keyCount),
                        );
                        final keyHeight = math.min(
                          96.0,
                          math.max(38.0, (letterHeight - gap * 2) / (3 * 1.09)),
                        );
                        return Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, animation) {
                              final offset = Tween<Offset>(
                                begin: const Offset(0, .06),
                                end: Offset.zero,
                              ).animate(animation);
                              return FadeTransition(
                                opacity: animation,
                                child: SlideTransition(position: offset, child: child),
                              );
                            },
                            child: Column(
                              key: ValueKey(language),
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (var r = 0; r < rows.length; r++)
                                  _LetterRow(
                                    row: rows[r],
                                    rowIndex: r,
                                    keyWidth: keyWidth,
                                    keyHeight: keyHeight,
                                    gap: gap,
                                    feedback: _feedback,
                                    onCharacter: onCharacter,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: gap + 2),
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, math.max(8, side * .6)),
                  child: _SpecialRow(
                    width: width - side * 2,
                    height: specialHeight,
                    keyWidth: math.min(
                      112.0,
                      math.max(24.0, (width - side * 2 - gap * ((language.isTurkish ? 12 : 10) - 1)) / (language.isTurkish ? 12 : 10)),
                    ),
                    gap: gap,
                    language: language,
                    twoRows: twoRowSpecial,
                    feedback: _feedback,
                    onBackspace: onBackspace,
                    onEnter: onEnter,
                    onLanguage: onLanguage,
                    onMicrophone: onMicrophone,
                    onSearch: onSearch,
                    onSpace: onSpace,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.language});

  final KeyboardLanguage language;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.mint,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Color(0x9933C9AE), blurRadius: 8),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '3D KLAVYE',
          style: AppType.label(
            10,
            color: Colors.white.withOpacity(.65),
            letterSpacing: 1.7,
          ),
        ),
        const Spacer(),
        Text(
          language.isTurkish
              ? TurkishText.upper(language.title)
              : language.title.toUpperCase(),
          style: AppType.label(
            10,
            color: Colors.white.withOpacity(.45),
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _LetterRow extends StatelessWidget {
  const _LetterRow({
    required this.row,
    required this.rowIndex,
    required this.keyWidth,
    required this.keyHeight,
    required this.gap,
    required this.feedback,
    required this.onCharacter,
  });

  final List<KeyCap> row;
  final int rowIndex;
  final double keyWidth;
  final double keyHeight;
  final double gap;
  final VoidCallback feedback;
  final ValueChanged<String> onCharacter;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < row.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          _buildKey(row[i], i),
        ],
      ],
    );
  }

  Widget _buildKey(KeyCap cap, int index) {
    final pair = cap.isVowel
        ? KeyboardPalette.vowelColors[(rowIndex + index) % KeyboardPalette.vowelColors.length]
        : KeyboardPalette.letterColors[(rowIndex * 2 + index) % KeyboardPalette.letterColors.length];
    return KeyboardKey3D(
      key: ValueKey('kb-${cap.label}'),
      label: cap.label,
      width: keyWidth,
      height: keyHeight,
      colors: pair,
      feedback: feedback,
      semanticLabel: '${cap.label} harfi',
      onTap: () => onCharacter(cap.value),
    );
  }
}

class _SpecialRow extends StatelessWidget {
  const _SpecialRow({
    required this.width,
    required this.height,
    required this.keyWidth,
    required this.gap,
    required this.language,
    required this.twoRows,
    required this.feedback,
    required this.onBackspace,
    required this.onEnter,
    required this.onLanguage,
    required this.onMicrophone,
    required this.onSearch,
    required this.onSpace,
  });

  final double width;
  final double height;
  final double keyWidth;
  final double gap;
  final KeyboardLanguage language;
  final bool twoRows;
  final VoidCallback feedback;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;
  final VoidCallback onLanguage;
  final VoidCallback onMicrophone;
  final VoidCallback onSearch;
  final VoidCallback onSpace;

  @override
  Widget build(BuildContext context) {
    if (twoRows) {
      final rowHeight = (height - gap) / 2;
      final fixed = math.min(92.0, width * .18) +
          math.min(62.0, width * .13) +
          math.min(70.0, width * .14);
      final spaceWidth = math.max(100.0, width - fixed - gap * 3);
      final firstRowHeight = rowHeight * .86;
      return Column(
        children: [
          Row(
            children: [
              _languageKey(width: math.min(92.0, width * .18), height: firstRowHeight),
              SizedBox(width: gap),
              _micKey(width: math.min(62.0, width * .13), height: firstRowHeight),
              SizedBox(width: gap),
              _spaceKey(width: spaceWidth, height: firstRowHeight),
              SizedBox(width: gap),
              _backKey(width: math.min(70.0, width * .14), height: firstRowHeight),
            ],
          ),
          SizedBox(height: gap),
          Row(
            children: [
              Expanded(
                child: _enterKey(
                  width: (width - gap) * .34,
                  height: firstRowHeight,
                ),
              ),
              SizedBox(width: gap),
              Expanded(
                flex: 2,
                child: _searchKey(
                  width: (width - gap) * .64,
                  height: firstRowHeight,
                ),
              ),
            ],
          ),
        ],
      );
    }

    final languageWidth = math.max(92.0, keyWidth * 1.28);
    final micWidth = math.max(58.0, keyWidth * .82);
    final backWidth = math.max(62.0, keyWidth * .90);
    final enterWidth = math.max(62.0, keyWidth * .90);
    final searchWidth = math.max(118.0, keyWidth * 1.60);
    final fixed = languageWidth + micWidth + backWidth + enterWidth + searchWidth;
    var spaceWidth = width - fixed - gap * 5;
    if (spaceWidth < 120) spaceWidth = 120;
    final keyH = height * .88;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _languageKey(width: languageWidth, height: keyH),
        SizedBox(width: gap),
        _micKey(width: micWidth, height: keyH),
        SizedBox(width: gap),
        _spaceKey(width: spaceWidth, height: keyH),
        SizedBox(width: gap),
        _backKey(width: backWidth, height: keyH),
        SizedBox(width: gap),
        _enterKey(width: enterWidth, height: keyH),
        SizedBox(width: gap),
        _searchKey(width: searchWidth, height: keyH),
      ],
    );
  }

  Widget _languageKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-language'),
      width: width,
      height: height,
      colors: KeyboardPalette.language,
      feedback: feedback,
      semanticLabel: 'Klavye dilini değiştir',
      onTap: onLanguage,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'TR',
                  style: AppType.display(
                    math.min(20, height * .32),
                    color: language.isTurkish ? AppColors.ink : AppColors.inkFaint,
                    weight: FontWeight.w800,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Text(
                    '/',
                    style: AppType.display(
                      math.min(15, height * .24),
                      color: AppColors.inkFaint,
                    ),
                  ),
                ),
                Text(
                  'EN',
                  style: AppType.display(
                    math.min(20, height * .32),
                    color: language.isTurkish ? AppColors.inkFaint : AppColors.ink,
                    weight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'DİL',
            style: AppType.label(8.5, color: AppColors.inkSoft, letterSpacing: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _micKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-mic'),
      width: width,
      height: height,
      colors: KeyboardPalette.microphone,
      feedback: feedback,
      semanticLabel: 'Mikrofonla ara',
      onTap: onMicrophone,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mic_rounded, size: math.min(30, height * .38), color: AppColors.ink),
          Text(
            'SES',
            style: AppType.label(8.5, color: AppColors.inkSoft, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _spaceKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-space'),
      width: width,
      height: height,
      colors: KeyboardPalette.space,
      feedback: feedback,
      semanticLabel: 'Boşluk',
      onTap: onSpace,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.space_bar_rounded, size: 22, color: AppColors.inkSoft),
          const SizedBox(width: 8),
          Text(
            'BOŞLUK',
            style: AppType.label(12, color: AppColors.inkSoft, letterSpacing: 1.7),
          ),
        ],
      ),
    );
  }

  Widget _backKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-backspace'),
      width: width,
      height: height,
      colors: KeyboardPalette.backspace,
      feedback: feedback,
      semanticLabel: 'Son harfi sil',
      onTap: onBackspace,
      child: Icon(Icons.backspace_rounded, size: math.min(29, height * .38), color: AppColors.ink),
    );
  }

  Widget _enterKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-enter'),
      width: width,
      height: height,
      colors: KeyboardPalette.enter,
      feedback: feedback,
      semanticLabel: 'Aramayı başlat',
      onTap: onEnter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.keyboard_return_rounded, size: math.min(28, height * .36), color: AppColors.ink),
          Text(
            'GİR',
            style: AppType.label(8.5, color: AppColors.inkSoft, letterSpacing: 1),
          ),
        ],
      ),
    );
  }

  Widget _searchKey({required double width, required double height}) {
    return KeyboardKey3D(
      key: const ValueKey('kb-search'),
      width: width,
      height: height,
      colors: KeyboardPalette.search,
      feedback: feedback,
      semanticLabel: 'Kelimeyi ara',
      onTap: onSearch,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_rounded, size: math.min(30, height * .38), color: Colors.white),
          const SizedBox(width: 6),
          Text(
            'ARA',
            style: AppType.display(
              math.min(24, height * .30),
              color: Colors.white,
              weight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
