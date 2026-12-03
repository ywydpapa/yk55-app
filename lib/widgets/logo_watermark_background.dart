import 'dart:math' as math;
import 'package:flutter/material.dart';

class LogoWatermarkBackground extends StatelessWidget {
  final Widget child;
  final double opacity;

  const LogoWatermarkBackground({
    super.key,
    required this.child,
    this.opacity = 0.10,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final minSide = math.min(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                final logoSize = minSide * 0.8;

                return Center(
                  child: Opacity(
                    opacity: opacity,
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: logoSize,
                      height: logoSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        child,
      ],
    );
  }
}
