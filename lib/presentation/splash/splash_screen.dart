import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/auth_local_datasource.dart';
import '../../injection.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _owlController;
  late Animation<double> _owlScale;
  late Animation<double> _owlBounce;

  late AnimationController _textController;
  late Animation<double> _textOpacity;
  late Animation<Offset> _textSlide;

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  late AnimationController _blinkController;
  late Animation<double> _blinkAnimation;

  @override
  void initState() {
    super.initState();

    // Owl entrance: scale up with elastic bounce
    _owlController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _owlScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _owlController, curve: Curves.elasticOut),
    );
    _owlBounce = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -20), weight: 30),
      TweenSequenceItem(tween: Tween(begin: -20, end: 0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0, end: -8), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -8, end: 0), weight: 20),
    ]).animate(CurvedAnimation(parent: _owlController, curve: Curves.easeInOut));

    // Text fade in and slide up
    _textController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeIn),
    );
    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _textController, curve: Curves.easeOut));

    // Glow pulse behind the owl
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Blinking
    _blinkController = AnimationController(
      duration: const Duration(milliseconds: 180),
      vsync: this,
    );
    _blinkAnimation = Tween<double>(begin: 1.0, end: 0.1).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );

    _startAnimations();
  }

  void _startAnimations() async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    _owlController.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    _textController.forward();
    _glowController.repeat(reverse: true);

    // Start blinking loop
    _startBlinking();

    // Navigate after splash — check if user is already logged in
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    final auth = sl<AuthLocalDatasource>();
    if (auth.isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      Navigator.of(context).pushReplacementNamed('/auth');
    }
  }

  void _startBlinking() async {
    while (mounted) {
      await Future.delayed(Duration(milliseconds: 2000 + (DateTime.now().millisecond % 1000)));
      if (!mounted) return;
      await _blinkController.forward();
      if (!mounted) return;
      await _blinkController.reverse();
    }
  }

  @override
  void dispose() {
    _owlController.dispose();
    _textController.dispose();
    _glowController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _owlController,
            _textController,
            _glowController,
            _blinkController,
          ]),
          builder: (context, child) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Owl mascot with glow
                Transform.translate(
                  offset: Offset(0, _owlBounce.value),
                  child: Transform.scale(
                    scale: _owlScale.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Glow circle behind owl
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryGreen
                                    .withValues(alpha: _glowAnimation.value),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        // The owl
                        _buildSplashOwl(_blinkAnimation.value),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // App name
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        const Text(
                          'LingoOwl',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Learn languages the fun way!',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                // Loading indicator
                FadeTransition(
                  opacity: _textOpacity,
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryGreen.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSplashOwl(double blinkValue) {
    const Color owlBody = Color(0xFF58CC02);
    const Color owlBodyDark = Color(0xFF4BAC00);
    const Color owlBelly = Color(0xFFA8E86C);
    const Color owlBeak = Color(0xFFFF9600);

    return SizedBox(
      width: 140,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Body
          Positioned(
            top: 14,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [owlBody, owlBodyDark],
                ),
                boxShadow: [
                  BoxShadow(
                    color: owlBody.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          // Belly
          Positioned(
            top: 72,
            child: Container(
              width: 64,
              height: 50,
              decoration: BoxDecoration(
                color: owlBelly,
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          // Left ear
          Positioned(
            top: 0,
            left: 16,
            child: Transform.rotate(
              angle: -0.3,
              child: Container(
                width: 26,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [owlBodyDark, owlBody],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
              ),
            ),
          ),
          // Right ear
          Positioned(
            top: 0,
            right: 16,
            child: Transform.rotate(
              angle: 0.3,
              child: Container(
                width: 26,
                height: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [owlBodyDark, owlBody],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
              ),
            ),
          ),
          // Eyes
          Positioned(
            top: 38,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSplashEye(blinkValue),
                const SizedBox(width: 12),
                _buildSplashEye(blinkValue),
              ],
            ),
          ),
          // Beak
          Positioned(
            top: 76,
            child: CustomPaint(
              size: const Size(24, 16),
              painter: _SplashBeakPainter(owlBeak),
            ),
          ),
          // Left wing
          Positioned(
            top: 64,
            left: 4,
            child: Transform.rotate(
              angle: 0.25,
              child: Container(
                width: 22,
                height: 40,
                decoration: BoxDecoration(
                  color: owlBodyDark,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Right wing
          Positioned(
            top: 64,
            right: 4,
            child: Transform.rotate(
              angle: -0.25,
              child: Container(
                width: 22,
                height: 40,
                decoration: BoxDecoration(
                  color: owlBodyDark,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Feet
          Positioned(
            bottom: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 10,
                  decoration: BoxDecoration(
                    color: owlBeak,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  width: 24,
                  height: 10,
                  decoration: BoxDecoration(
                    color: owlBeak,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplashEye(double openAmount) {
    final clamped = openAmount.clamp(0.15, 1.0);
    return Container(
      width: 32,
      height: 32 * clamped,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: clamped > 0.5 ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: clamped <= 0.5 ? BorderRadius.circular(16) : null,
        border: Border.all(color: const Color(0xFF4BAC00), width: 3),
      ),
      child: clamped > 0.5
          ? Center(
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF1A1A2E),
                ),
                child: Align(
                  alignment: const Alignment(0.35, -0.35),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _SplashBeakPainter extends CustomPainter {
  final Color color;
  _SplashBeakPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
