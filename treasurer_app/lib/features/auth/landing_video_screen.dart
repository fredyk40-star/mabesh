import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/theme/gmpc_theme.dart';
import 'login_screen.dart';

/// Plays the GMPC landing video (muted) for ~10 seconds, then transitions
/// to the login screen with a smooth slide/fade.
class LandingVideoScreen extends StatefulWidget {
  const LandingVideoScreen({super.key});

  @override
  State<LandingVideoScreen> createState() => _LandingVideoScreenState();
}

class _LandingVideoScreenState extends State<LandingVideoScreen>
    with SingleTickerProviderStateMixin {
  static const _hold = Duration(seconds: 10);

  VideoPlayerController? _controller;
  Timer? _timer;
  late final AnimationController _transition;
  late final Animation<double> _fadeOut;
  late final Animation<Offset> _slideOut;
  late final Animation<double> _contentFade;
  bool _leaving = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _transition = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeOut = CurvedAnimation(
      parent: _transition,
      curve: const Interval(0.0, 0.75, curve: Curves.easeInCubic),
    );
    _slideOut =
        Tween<Offset>(begin: Offset.zero, end: const Offset(0, -0.06)).animate(
          CurvedAnimation(
            parent: _transition,
            curve: const Interval(0.0, 1.0, curve: Curves.easeInOutCubic),
          ),
        );
    _contentFade = CurvedAnimation(
      parent: _transition,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _initVideo();
  }

  Future<void> _initVideo() async {
    // Never block login if the video hangs on a device/codec.
    _timer = Timer(const Duration(seconds: 12), _goToLogin);

    final controller = VideoPlayerController.asset('assets/video/landing.mp4');
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setVolume(0.0); // muted
      await controller.setLooping(false);
      await controller.play();
      if (!mounted) return;
      setState(() => _ready = true);
      // Keep the normal 10s hold from the moment video is ready.
      _timer?.cancel();
      _timer = Timer(_hold, _goToLogin);
    } catch (_) {
      // If video fails to load, don't block login.
      if (!mounted) return;
      _goToLogin();
    }
  }

  Future<void> _goToLogin() async {
    if (_leaving || !mounted) return;
    _leaving = true;
    _timer?.cancel();
    try {
      await _controller?.pause();
    } catch (_) {}
    if (!mounted) return;
    await _transition.forward();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _transition.dispose();
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: GmpcColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video
          if (_ready && _controller != null)
            SlideTransition(
              position: _slideOut,
              child: FadeTransition(
                opacity: ReverseAnimation(_fadeOut),
                child: FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: _controller!.value.size.width,
                    height: _controller!.value.size.height,
                    child: VideoPlayer(_controller!),
                  ),
                ),
              ),
            )
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    GmpcColors.primaryDark,
                    GmpcColors.primary,
                    Color(0xFF0A3D91),
                  ],
                ),
              ),
            ),

          // Dark overlay for contrast.
          FadeTransition(
            opacity: ReverseAnimation(_contentFade),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.20),
                    Colors.black.withValues(alpha: 0.10),
                    Colors.black.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                  stops: const [0.0, 0.35, 0.72, 1.0],
                ),
              ),
            ),
          ),

          // Content overlay
          SafeArea(
            child: FadeTransition(
              opacity: ReverseAnimation(_contentFade),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: TextButton(
                        onPressed: _goToLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.black.withValues(alpha: 0.22),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 92,
                      height: 92,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.volunteer_activism_rounded,
                                color: Colors.white,
                                size: 44,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'GMPC Welfare',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Gentil Ministry & Prayer Camp',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Caring for members. Managing welfare with trust.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: size.height * 0.08),
                    _CountdownBar(duration: _hold, active: _ready && !_leaving),
                    SizedBox(height: 10 + bottomPad * 0.1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownBar extends StatefulWidget {
  const _CountdownBar({required this.duration, required this.active});

  final Duration duration;
  final bool active;

  @override
  State<_CountdownBar> createState() => _CountdownBarState();
}

class _CountdownBarState extends State<_CountdownBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    if (widget.active) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant _CountdownBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
    if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return LinearProgressIndicator(
                  value: _controller.value,
                  minHeight: 4,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Loading...',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
