import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../providers/user_provider.dart';
import '../providers/favorites_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _floatController;
  late AnimationController _ringController;
  late AnimationController _progressController;
  late AnimationController _dotController;
  late AnimationController _skeletonController;

  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _floatAnimation;
  late Animation<double> _ringAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _skeletonAnimation;

  @override
  void initState() {
    super.initState();

    // Fade in animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    // Float animation for logo
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: 0.0, end: -10.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    // Ring pulse animation
    _ringController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _ringAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeInOut),
    );

    // Progress bar animation
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    // Dot bounce animation
    _dotController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    )..repeat();

    // Skeleton shimmer animation
    _skeletonController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _skeletonAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(parent: _skeletonController, curve: Curves.easeInOut),
    );

    // Start animations
    _fadeController.forward();
    _progressController.forward();

    // Defer session check to avoid setState-during-build from UserProvider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSessionAndNavigate();
    });
  }

  Future<void> _checkSessionAndNavigate() async {
    // Give animations time to play (minimum 2 seconds)
    final sessionFuture = context.read<UserProvider>().tryRestoreSession();
    final delayFuture = Future.delayed(const Duration(milliseconds: 2500));

    // Wait for both the session check and the minimum delay
    final results = await Future.wait([sessionFuture, delayFuture]);
    final hasSession = results[0] as bool;

    if (mounted) {
      if (hasSession) {
        // Load favorites in background after session restored
        context.read<FavoritesProvider>().loadFavorites();
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatController.dispose();
    _ringController.dispose();
    _progressController.dispose();
    _dotController.dispose();
    _skeletonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.turfGreen, AppColors.evergreen],
          ),
        ),
        child: Stack(
          children: [
            // Animated background shapes
            ..._buildBackgroundShapes(),
            // Main content
            SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _fadeController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Transform.translate(
                        offset: Offset(0, _slideAnimation.value),
                        child: child,
                      ),
                    );
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 40),
                        // Logo with rings
                        _buildLogoSection(),
                        const SizedBox(height: 32),
                        // App name
                        _buildAppName(),
                        const SizedBox(height: 8),
                        // Tagline
                        _buildTagline(),
                        const SizedBox(height: 40),
                        // Loading section
                        _buildLoadingSection(),
                        const SizedBox(height: 24),
                        // Skeleton loader preview
                        _buildSkeletonLoader(),
                        const SizedBox(height: 40),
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

  List<Widget> _buildBackgroundShapes() {
    return [
      // Shape 1 - top right
      Positioned(
        top: -100,
        right: -100,
        child: _AnimatedShape(
          size: 300,
          color: AppColors.lightGold.withValues(alpha: 0.1),
          delay: 0,
        ),
      ),
      // Shape 2 - bottom left
      Positioned(
        bottom: -50,
        left: -50,
        child: _AnimatedShape(
          size: 200,
          color: AppColors.amberFlame.withValues(alpha: 0.08),
          delay: 2,
        ),
      ),
      // Shape 3 - middle left
      Positioned(
        top: MediaQuery.of(context).size.height * 0.5 - 75,
        left: -75,
        child: _AnimatedShape(
          size: 150,
          color: AppColors.lightGold.withValues(alpha: 0.12),
          delay: 4,
        ),
      ),
      // Shape 4 - bottom right
      Positioned(
        bottom: MediaQuery.of(context).size.height * 0.2,
        right: -80,
        child: _AnimatedShape(
          size: 250,
          color: AppColors.amberFlame.withValues(alpha: 0.06),
          delay: 1,
        ),
      ),
    ];
  }

  Widget _buildLogoSection() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: child,
        );
      },
      child: SizedBox(
        width: 240,
        height: 240,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _ringAnimation.value,
                  child: Opacity(
                    opacity: 0.4,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.lightGold,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Inner ring
            AnimatedBuilder(
              animation: _ringController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _ringAnimation.value,
                  child: Opacity(
                    opacity: 0.6,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.amberFlame,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // Logo image
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/assets/images/logo/daud_shit-removebg-preview.png',
                  width: 180,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppName() {
    return Text(
      'GO TAWI',
      style: GoogleFonts.montserrat(
        fontSize: 48,
        fontWeight: FontWeight.w800,
        color: AppColors.porcelain,
        letterSpacing: 2,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  Widget _buildTagline() {
    return Text(
      'DELICIOUS FOOD DELIVERED',
      style: GoogleFonts.montserrat(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AppColors.lightGold,
        letterSpacing: 3,
      ),
    );
  }

  Widget _buildLoadingSection() {
    return Column(
      children: [
        Text(
          'Loading your favorites...',
          style: GoogleFonts.montserrat(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.porcelain,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 20),
        // Progress bar
        Container(
          width: 200,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.porcelain.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progressAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.amberFlame, AppColors.lightGold],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.amberFlame.withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        // Loading dots
        _buildLoadingDots(),
      ],
    );
  }

  Widget _buildLoadingDots() {
    return AnimatedBuilder(
      animation: _dotController,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final value = ((_dotController.value + delay) % 1.0);
            final scale = value < 0.5 ? 0.8 + (value * 0.8) : 1.2 - ((value - 0.5) * 0.8);
            final opacity = value < 0.5 ? 0.5 + (value * 1.0) : 1.0 - ((value - 0.5) * 1.0);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity.clamp(0.5, 1.0),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: AppColors.amberFlame,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSkeletonLoader() {
    return AnimatedBuilder(
      animation: _skeletonController,
      builder: (context, child) {
        return Container(
          width: 280,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.porcelain.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.porcelain.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header skeleton
              Row(
                children: [
                  _buildSkeletonBox(48, 48, isCircle: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSkeletonBox(120, 14),
                        const SizedBox(height: 8),
                        _buildSkeletonBox(80, 10),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Content skeleton lines
              _buildSkeletonBox(double.infinity, 12),
              const SizedBox(height: 10),
              _buildSkeletonBox(200, 12),
              const SizedBox(height: 10),
              _buildSkeletonBox(160, 12),
              const SizedBox(height: 16),
              // Action skeleton
              Row(
                children: [
                  Expanded(child: _buildSkeletonBox(double.infinity, 36)),
                  const SizedBox(width: 12),
                  _buildSkeletonBox(36, 36),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSkeletonBox(double width, double height, {bool isCircle = false}) {
    return AnimatedBuilder(
      animation: _skeletonAnimation,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: isCircle ? null : BorderRadius.circular(6),
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.porcelain.withValues(alpha: 0.15),
                AppColors.lightGold.withValues(alpha: 0.3),
                AppColors.porcelain.withValues(alpha: 0.15),
              ],
              stops: [
                (_skeletonAnimation.value - 0.3).clamp(0.0, 1.0),
                _skeletonAnimation.value.clamp(0.0, 1.0),
                (_skeletonAnimation.value + 0.3).clamp(0.0, 1.0),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedShape extends StatefulWidget {
  final double size;
  final Color color;
  final int delay;

  const _AnimatedShape({
    required this.size,
    required this.color,
    required this.delay,
  });

  @override
  State<_AnimatedShape> createState() => _AnimatedShapeState();
}

class _AnimatedShapeState extends State<_AnimatedShape>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );

    Future.delayed(Duration(seconds: widget.delay), () {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value;
        final translateX = math.sin(value * math.pi * 2) * 20 - 10;
        final translateY = math.cos(value * math.pi * 2) * 30 - 15;
        final scale = 0.9 + (math.sin(value * math.pi * 2) * 0.1);
        final opacity = 0.4 + (math.sin(value * math.pi * 2) * 0.2);

        return Transform.translate(
          offset: Offset(translateX, translateY),
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity.clamp(0.3, 0.8),
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
