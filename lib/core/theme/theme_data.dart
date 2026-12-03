import 'package:flutter/material.dart';

import 'app_theme.dart';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.coral,
    brightness: Brightness.light,
    primary: AppColors.coral,
    secondary: AppColors.mint,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
  ).copyWith(
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    surfaceContainerHighest: const Color(0xFFF2EDE4),
    outline: const Color(0xFFE4DED2),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.canvas,
    fontFamily: AppFonts.body,
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    textTheme: TextTheme(
      displayLarge: AppType.display(64, weight: FontWeight.w800),
      displayMedium: AppType.display(48, weight: FontWeight.w800),
      displaySmall: AppType.display(38, weight: FontWeight.w800),
      headlineLarge: AppType.display(32, weight: FontWeight.w800),
      headlineMedium: AppType.display(28, weight: FontWeight.w700),
      headlineSmall: AppType.display(24, weight: FontWeight.w700),
      titleLarge: AppType.body(22, weight: FontWeight.w800),
      titleMedium: AppType.body(18, weight: FontWeight.w800),
      bodyLarge: AppType.body(18, height: 1.35),
      bodyMedium: AppType.body(16, height: 1.35),
      bodySmall: AppType.body(14, height: 1.35, color: AppColors.inkSoft),
      labelLarge: AppType.label(14),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      centerTitle: false,
      titleTextStyle: AppType.display(26),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: AppType.body(16, color: Colors.white, weight: FontWeight.w700),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
      modalBarrierColor: Color(0x8824304A),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return AppColors.inkFaint;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.mint;
        return const Color(0xFFE7E1D7);
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}
