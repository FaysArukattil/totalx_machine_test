import 'dart:async';

import 'package:flutter/material.dart';

import '../../app.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  static const _brandYellow = Color(0xFFF2E500);

  late final AnimationController _controller;
  late final Animation<double> _wordOpacity;
  late final Animation<Offset> _wordSlide;
  late final Animation<double> _badgeScale;
  late final Animation<double> _badgeOpacity;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _loaderProgress;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _wordOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _wordSlide = Tween<Offset>(
      begin: const Offset(-0.12, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    ));

    _badgeScale = Tween<double>(begin: 0.4, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.65, curve: Curves.easeOutBack),
    ));
    _badgeOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.22, 0.5, curve: Curves.easeIn),
    );

    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.85, curve: Curves.easeOut),
    );

    _loaderProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 1.0, curve: Curves.easeInOutCubic),
    );

    _controller.forward();
    _navTimer = Timer(const Duration(milliseconds: 2100), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => const AuthGate(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SlideTransition(
                        position: _wordSlide,
                        child: FadeTransition(
                          opacity: _wordOpacity,
                          child: const Text(
                            'TOTAL-',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 3.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      FadeTransition(
                        opacity: _badgeOpacity,
                        child: ScaleTransition(
                          scale: _badgeScale,
                          child: ClipPath(
                            clipper: _SplashBadgeClipper(),
                            child: Container(
                              color: _brandYellow,
                              padding:
                                  const EdgeInsets.fromLTRB(12, 6, 12, 10),
                              child: const Text(
                                'X',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  height: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FadeTransition(
                    opacity: _taglineOpacity,
                    child: const Text(
                      'INNOVATE. ELEVATE. SUCCEED',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 48),
              child: SizedBox(
                width: 140,
                height: 3,
                child: AnimatedBuilder(
                  animation: _loaderProgress,
                  builder: (_, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: _loaderProgress.value,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation(_brandYellow),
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

class _SplashBadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.78)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
