import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

Color darken(Color color, [double amount = .18]) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

Color lighten(Color color, [double amount = .25]) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

/// A chunky, pressable 3D button with a visible coloured base. Used for the
/// header actions, audio buttons, cards and settings controls.
class ToyButton extends StatefulWidget {
  const ToyButton({
    super.key,
    required this.child,
    this.onPressed,
    this.color = AppColors.surface,
    this.baseColor,
    this.height = 56,
    this.width,
    this.borderRadius = 20,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    this.enabled = true,
    this.haptic = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final Color color;
  final Color? baseColor;
  final double height;
  final double? width;
  final double borderRadius;
  final EdgeInsets padding;
  final bool enabled;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<ToyButton> createState() => _ToyButtonState();
}

class _ToyButtonState extends State<ToyButton> {
  bool _pressed = false;

  bool get _enabled => widget.enabled && widget.onPressed != null;

  void _down(TapDownDetails _) {
    if (!_enabled) return;
    setState(() => _pressed = true);
  }

  void _up() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  void _tap() {
    if (!_enabled) return;
    if (widget.haptic) HapticFeedback.selectionClick();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.baseColor ?? darken(widget.color, .19);
    final faceTop = lighten(widget.color, .18);
    final faceBottom = widget.color;
    final depth = widget.height * .09;
    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _down,
        onTapUp: (_) => _up(),
        onTapCancel: _up,
        onTap: _tap,
        child: SizedBox(
          width: widget.width,
          height: widget.height + depth,
          child: Stack(
            children: [
              Positioned(
                top: depth,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: _enabled ? base : const Color(0xFFD2CCC2),
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    boxShadow: _enabled
                        ? [
                            BoxShadow(
                              color: base.withOpacity(.22),
                              blurRadius: 12,
                              offset: const Offset(0, 8),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: widget.height,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 70),
                  curve: Curves.easeOut,
                  offset: _pressed ? Offset(0, depth / widget.height) : Offset.zero,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 70),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [faceTop, faceBottom],
                      ),
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      border: Border.all(
                        color: Colors.white.withOpacity(.48),
                        width: 1.2,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 4,
                            left: 8,
                            right: 8,
                            height: widget.height * .28,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(.20),
                                borderRadius: BorderRadius.circular(widget.borderRadius),
                              ),
                            ),
                          ),
                          Padding(
                            padding: widget.padding,
                            child: Center(child: widget.child),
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
