import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kelime_dunyasi/core/theme/theme_data.dart';
import 'package:kelime_dunyasi/features/history/history_screen.dart';
import 'package:kelime_dunyasi/state/dictionary_controller.dart';

import 'support/test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('geçmiş ekranı içerik gösterir', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final controller = DictionaryController(
      store: MemoryDictionaryStore(loadSmallWords()),
    );
    await controller.initialize();
    await controller.rememberWord(controller.words.firstWhere((w) => w.english == 'apple'));

    await tester.pumpWidget(
      ChangeNotifierProvider<DictionaryController>.value(
        value: controller,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('ARAMA GEÇMİŞİ'), findsOneWidget);
    expect(find.text('Son aramalar'), findsOneWidget);
    expect(find.text('Apple'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
