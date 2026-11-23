import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import 'package:spendora/screens/authentication/auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  // Fade + slide-up entrance animation
  Widget _fadeSlide({required Widget child, int index = 0}) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index * 150)),
      curve: Curves.easeOutCubic,
      builder: (context, value, builtChild) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: builtChild,
          ),
        );
      },
      child: child,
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

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final width = screenSize.width;
    final height = screenSize.height;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.white,
              AppColors.background,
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
              top: -width * 0.22,
              right: -width * 0.2,
              child: _decorCircle(
                width * 0.62,
                AppColors.primaryPurple.withOpacity(0.10),
              ),
            ),
            Positioned(
              top: height * 0.22,
              left: -width * 0.14,
              child: _decorCircle(
                width * 0.3,
                AppColors.primaryPurple.withOpacity(0.07),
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
              bottom: height * 0.2,
              right: -width * 0.1,
              child: _decorCircle(
                width * 0.24,
                AppColors.primaryPurple.withOpacity(0.08),
              ),
            ),

            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenSize.width * 0.06,
                ),
                child: Column(
                  children: [
                    SizedBox(height: screenSize.height * 0.015),

                    // Onboarding Image with glow
                    _fadeSlide(
                      index: 0,
                      child: SizedBox(
                        height: screenSize.height * 0.49,
                        width: screenSize.width,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: width * 0.78,
                              width: width * 0.78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.primaryPurple.withOpacity(0.22),
                                    AppColors.primaryPurple.withOpacity(0.0),
                                  ],
                                ),
                              ),
                            ),
                            Image.asset(
                              'assets/images/onboarding_image.png',
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.015),

                    // Heading
                    _fadeSlide(
                      index: 1,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Track Your\n',
                              style: TextStyle(color: AppColors.darkPurple),
                            ),
                            TextSpan(
                              text: 'Expenses Easily',
                              style: TextStyle(
                                color: AppColors.primaryPurple,
                                shadows: [
                                  Shadow(
                                    color: AppColors.primaryPurple
                                        .withOpacity(0.25),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize:
                          (screenSize.width * 0.075).clamp(22.0, 30.0),
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.018),

                    // Subtitle
                    _fadeSlide(
                      index: 2,
                      child: Text(
                        'Keep your spending under\ncontrol with Spendora.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize:
                          (screenSize.width * 0.038).clamp(13.0, 16.0),
                          color: AppColors.secondaryText,
                          height: 1.4,
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Get Started Button
                    _fadeSlide(
                      index: 3,
                      child: Container(
                        height: screenSize.height * 0.065,
                        width: screenSize.width * 0.85,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.darkPurple,
                              AppColors.buttonPrimary,
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.deepPurple.withOpacity(0.35),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AuthScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.transparent,
                            shadowColor: AppColors.transparent,
                            foregroundColor: AppColors.whiteText,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Get Started',
                                style: TextStyle(
                                  fontSize: (screenSize.width * 0.042)
                                      .clamp(14.0, 17.0),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: screenSize.width * 0.025),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: screenSize.height * 0.035),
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