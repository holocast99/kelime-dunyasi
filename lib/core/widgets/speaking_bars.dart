import 'dart:math' as math;

import 'package:flutter/material.dart';

class SpeakingBars extends StatefulWidget {
  const SpeakingBars({
    super.key,
    this.color = Colors.white,
    this.height = 26,
    this.barCount = 4,
    this.active = true,
  });

  final Color color;
  final double height;
  final int barCount;
  final bool active;

  @override
  State<SpeakingBars> createState() => _SpeakingBarsState();
}

class _SpeakingBarsState extends State<SpeakingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.height * 1.5,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.barCount; i++)
                Container(
                  width: math.max(3, widget.height * .16),
                  height: widget.height *
                      (0.35 +
                          0.55 *
                              (0.5 +
                                  0.5 *
                                      math.sin(
                                        (_controller.value * 2 * math.pi) +
                                            i * 1.2,
                                      ))),
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
