import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class KeyColorPair {
  const KeyColorPair(this.face, this.base, this.ink);
  final Color face;
  final Color base;
  final Color ink;
}

class KeyboardPalette {
  const KeyboardPalette._();

  static const letterColors = [
    KeyColorPair(Color(0xFFFFE39A), Color(0xFFE8B94D), AppColors.ink),
    KeyColorPair(Color(0xFFFFC9A9), Color(0xFFE39A70), AppColors.ink),
    KeyColorPair(Color(0xFFB8F1DA), Color(0xFF77D2B7), AppColors.ink),
    KeyColorPair(Color(0xFFC5E0FF), Color(0xFF82B5EF), AppColors.ink),
    KeyColorPair(Color(0xFFDED2FF), Color(0xFFAA94EF), AppColors.ink),
    KeyColorPair(Color(0xFFFFC9DF), Color(0xFFEE9AB8), AppColors.ink),
  ];

  static const vowelColors = [
    KeyColorPair(Color(0xFFFFE39A), Color(0xFFE8B94D), AppColors.ink),
    KeyColorPair(Color(0xFFFFC9A9), Color(0xFFE39A70), AppColors.ink),
    KeyColorPair(Color(0xFFFFC9DF), Color(0xFFEE9AB8), AppColors.ink),
  ];

  static const space = KeyColorPair(Color(0xFFFFF0C9), Color(0xFFE5CE8C), AppColors.ink);
  static const language = KeyColorPair(Color(0xFFB8F1DA), Color(0xFF77D2B7), AppColors.ink);
  static const microphone = KeyColorPair(Color(0xFFFFC9DF), Color(0xFFEE9AB8), AppColors.ink);
  static const backspace = KeyColorPair(Color(0xFFDED2FF), Color(0xFFAA94EF), AppColors.ink);
  static const enter = KeyColorPair(Color(0xFFC5E0FF), Color(0xFF82B5EF), AppColors.ink);
  static const search = KeyColorPair(Color(0xFFFF8B6A), Color(0xFFD25539), Colors.white);
}

class KeyboardKey3D extends StatefulWidget {
  const KeyboardKey3D({
    super.key,
    this.label,
    this.child,
    required this.width,
    required this.height,
    required this.colors,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.feedback,
    this.borderRadius,
    this.fontSize,
  });

  final String? label;
  final Widget? child;
  final double width;
  final double height;
  final KeyColorPair colors;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final VoidCallback? feedback;
  final double? borderRadius;
  final double? fontSize;

  @override
  State<KeyboardKey3D> createState() => _KeyboardKey3DState();
}

class _KeyboardKey3DState extends State<KeyboardKey3D> {
  bool _pressed = false;

  void _down(TapDownDetails _) {
    if (widget.onTap == null) return;
    widget.feedback?.call();
    setState(() => _pressed = true);
  }

  void _release() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.height;
    final depth = math.max(5.0, height * .09);
    final radius = widget.borderRadius ?? math.min(22.0, height * .3);
    final faceTop = Color.lerp(widget.colors.face, Colors.white, .32)!;
    final faceBottom = widget.colors.face;
    final labelSize = widget.fontSize ??
        math.min(math.min(height * .48, widget.width * .58), 38);
    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _down,
        onTapCancel: _release,
        onTapUp: (_) => _release(),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: SizedBox(
          width: widget.width,
          height: height + depth,
          child: Stack(
            children: [
              Positioned(
                top: depth,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.colors.base,
                    borderRadius: BorderRadius.circular(radius),
                    boxShadow: [
                      BoxShadow(
                        color: widget.colors.base.withOpacity(.28),
                        blurRadius: 10,
                        offset: const Offset(0, 7),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: height,
                child: AnimatedSlide(
                  offset: _pressed ? Offset(0, depth / height) : Offset.zero,
                  duration: const Duration(milliseconds: 65),
                  curve: Curves.easeOut,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 65),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [faceTop, faceBottom],
                      ),
                      borderRadius: BorderRadius.circular(radius),
                      border: Border.all(
                        color: Colors.white.withOpacity(.55),
                        width: 1.1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(radius),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 4,
                            left: 7,
                            right: 7,
                            height: height * .24,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.22),
                                borderRadius: BorderRadius.circular(radius),
                              ),
                            ),
                          ),
                          Center(
                            child: widget.child ??
                                Text(
                                  widget.label ?? '',
                                  style: AppType.display(
                                    labelSize,
                                    color: widget.colors.ink,
                                    weight: FontWeight.w800,
                                    height: .95,
                                  ),
                                ),
                          ),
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
