import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kelime_dunyasi/core/services/tts_controller.dart';
import 'package:kelime_dunyasi/core/theme/theme_data.dart';
import 'package:kelime_dunyasi/features/home/home_screen.dart';
import 'package:kelime_dunyasi/features/keyboard/custom_keyboard.dart';
import 'package:kelime_dunyasi/state/dictionary_controller.dart';
import 'package:kelime_dunyasi/state/settings_controller.dart';

import 'support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(DictionaryController, SettingsController)> setUpControllers() async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();
    final dictionary = DictionaryController(
      store: MemoryDictionaryStore(loadSmallWords()),
    );
    await dictionary.initialize();
    return (dictionary, settings);
  }

  Widget buildApp(
    DictionaryController dictionary,
    SettingsController settings,
    TtsController tts,
  ) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<DictionaryController>.value(value: dictionary),
        ChangeNotifierProvider<SettingsController>.value(value: settings),
        ChangeNotifierProvider<TtsController>.value(value: tts),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }

  testWidgets('yatay tablette özel 3D klavye görünür ve yazı yazar', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await setUpControllers();
    final tts = TtsController();
    await tester.pumpWidget(buildApp(dictionary, settings, tts));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CustomKeyboard), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('kb-Q')), findsOneWidget);
    expect(find.byKey(const ValueKey('kb-Ğ')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('kb-Q')));
    await tester.pump();
    expect(dictionary.query, 'q');

    await tester.tap(find.byKey(const ValueKey('kb-backspace')));
    await tester.pump();
    expect(dictionary.query, '');

    await tester.tap(find.byKey(const ValueKey('kb-language')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(settings.language, KeyboardLanguage.english);
    expect(find.byKey(const ValueKey('kb-Ğ')), findsNothing);
    expect(find.byKey(const ValueKey('kb-Q')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('kb-language')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(settings.language, KeyboardLanguage.turkish);
    expect(find.byKey(const ValueKey('kb-Ğ')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('APPLE yazınca sonuç gelir ve detay açılır', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await setUpControllers();
    final tts = TtsController();
    await tester.pumpWidget(buildApp(dictionary, settings, tts));
    await tester.pump(const Duration(milliseconds: 400));

    for (final key in ['A', 'P', 'P', 'L', 'E']) {
      await tester.tap(find.byKey(ValueKey('kb-$key')));
      await tester.pump();
    }
    expect(dictionary.query, 'apple');
    expect(dictionary.results.map((w) => w.english), contains('apple'));
    expect(find.text('APPLE'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('kb-search')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(dictionary.submitted, isTrue);
    expect(dictionary.history.first.query.toLowerCase(), 'apple');

    await tester.tap(find.text('elma').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('TÜRKÇE OKUNUŞU'), findsOneWidget);
    expect(find.text('TÜRKÇESİ'), findsOneWidget);
    expect(find.text('Elma'), findsOneWidget);
    expect(find.text('DİNLE'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dar ekranda da klavye taşmadan görünür', (tester) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await setUpControllers();
    final tts = TtsController();
    await tester.pumpWidget(buildApp(dictionary, settings, tts));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CustomKeyboard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dikey tablette yerleşim taşmadan çalışır', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await setUpControllers();
    final tts = TtsController();
    await tester.pumpWidget(buildApp(dictionary, settings, tts));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CustomKeyboard), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.text('HIZLI KELİMELER'), findsOneWidget);
  });
}
