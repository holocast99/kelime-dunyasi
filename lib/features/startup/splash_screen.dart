import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/toy_button.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.status,
    this.error,
    this.onRetry,
  });

  final String status;
  final String? error;
  final VoidCallback? onRetry;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();
  late final AnimationController _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  static const _letters = ['K', 'E', 'L', 'İ', 'M', 'E'];
  static const _colors = [
    (Color(0xFFFFE39A), Color(0xFFE8B94D)),
    (Color(0xFFFFC9A9), Color(0xFFE39A70)),
    (Color(0xFFB8F1DA), Color(0xFF77D2B7)),
    (Color(0xFFC5E0FF), Color(0xFF82B5EF)),
    (Color(0xFFDED2FF), Color(0xFFAA94EF)),
    (Color(0xFFFFC9DF), Color(0xFFEE9AB8)),
  ];

  @override
  void dispose() {
    _entrance.dispose();
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF293453), Color(0xFF171E33)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -size.height * .18,
              right: -size.width * .12,
              child: _Glow(color: AppColors.coral, size: size.shortestSide * .9),
            ),
            Positioned(
              bottom: -size.height * .2,
              left: -size.width * .12,
              child: _Glow(color: AppColors.mint, size: size.shortestSide * .8),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ÇOCUKLAR İÇİN',
                          style: AppType.label(
                            11,
                            color: Colors.white.withOpacity(.44),
                            letterSpacing: 3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final tile = math.min(
                              72.0,
                              (constraints.maxWidth - 5 * 10) / 6,
                            );
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < _letters.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 10),
                                  _SplashTile(
                                    letter: _letters[i],
                                    face: _colors[i].$1,
                                    base: _colors[i].$2,
                                    size: tile,
                                    animation: CurvedAnimation(
                                      parent: _entrance,
                                      curve: Interval(
                                        0.08 * i,
                                        math.min(1, 0.48 + 0.08 * i),
                                        curve: Curves.easeOutBack,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'DÜNYASI',
                          style: AppType.display(
                            38,
                            color: Colors.white,
                            weight: FontWeight.w800,
                            letterSpacing: 4,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'İngilizce • Türkçe Sözlük',
                          style: AppType.body(
                            14,
                            color: Colors.white.withOpacity(.6),
                            weight: FontWeight.w700,
                            letterSpacing: .3,
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (widget.error != null)
                          _ErrorBox(
                            message: widget.error!,
                            onRetry: widget.onRetry,
                          )
                        else
                          _Status(
                            status: widget.status,
                            dots: _dots,
                          ),
                        const SizedBox(height: 22),
                        Text(
                          'Reklamsız · Hesapsız · Çevrimdışı',
                          style: AppType.body(
                            10.5,
                            color: Colors.white.withOpacity(.32),
                            weight: FontWeight.w600,
                            letterSpacing: .5,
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
    );
  }
}

class _SplashTile extends StatelessWidget {
  const _SplashTile({
    required this.letter,
    required this.face,
    required this.base,
    required this.size,
    required this.animation,
  });

  final String letter;
  final Color face;
  final Color base;
  final double size;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final depth = size * .10;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final value = animation.value;
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * -52),
            child: Transform.scale(
              scale: .78 + value * .22,
              child: SizedBox(
                width: size,
                height: size + depth,
                child: Stack(
                  children: [
                    Positioned(
                      top: depth,
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(size * .27),
                          boxShadow: [
                            BoxShadow(
                              color: base.withOpacity(.3),
                              blurRadius: 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: size,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color.lerp(face, Colors.white, .3)!, face],
                          ),
                          borderRadius: BorderRadius.circular(size * .27),
                          border: Border.all(
                            color: Colors.white.withOpacity(.55),
                            width: 1.1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            letter,
                            style: AppType.display(
                              size * .54,
                              color: AppColors.ink,
                              weight: FontWeight.w800,
                              height: .9,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.status, required this.dots});

  final String status;
  final Animation<double> dots;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 18,
          width: 46,
          child: AnimatedBuilder(
            animation: dots,
            builder: (context, _) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < 3; i++)
                    Transform.translate(
                      offset: Offset(
                        0,
                        -3 *
                            math.max(
                              0,
                              math.sin((dots.value * 2 * math.pi) + i * 1.2),
                            ),
                      ),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: [AppColors.coral, AppColors.sun, AppColors.mint][i],
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Text(
          status,
          textAlign: TextAlign.center,
          style: AppType.body(
            13,
            color: Colors.white.withOpacity(.62),
            weight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(.12)),
      ),
      child: Column(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.sun, size: 30),
          const SizedBox(height: 8),
          Text(
            'Sözlük açılamadı',
            style: AppType.display(22, color: Colors.white),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppType.body(11.5, color: Colors.white.withOpacity(.55), height: 1.35),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            ToyButton(
              onPressed: onRetry,
              height: 48,
              color: AppColors.coral,
              baseColor: AppColors.coralDeep,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 7),
                  Text(
                    'TEKRAR DENE',
                    style: AppType.label(11, color: Colors.white, letterSpacing: .8),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withOpacity(.18), color.withOpacity(0)],
          ),
        ),
      ),
    );
  }
}
