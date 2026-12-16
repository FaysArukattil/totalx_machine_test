import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// visionOS-inspired thick 3D glass Total-X badge loader with a continuous
/// 3D spin and integrated gradual specular shine.
class AppLoader extends StatefulWidget {
  const AppLoader({
    super.key,
    this.size = 48,
    this.color = AppColors.accent,
  });

  final double size;
  final Color color;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final badgeH = s * 0.72;
    final badgeW = badgeH * 0.68;
    final maxThickness = s * 0.22;

    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          final t = _controller.value;

          // Single continuous 360-degree 3D spin
          final angle = t * math.pi * 2;
          final sinA = math.sin(angle);
          final cosA = math.cos(angle);
          final facingFactor = cosA.abs();
          final isBack = angle > math.pi / 2 && angle < (3 * math.pi / 2);

          // Gradual specular shine integrated smoothly across the spin
          final shimmerPos = -1.3 + t * 2.6;
          final depthOffset = -sinA * maxThickness;
          final scale = 1.0 + 0.05 * sinA.abs();

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.004)
            ..rotateX(-0.08 * sinA.abs())
            ..rotateY(angle)
            ..scaleByDouble(scale, scale, 1.0, 1.0);

          const edgeSlices = 6;

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform(
                alignment: Alignment.center,
                transform: transform,
                child: SizedBox(
                  width: badgeW + maxThickness * 1.4,
                  height: badgeH,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Thick 3D frosted glass slab edge
                      if (sinA.abs() > 0.02)
                        for (int i = edgeSlices; i >= 1; i--)
                          Transform.translate(
                            offset: Offset(depthOffset * (i / edgeSlices), 0),
                            child: ClipPath(
                              clipper: _BadgeClipper(),
                              child: Container(
                                width: badgeW,
                                height: badgeH,
                                color: Color.lerp(
                                  const Color(0xFFB5A400),
                                  const Color(0xFFFFF799),
                                  i / edgeSlices,
                                )!
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                      // Main visionOS frosted glass face
                      Container(
                        width: badgeW,
                        height: badgeH,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF2E500)
                                  .withValues(alpha: 0.24 * facingFactor),
                              blurRadius: s * 0.2,
                              spreadRadius: -s * 0.04,
                            ),
                          ],
                        ),
                        child: ClipPath(
                          clipper: _BadgeClipper(),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        const Color(0xFFFFF44F).withValues(
                                          alpha: 0.75 + 0.15 * facingFactor,
                                        ),
                                        const Color(0xFFF2E500).withValues(
                                          alpha: 0.62 + 0.16 * facingFactor,
                                        ),
                                        const Color(0xFFD4C200).withValues(
                                          alpha: 0.5 + 0.14 * facingFactor,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.center,
                                      colors: [
                                        Colors.white.withValues(alpha: 0.35),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: isBack
                                        ? Matrix4.rotationY(math.pi)
                                        : Matrix4.identity(),
                                    child: Text(
                                      'X',
                                      style: TextStyle(
                                        color: const Color(0xFF100E09)
                                            .withValues(alpha: 0.92),
                                        fontSize: badgeH * 0.66,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                                // Continuous gradual shine sweeping across the glass
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment(shimmerPos - 0.45, -1),
                                      end: Alignment(shimmerPos + 0.45, 1),
                                      colors: [
                                        Colors.white.withValues(alpha: 0.0),
                                        Colors.white.withValues(
                                          alpha: 0.65 * facingFactor,
                                        ),
                                        Colors.white.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  painter: _GlassRimPainter(
                                    strokeWidth: (s * 0.035).clamp(0.8, 1.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: s * 0.05),
              Container(
                width: (badgeW * (0.35 + 0.55 * facingFactor))
                    .clamp(4.0, badgeW),
                height: (s * 0.06).clamp(2.0, 4.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(s),
                  color: Colors.black.withValues(
                    alpha: (0.08 + 0.1 * facingFactor).clamp(0.0, 0.25),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Path _badgePath(Size size) {
  return Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.78)
    ..lineTo(0, size.height)
    ..close();
}

class _BadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _badgePath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({required this.strokeWidth});

  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _badgePath(size);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.85),
          Colors.white.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.55),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GlassRimPainter oldDelegate) =>
      oldDelegate.strokeWidth != strokeWidth;
}
