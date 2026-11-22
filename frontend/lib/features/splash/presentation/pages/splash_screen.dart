import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/storage/secure_storage_service.dart';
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
              final isBusiness =
                  state.user?.account.roles.contains('BUSINESS') ?? false;
              if (isBusiness) {
                context.go('/business/dashboard');
              } else {
                context.go('/home');
              }
            } else {
              context.go('/onboarding');
            }
          }
        },
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: Colors.white,
            body: Stack(
              fit: StackFit.expand,
              children: [
                // Clean Light Brand Background
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFFFFFFF),
                        Color(0xFFFFFDF7),
                        Color(0xFFFFF8E1),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

                // Golden-Yellow Bottom Wave (matches NearSpot logo swoop)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: CustomPaint(
                    painter: _BottomWavePainter(),
                    size: Size(100.w, 13.h),
                  ),
                ),

                // Subtle Orbit Ring around branding
                Center(
                  child: AnimatedBuilder(
                    animation: _orbitController,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _OrbitPainter(
                          progress: _orbitController.value,
                          accentColor: const Color(0xFFFFC107),
                        ),
                        size: Size(76.w, 76.w),
                      );
                    },
                  ),
                ),

                // Soft Warm Ambient Glow behind logo
                Center(
                  child: AnimatedBuilder(
                    animation: _glowAnim,
                    builder: (context, child) => Container(
                      width: 50.w,
                      height: 50.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFD000).withValues(alpha: _glowAnim.value * 0.35),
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
                          // NearSpot App Logo
                          Container(
                            width: 30.w,
                            height: 30.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0D2137).withValues(alpha: 0.12),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                                BoxShadow(
                                  color: const Color(0xFFFFC107).withValues(alpha: 0.22),
                                  blurRadius: 24,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: Transform.scale(
                                scale: 1.08,
                                child: Image.asset(
                                  'assets/app-logo/app-logo.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 2.8.h),

                          // Two-Tone NearSpot Wordmark matching logo
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 25.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.4,
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Near',
                                  style: TextStyle(color: Color(0xFF0D2137)),
                                ),
                                TextSpan(
                                  text: 'Spot',
                                  style: TextStyle(color: Color(0xFFE10B17)),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 1.2.h),

                          // Subtitle Tagline
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFC107).withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              'DISCOVER NEARBY SPOTS & OFFERS',
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: const Color(0xFF0D2137).withValues(alpha: 0.8),
                                letterSpacing: 1.3,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Progress Bar & Loading Message (above golden wave)
                Positioned(
                  bottom: 11.h,
                  left: 0,
                  right: 0,
                  child: FadeTransition(
                    opacity: _logoFade,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: BlocBuilder<AppInitBloc, AppInitState>(
                        builder: (context, state) {
                          String msg = 'Finding nearby spots & offers...';
                          if (state is AppInitInProgress) msg = state.stepMessage;
                          if (state is AppInitSuccess) msg = 'Ready to explore!';

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _ShimmerBar(
                                shimmerController: _shimmerController,
                                barAnim: _barAnim,
                              ),
                              SizedBox(height: 1.6.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _PulsingDots(
                                    controller: _dotController,
                                    color: const Color(0xFFE10B17),
                                  ),
                                  SizedBox(width: 2.5.w),
                                  Text(
                                    msg,
                                    style: TextStyle(
                                      color: const Color(0xFF0D2137).withValues(alpha: 0.72),
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3,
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
      ..color = const Color(0xFF0D2137).withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, trackPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: 0.75),
          const Color(0xFFE10B17).withValues(alpha: 0.45),
          accentColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 0.7, 1.0],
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

class _BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.85,
        size.width,
        size.height * 0.15,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFD000), Color(0xFFFFB800)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BottomWavePainter old) => false;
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
            height: 4.5,
            width: totalW,
            decoration: BoxDecoration(
              color: const Color(0xFF0D2137).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              children: [
                Container(
                  width: filledW,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE10B17), Color(0xFFFFC107)],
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
