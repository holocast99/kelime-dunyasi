import 'dart:ui' show FontVariation;

import 'package:flutter/material.dart';

/// The warm, playful but calm palette of Kelime Dünyası.
class AppColors {
  const AppColors._();

  static const ink = Color(0xFF24304A);
  static const inkSoft = Color(0xFF5D6A85);
  static const inkFaint = Color(0xFF8A96AE);

  static const canvas = Color(0xFFFFF7EC);
  static const canvasBlue = Color(0xFFEFF4FC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFFFFBF4);

  static const coral = Color(0xFFFF7A59);
  static const coralDeep = Color(0xFFDD5337);
  static const coralSoft = Color(0xFFFFD8CC);

  static const orange = Color(0xFFFFA94D);
  static const sun = Color(0xFFFFD166);
  static const mint = Color(0xFF33C9AE);
  static const mintDeep = Color(0xFF1AA68D);
  static const sky = Color(0xFF5AA9F8);
  static const skyDeep = Color(0xFF2C7FD3);
  static const lilac = Color(0xFF9A8CFF);
  static const lilacDeep = Color(0xFF6F5EDC);
  static const pink = Color(0xFFF98FB4);
  static const pinkDeep = Color(0xFFDC5E8C);

  static const navy = Color(0xFF2B3658);
  static const navyDeep = Color(0xFF1D2540);
  static const navyLight = Color(0xFF3A476F);

  static const success = Color(0xFF2EAF83);
  static const danger = Color(0xFFE45C5C);

  static const List<Color> pageGradient = [canvas, Color(0xFFF9F5EE), canvasBlue];
}

class AppFonts {
  const AppFonts._();
  static const display = 'Baloo2';
  static const body = 'Nunito';
}

/// Typography helpers that also drive variable-font axes correctly.
class AppType {
  const AppType._();

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w800,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    TextAlign? textAlign,
  }) {
    return TextStyle(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: AppFonts.body,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle label(
    double size, {
    Color color = AppColors.inkSoft,
    FontWeight weight = FontWeight.w800,
    double letterSpacing = 1.2,
  }) {
    return body(
      size,
      color: color,
      weight: weight,
      letterSpacing: letterSpacing,
    );
  }
}

class AppRadii {
  const AppRadii._();
  static const key = 18.0;
  static const card = 24.0;
  static const panel = 32.0;
  static const pill = 999.0;
}

class AppShadows {
  const AppShadows._();

  static const card = [
    BoxShadow(
      color: Color(0x1424304A),
      blurRadius: 30,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x0A24304A),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const soft = [
    BoxShadow(
      color: Color(0x0F24304A),
      blurRadius: 16,
      offset: Offset(0, 7),
    ),
  ];
}
