import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color = AppColors.surface,
    this.borderRadius = AppRadii.card,
    this.border = true,
    this.shadows = AppShadows.card,
    this.gradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double borderRadius;
  final bool border;
  final List<BoxShadow>? shadows;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border
            ? Border.all(color: Colors.white.withOpacity(.8), width: 1.3)
            : null,
        boxShadow: shadows,
      ),
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.color = AppColors.coral,
    this.icon,
  });

  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 7),
        ] else ...[
          Container(
            width: 16,
            height: 5,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          text.toUpperCase(),
          style: AppType.label(12, color: color, letterSpacing: 1.5),
        ),
      ],
    );
  }
}

class TinyBadge extends StatelessWidget {
  const TinyBadge(
    this.text, {
    super.key,
    this.color = AppColors.mint,
    this.textColor = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  final String text;
  final Color color;
  final Color textColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: AppType.label(10, color: textColor, letterSpacing: .8),
      ),
    );
  }
}

class GradientPageBackground extends StatelessWidget {
  const GradientPageBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.pageGradient,
        ),
      ),
      child: child,
    );
  }
}
