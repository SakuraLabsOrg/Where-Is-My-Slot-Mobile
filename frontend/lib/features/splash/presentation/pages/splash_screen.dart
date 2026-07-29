import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../bloc/app_init_bloc.dart';
import '../bloc/app_init_event.dart';
import '../bloc/app_init_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AppInitBloc _appInitBloc;

  late AnimationController _logoController;
  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;

  late AnimationController _shimmerController;
  late AnimationController _dotController;
  late AnimationController _glowController;
  late Animation<double> _glowAnim;

  late AnimationController _barController;
  late Animation<double> _barAnim;
  late AnimationController _orbitController;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _appInitBloc = getIt<AppInitBloc>();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeOut);
    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOut));

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.1, end: 0.35).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _barController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _barAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _barController, curve: Curves.easeInOut),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    Future.microtask(() {
      _logoController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _barController.forward();
      });
      _appInitBloc.add(AppInitStarted());
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _shimmerController.dispose();
    _dotController.dispose();
    _glowController.dispose();
    _barController.dispose();
    _orbitController.dispose();
    _appInitBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _appInitBloc,
      child: BlocListener<AppInitBloc, AppInitState>(
        listener: (context, state) async {
          if (state is AppInitSuccess) {
            if (!_barController.isCompleted) {
              await _barController.animateTo(1.0, duration: const Duration(milliseconds: 400));
            }
            await Future.delayed(const Duration(milliseconds: 300));
            if (!context.mounted) return;
            final secureStorage = getIt<SecureStorageService>();
            final onboardingCompleted = await secureStorage.isOnboardingCompleted();
            if (!context.mounted) return;
            if (onboardingCompleted) {
              context.go('/home');
            } else {
              context.go('/onboarding');
            }
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF090D16),
          body: Stack(
            fit: StackFit.expand,
            children: [
              // AI Futuristic Hero Image Background
              Image.asset(
                'assets/images/aether_splash_hero.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: const Color(0xFF090D16)),
              ),

              // Dark Vignette Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF090D16).withValues(alpha: 0.7),
                      const Color(0xFF090D16).withValues(alpha: 0.85),
                      const Color(0xFF090D16).withValues(alpha: 0.95),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // Orbit HUD Ring
              Center(
                child: AnimatedBuilder(
                  animation: _orbitController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _OrbitPainter(
                        progress: _orbitController.value,
                        accentColor: AppColors.accentYellow,
                      ),
                      size: Size(65.w, 65.w),
                    );
                  },
                ),
              ),

              // Glowing Ambient Core
              Center(
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (context, child) => Container(
                    width: 58.w,
                    height: 58.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AppColors.accentYellow.withValues(alpha: _glowAnim.value),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Main Branding Content
              Center(
                child: FadeTransition(
                  opacity: _logoFade,
                  child: SlideTransition(
                    position: _logoSlide,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Glassmorphic Parking Badge
                        Container(
                          padding: EdgeInsets.all(16.sp),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(24.sp),
                            border: Border.all(
                              color: AppColors.accentYellow.withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accentYellow.withValues(alpha: 0.3),
                                blurRadius: 36,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.local_parking_rounded,
                            color: AppColors.accentYellow,
                            size: 28.sp,
                          ),
                        ),
                        SizedBox(height: 2.5.h),

                        // Title with Glowing Shader
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [AppColors.accentYellow, Color(0xFFFFFBEB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds),
                          child: Text(
                            'Where Is My Slot',
                            style: TextStyle(
                              fontSize: 23.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        SizedBox(height: 1.h),

                        // Subtitle Tagline
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: Text(
                            'PROJECT AETHER ━ SPATIAL MOBILITY OS',
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              color: Colors.white70,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Progress Bar & Loading Message
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _logoFade,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 7.h),
                    child: BlocBuilder<AppInitBloc, AppInitState>(
                      builder: (context, state) {
                        String msg = 'Initializing Spatial Digital Twin...';
                        if (state is AppInitInProgress) msg = state.stepMessage;
                        if (state is AppInitSuccess) msg = 'Spatial Graph Ready!';

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ShimmerBar(
                              shimmerController: _shimmerController,
                              barAnim: _barAnim,
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _PulsingDots(controller: _dotController, color: AppColors.accentYellow),
                                SizedBox(width: 3.w),
                                Text(
                                  msg,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5.sp,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  final double progress;
  final Color accentColor;

  _OrbitPainter({required this.progress, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: 0.8),
          accentColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: GradientRotation(progress * math.pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, arcPaint);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.progress != progress;
}

class _ShimmerBar extends StatelessWidget {
  final AnimationController shimmerController;
  final Animation<double> barAnim;

  const _ShimmerBar({required this.shimmerController, required this.barAnim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([shimmerController, barAnim]),
      builder: (context, child) {
        final shimmerOffset = (shimmerController.value * 2) - 0.5;
        return LayoutBuilder(builder: (context, constraints) {
          final totalW = constraints.maxWidth;
          final filledW = totalW * barAnim.value;

          return Container(
            height: 4.0,
            width: totalW,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              children: [
                Container(
                  width: filledW,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [AppColors.accentYellow, Color(0xFFF59E0B)],
                    ),
                  ),
                ),
                if (filledW > 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: filledW,
                      height: 4.0,
                      child: Transform.translate(
                        offset: Offset(shimmerOffset * filledW, 0),
                        child: FractionallySizedBox(
                          widthFactor: 0.35,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: 0.6),
                                  Colors.white.withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        });
      },
    );
  }
}

class _PulsingDots extends StatelessWidget {
  final AnimationController controller;
  final Color color;

  const _PulsingDots({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = ((controller.value + i / 3.0) % 1.0);
            final scale = 0.55 + 0.65 * math.sin(t * math.pi).clamp(0.0, 1.0);
            final opacity = (0.3 + 0.7 * math.sin(t * math.pi)).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.5),
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: color,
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
}
