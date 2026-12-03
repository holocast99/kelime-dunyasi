import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kelime_dunyasi/core/theme/theme_data.dart';
import 'package:kelime_dunyasi/features/favorites/favorites_screen.dart';
import 'package:kelime_dunyasi/features/settings/about_screen.dart';
import 'package:kelime_dunyasi/features/settings/settings_sheet.dart';
import 'package:kelime_dunyasi/state/dictionary_controller.dart';
import 'package:kelime_dunyasi/state/settings_controller.dart';

import 'support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(DictionaryController, SettingsController)> controllers({bool favorite = false}) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController();
    await settings.load();
    final dictionary = DictionaryController(
      store: MemoryDictionaryStore(loadSmallWords()),
    );
    await dictionary.initialize();
    if (favorite) {
      await dictionary.toggleFavorite(
        dictionary.words.firstWhere((w) => w.english == 'apple'),
      );
    }
    return (dictionary, settings);
  }

  Widget wrap(DictionaryController dictionary, SettingsController settings, Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<DictionaryController>.value(value: dictionary),
        ChangeNotifierProvider<SettingsController>.value(value: settings),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: Scaffold(body: child)),
    );
  }

  testWidgets('favoriler ekranı tek favoriyle taşmadan açılır', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await controllers(favorite: true);
    await tester.pumpWidget(wrap(dictionary, settings, const FavoritesScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('FAVORİLERİM'), findsOneWidget);
    expect(find.text('APPLE'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ayarlar paneli açılır', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await controllers();
    await tester.pumpWidget(wrap(dictionary, settings, const SettingsSheet()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ayarlar'), findsOneWidget);
    expect(find.text('Klavye dili'), findsOneWidget);
    expect(find.text('Tuş sesi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hakkında ekranı açılır ve kaynakları gösterir', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final (dictionary, settings) = await controllers();
    await tester.pumpWidget(wrap(dictionary, settings, const AboutScreen()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('HAKKINDA & KAYNAKLAR'), findsOneWidget);
    expect(find.text('Gizlilik'), findsOneWidget);
    expect(find.text('Kaynaklar ve lisanslar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
