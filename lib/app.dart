import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/services/tts_controller.dart';
import 'core/theme/theme_data.dart';
import 'data/store/asset_json_dictionary_store.dart';
import 'data/store/dictionary_store.dart';
import 'data/store/sqlite_dictionary_store.dart';
import 'features/home/home_screen.dart';
import 'features/startup/splash_screen.dart';
import 'state/dictionary_controller.dart';
import 'state/settings_controller.dart';

class KelimeDunyasiApp extends StatefulWidget {
  const KelimeDunyasiApp({super.key});

  @override
  State<KelimeDunyasiApp> createState() => _KelimeDunyasiAppState();
}

class _KelimeDunyasiAppState extends State<KelimeDunyasiApp>
    with WidgetsBindingObserver {
  late final SettingsController _settings = SettingsController();
  late final DictionaryController _dictionary =
      DictionaryController(store: _createStore());
  late final TtsController _tts = TtsController();

  bool _ready = false;
  String _status = 'Sözlük hazırlanıyor…';
  String? _error;
  bool _initializing = false;

  static DictionaryStore _createStore() {
    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      return SqliteDictionaryStore();
    }
    // Desktop is used only for design preview and widget tests. Android always
    // gets the real SQLite experience.
    return AssetJsonDictionaryStore();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initialize();
  }

  Future<void> _initialize() async {
    if (_initializing) return;
    _initializing = true;
    if (mounted) {
      setState(() {
        _status = 'Sözlük hazırlanıyor…';
        _error = null;
      });
    }
    final started = DateTime.now();
    try {
      final settingsFuture = _settings.load();
      final dictionaryFuture = _dictionary.initialize();
      if (mounted) setState(() => _status = 'Sesler kontrol ediliyor…');
      final ttsFuture = _tts.init();
      await Future.wait<void>([
        settingsFuture,
        dictionaryFuture,
        ttsFuture,
      ]);
      final elapsed = DateTime.now().difference(started);
      const minimum = Duration(milliseconds: 1500);
      if (elapsed < minimum) {
        await Future<void>.delayed(minimum - elapsed);
      }
      if (!mounted) return;
      setState(() {
        _ready = true;
        _status = 'Hazır!';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _status = 'Bir sorun oluştu.';
        _ready = false;
      });
    } finally {
      _initializing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dictionary.dispose();
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsController>.value(value: _settings),
        ChangeNotifierProvider<DictionaryController>.value(value: _dictionary),
        ChangeNotifierProvider<TtsController>.value(value: _tts),
      ],
      child: MaterialApp(
        title: 'Kelime Dünyası',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(
                minScaleFactor: 1.0,
                maxScaleFactor: 1.25,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 450),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: _ready
              ? const HomeScreen(key: ValueKey('home'))
              : SplashScreen(
                  key: const ValueKey('splash'),
                  status: _status,
                  error: _error,
                  onRetry: _initialize,
                ),
        ),
      ),
    );
  }
}
