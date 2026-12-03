import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/soft_card.dart';
import '../../data/models/word.dart';
import '../../state/dictionary_controller.dart';
import '../../state/settings_controller.dart';
import '../detail/word_detail_screen.dart';
import '../favorites/favorites_screen.dart';
import '../history/history_screen.dart';
import '../keyboard/custom_keyboard.dart';
import '../settings/settings_sheet.dart';
import '../voice/voice_search_sheet.dart';
import 'widgets/app_header.dart';
import 'widgets/results_panel.dart';
import 'widgets/search_display.dart';
import 'widgets/welcome_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openVoice(BuildContext context) async {
    final dictionary = context.read<DictionaryController>();
    final language = context.read<SettingsController>().language;
    final query = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) => VoiceSearchSheet(initialLanguage: language),
    );
    if (query == null || query.trim().isEmpty) return;
    dictionary.setQuery(query.trim());
    await dictionary.submit();
  }

  Future<void> _submit(BuildContext context) async {
    final dictionary = context.read<DictionaryController>();
    await dictionary.submit();
  }

  Future<void> _openWord(BuildContext context, Word word) async {
    final dictionary = context.read<DictionaryController>();
    await dictionary.rememberWord(word);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, animation, __) => WordDetailScreen(word: word),
        transitionsBuilder: (_, animation, __, child) {
          final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, .035), end: Offset.zero).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );
  }

  Future<void> _openHistory(BuildContext context) async {
    final chosen = await Navigator.of(context).push<String>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => const HistoryScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (chosen != null && chosen.trim().isNotEmpty && context.mounted) {
      final dictionary = context.read<DictionaryController>();
      dictionary.setQuery(chosen.trim());
      await dictionary.submit();
    }
  }

  Future<void> _openSettings(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SettingsSheet(),
    );
  }

  void _openWordFromWelcome(BuildContext context, Word word) {
    final dictionary = context.read<DictionaryController>();
    dictionary.setQuery(word.english);
    dictionary.submit();
  }

  void _openQuery(BuildContext context, String query) {
    final dictionary = context.read<DictionaryController>();
    dictionary.setQuery(query);
    dictionary.submit();
  }

  @override
  Widget build(BuildContext context) {
    final dictionary = context.watch<DictionaryController>();
    final settings = context.watch<SettingsController>();
    final recentQueries = dictionary.history
        .map((e) => e.query)
        .where((q) => q.trim().isNotEmpty)
        .toSet()
        .take(6)
        .toList(growable: false);

    return Scaffold(
      body: GradientPageBackground(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final landscape = width > height;
              final short = height < 640;
              final compact = width < 1000 || short;
              final side = math.max(14.0, math.min(width * .028, 34.0));
              final headerHeight = short ? 54.0 : (landscape ? 66.0 : 74.0);
              final searchHeight = short ? 94.0 : (landscape ? 116.0 : 136.0);
              var keyboardHeight = (height * (landscape ? .47 : .445)).clamp(210.0, 640.0);
              final nonStage = headerHeight + searchHeight + 34;
              if (height - nonStage - keyboardHeight < 54) {
                keyboardHeight = math.max(190.0, height - nonStage - 54);
              }
              final searchFontSize = landscape
                  ? math.min(54.0, width * .052)
                  : math.min(68.0, width * .082);

              return Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(side, 4, side, 0),
                    child: SizedBox(
                      height: headerHeight,
                      child: Center(
                        child: AppHeader(
                          language: settings.language,
                          favoriteCount: dictionary.favoriteCount,
                          compact: compact,
                          markOnly: width < 620,
                          onLanguageChanged: (value) => settings.setLanguage(value),
                          onMicrophone: () => _openVoice(context),
                          onFavorites: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FavoritesScreen(),
                              ),
                            );
                          },
                          onHistory: () => _openHistory(context),
                          onSettings: () => _openSettings(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    child: SizedBox(
                      height: searchHeight,
                      child: SearchDisplay(
                        query: dictionary.query,
                        language: settings.language,
                        fontSize: searchFontSize,
                        onClear: dictionary.clearQuery,
                        onMicrophone: () => _openVoice(context),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: side),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: dictionary.hasQuery
                            ? ResultsPanel(
                                key: const ValueKey('results'),
                                query: dictionary.query,
                                results: dictionary.results,
                                submitted: dictionary.submitted,
                                onOpen: (word) => _openWord(context, word),
                                onMicrophone: () => _openVoice(context),
                                onClear: dictionary.clearQuery,
                              )
                            : WelcomePanel(
                                key: const ValueKey('welcome'),
                                popularWords: dictionary.popularWords.take(12).toList(growable: false),
                                recentQueries: recentQueries,
                                wordCount: dictionary.wordCount,
                                onWordTap: (word) => _openWordFromWelcome(context, word),
                                onQueryTap: (query) => _openQuery(context, query),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: keyboardHeight,
                    width: width,
                    child: CustomKeyboard(
                      language: settings.language,
                      soundOn: settings.keySound,
                      hapticsOn: settings.haptics,
                      onCharacter: dictionary.typeCharacter,
                      onBackspace: dictionary.backspace,
                      onSpace: () => dictionary.typeCharacter(' '),
                      onEnter: () => _submit(context),
                      onSearch: () => _submit(context),
                      onMicrophone: () => _openVoice(context),
                      onLanguage: settings.toggleLanguage,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
