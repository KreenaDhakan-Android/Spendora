import 'package:flutter/material.dart';
import 'package:spendora/utils/app_colors.dart';
import '../onboarding_screen/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Loading dots (repeats)
  late AnimationController _controller;

  // Entrance animation (plays once)
  late AnimationController _entranceController;

  // Wallet + badges floating animation (repeats up and down)
  late AnimationController _floatController;

  // Ripple rings animation (repeats)
  late AnimationController _pulseController;

  late Animation<double> _walletScale;
  late Animation<double> _walletFade;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;
  late Animation<double> _float;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _walletScale = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _walletFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    _textFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _float = Tween<double>(begin: 0, end: -12).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _entranceController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Widget loadingDot(int index) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double progress =
        (_controller.value * 3 - index).clamp(0.0, 1.0);

        return Opacity(
          opacity: 0.3 + (progress * 0.7),
          child: Transform.translate(
            offset: Offset(0, -5 * progress),
            child: child,
          ),
        );
      },
      child: Container(
        height: 10,
        width: 10,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: const BoxDecoration(
          color: AppColors.primaryPurple,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _decorCircle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  // Expanding ripple ring around the wallet
  Widget _ripple(double maxSize, double phase) {
    final t = (_pulseController.value + phase) % 1.0;
    final scale = 0.55 + (0.45 * t);
    final opacity = (1 - t) * 0.35;

    return Opacity(
      opacity: opacity,
      child: Container(
        height: maxSize * scale,
        width: maxSize * scale,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primaryPurple,
            width: 2,
          ),
        ),
      ),
    );
  }

  // Small floating badge around the wallet
  Widget _badge({
    required IconData icon,
    required Color color,
    required Alignment alignment,
    required double direction,
    double size = 44,
  }) {
    return Align(
      alignment: alignment,
      child: Transform.translate(
        offset: Offset(0, _float.value * direction),
        child: Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(icon, color: color, size: size * 0.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final height = screenSize.height;
    final heroSize = width * 0.8;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.white,
              AppColors.lightCardBackground,
              AppColors.lightPurple,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -width * 0.2,
              right: -width * 0.2,
              child: _decorCircle(
                width * 0.6,
                AppColors.primaryPurple.withOpacity(0.10),
              ),
            ),
            Positioned(
              top: height * 0.12,
              left: -width * 0.15,
              child: _decorCircle(
                width * 0.32,
                AppColors.primaryPurple.withOpacity(0.07),
              ),
            ),
            Positioned(
              top: height * 0.05,
              left: width * 0.18,
              child: _decorCircle(
                width * 0.05,
                AppColors.primaryPurple.withOpacity(0.18),
              ),
            ),
            Positioned(
              bottom: -width * 0.25,
              left: -width * 0.2,
              child: _decorCircle(
                width * 0.7,
                AppColors.deepPurple.withOpacity(0.08),
              ),
            ),
            Positioned(
              bottom: height * 0.18,
              right: -width * 0.1,
              child: _decorCircle(
                width * 0.26,
                AppColors.primaryPurple.withOpacity(0.08),
              ),
            ),
            Positioned(
              bottom: height * 0.3,
              right: width * 0.12,
              child: _decorCircle(
                width * 0.04,
                AppColors.deepPurple.withOpacity(0.16),
              ),
            ),

            // Center content
            SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Wallet hero: ripples + glow + wallet + floating badges
                    AnimatedBuilder(
                      animation: Listenable.merge([
                        _entranceController,
                        _floatController,
                        _pulseController,
                      ]),
                      builder: (context, _) {
                        return Opacity(
                          opacity: _walletFade.value,
                          child: Transform.scale(
                            scale: _walletScale.value,
                            child: SizedBox(
                              height: heroSize,
                              width: heroSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // ripple rings
                                  _ripple(heroSize, 0.0),
                                  _ripple(heroSize, 0.5),

                                  // outer glow
                                  Container(
                                    height: width * 0.64,
                                    width: width * 0.64,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppColors.primaryPurple
                                              .withOpacity(0.32),
                                          AppColors.primaryPurple
                                              .withOpacity(0.0),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // inner circle
                                  Container(
                                    height: width * 0.46,
                                    width: width * 0.46,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.white,
                                          AppColors.lightPurple
                                              .withOpacity(0.8),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      border: Border.all(
                                        color: AppColors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.deepPurple
                                              .withOpacity(0.22),
                                          blurRadius: 28,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // wallet image (floating)
                                  Transform.translate(
                                    offset: Offset(0, _float.value),
                                    child: Image.asset(
                                      'assets/images/wallet_image.png',
                                      height: width * 0.34,
                                      fit: BoxFit.contain,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Icon(
                                          Icons.account_balance_wallet_rounded,
                                          size: width * 0.28,
                                          color: AppColors.deepPurple,
                                        );
                                      },
                                    ),
                                  ),

                                  // floating badges
                                  _badge(
                                    icon: Icons.trending_up_rounded,
                                    color: AppColors.incomeGreen,
                                    alignment: const Alignment(-0.88, -0.5),
                                    direction: 1.0,
                                  ),
                                  _badge(
                                    icon: Icons.savings_rounded,
                                    color: AppColors.primaryPurple,
                                    alignment: const Alignment(0.88, -0.62),
                                    direction: -0.8,
                                    size: 48,
                                  ),
                                  _badge(
                                    icon: Icons.monetization_on_rounded,
                                    color: AppColors.warningOrange,
                                    alignment: const Alignment(0.8, 0.62),
                                    direction: 1.2,
                                    size: 40,
                                  ),
                                  _badge(
                                    icon: Icons.pie_chart_rounded,
                                    color: AppColors.travelColor,
                                    alignment: const Alignment(-0.78, 0.66),
                                    direction: -1.0,
                                    size: 40,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: height * 0.015),

                    // App name + tagline
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (bounds) =>
                                  const LinearGradient(
                                    colors: [
                                      AppColors.darkPurple,
                                      AppColors.primaryPurple,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ).createShader(bounds),
                              child: Text(
                                'Spendora',
                                style: TextStyle(
                                  fontSize:
                                  (width * 0.115).clamp(36.0, 52.0),
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: AppColors.cardBorder,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: AppColors.shadow,
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 15,
                                    color: AppColors.warningOrange,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Spend Smarter. Save Better.',
                                    style: TextStyle(
                                      fontSize: (width * 0.036)
                                          .clamp(13.0, 16.0),
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepPurple,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Loading dots + footer text
            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _textFade,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        loadingDot(0),
                        loadingDot(1),
                        loadingDot(2),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Smart money management',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: AppColors.lightText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}