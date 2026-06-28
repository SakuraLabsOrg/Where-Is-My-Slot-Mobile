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

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AppInitBloc _appInitBloc;

  // Logo fade + slide
  late AnimationController _logoController;
  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;

  // Shimmer on the bar
  late AnimationController _shimmerController;

  // Dot pulse
  late AnimationController _dotController;

  // Subtle radial glow pulse
  late AnimationController _glowController;
  late Animation<double> _glowAnim;

  // Progress bar fill
  late AnimationController _barController;
  late Animation<double> _barAnim;

  // Particle ring rotation
  late AnimationController _orbitController;

  @override
  void initState() {
    super.initState();

    // Keep status bar transparent so splash fills edge-to-edge
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _appInitBloc = getIt<AppInitBloc>();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeOut);
    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero)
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
    _glowAnim = Tween<double>(begin: 0.08, end: 0.22).animate(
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
      Future.delayed(const Duration(milliseconds: 350), () {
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
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final isDark = brightness == Brightness.dark;

    // Theme-aware colors
    final bgColor = isDark ? const Color(0xFF0E0E10) : const Color(0xFFF5F5F8);
    final accentYellow = const Color(0xFFFACC15);
    final accentPurple = const Color(0xFF7C3AED);
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : const Color(0xFF6B7280);

    return BlocProvider.value(
      value: _appInitBloc,
      child: BlocListener<AppInitBloc, AppInitState>(
        listener: (context, state) async {
          if (state is AppInitSuccess) {
            if (!_barController.isCompleted) {
              await _barController.animateTo(1.0,
                  duration: const Duration(milliseconds: 400));
            }
            await Future.delayed(const Duration(milliseconds: 300));
            if (!context.mounted) return;
            final secureStorage = getIt<SecureStorageService>();
            final onboardingCompleted =
                await secureStorage.isOnboardingCompleted();
            if (!context.mounted) return;
            if (onboardingCompleted) {
              context.go('/home');
            } else {
              context.go('/onboarding');
            }
          }
        },
        child: Scaffold(
          backgroundColor: bgColor,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // ── Soft gradient bg ──────────────────────────────
              Container(
                decoration: BoxDecoration(
                  gradient: isDark
                      ? RadialGradient(
                          center: Alignment.topCenter,
                          radius: 1.2,
                          colors: [
                            accentPurple.withValues(alpha: 0.12),
                            bgColor,
                          ],
                        )
                      : RadialGradient(
                          center: Alignment.topCenter,
                          radius: 1.2,
                          colors: [
                            accentPurple.withValues(alpha: 0.06),
                            bgColor,
                          ],
                        ),
                ),
              ),

              // ── Animated orbit ring ───────────────────────────
              Center(
                child: AnimatedBuilder(
                  animation: _orbitController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _OrbitPainter(
                        progress: _orbitController.value,
                        isDark: isDark,
                        accentColor: accentYellow,
                      ),
                      size: Size(60.w, 60.w),
                    );
                  },
                ),
              ),

              // ── Centre radial glow ────────────────────────────
              Center(
                child: AnimatedBuilder(
                  animation: _glowAnim,
                  builder: (context, child) => Container(
                    width: 55.w,
                    height: 55.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accentPurple.withValues(alpha: _glowAnim.value),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ── Logo + app name ───────────────────────────────
              Center(
                child: FadeTransition(
                  opacity: _logoFade,
                  child: SlideTransition(
                    position: _logoSlide,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icon badge
                        Container(
                          width: 20.w,
                          height: 20.w,
                          decoration: BoxDecoration(
                            color: accentYellow,
                            borderRadius: BorderRadius.circular(18.sp),
                            boxShadow: [
                              BoxShadow(
                                color: accentYellow.withValues(alpha: 0.35),
                                blurRadius: 32,
                                spreadRadius: 4,
                              ),
                              BoxShadow(
                                color: accentPurple.withValues(alpha: 0.2),
                                blurRadius: 48,
                                spreadRadius: 8,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.local_parking_rounded,
                            color: Colors.black,
                            size: 25.sp,
                          ),
                        ),
                        SizedBox(height: 3.h),

                        // App name with gradient text
                        ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: isDark
                                ? [accentYellow, const Color(0xFFFFE066)]
                                : [accentPurple, const Color(0xFF9C5CF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ).createShader(bounds),
                          child: Text(
                            'Where Is My Slot',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        SizedBox(height: 1.2.h),

                        // Tagline
                        Text(
                          'Discover  •  Book  •  Navigate',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: textSecondary,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Bottom loader ─────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _logoFade,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 8.h),
                    child: BlocBuilder<AppInitBloc, AppInitState>(
                      builder: (context, state) {
                        String msg = 'Starting up...';
                        if (state is AppInitInProgress) msg = state.stepMessage;
                        if (state is AppInitSuccess) msg = 'Ready!';

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Shimmer progress bar
                            _ShimmerBar(
                              shimmerController: _shimmerController,
                              barAnim: _barAnim,
                              isDark: isDark,
                            ),
                            SizedBox(height: 2.5.h),

                            // Dot loader + status text
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _PulsingDots(
                                    controller: _dotController,
                                    color: isDark ? accentYellow : accentPurple),
                                SizedBox(width: 3.w),
                                Text(
                                  msg,
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontSize: 12.sp,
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Orbit ring painter — slow-spinning dashed ring with a bright arc segment
// ─────────────────────────────────────────────────────────────────────────────
class _OrbitPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  final Color accentColor;

  _OrbitPainter({
    required this.progress,
    required this.isDark,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Dim full circle
    final trackPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius, trackPaint);

    // Bright arc segment that rotates
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: 0.7),
          accentColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: GradientRotation(progress * math.pi * 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, arcPaint);

    // Small bright dot at leading edge
    final dotAngle = progress * math.pi * 2 - math.pi / 2;
    final dotX = center.dx + radius * math.cos(dotAngle);
    final dotY = center.dy + radius * math.sin(dotAngle);
    final dotPaint = Paint()
      ..color = accentColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(Offset(dotX, dotY), 3, dotPaint);
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer progress bar
// ─────────────────────────────────────────────────────────────────────────────
class _ShimmerBar extends StatelessWidget {
  final AnimationController shimmerController;
  final Animation<double> barAnim;
  final bool isDark;

  const _ShimmerBar({
    required this.shimmerController,
    required this.barAnim,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final barColor = isDark ? const Color(0xFFFACC15) : const Color(0xFF7C3AED);
    final barColorEnd = isDark ? const Color(0xFFEAB308) : const Color(0xFF9C5CF6);

    return AnimatedBuilder(
      animation: Listenable.merge([shimmerController, barAnim]),
      builder: (context, child) {
        final shimmerOffset = (shimmerController.value * 2) - 0.5;
        return LayoutBuilder(builder: (context, constraints) {
          final totalW = constraints.maxWidth;
          final filledW = totalW * barAnim.value;

          return Container(
            height: 3.5,
            width: totalW,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              children: [
                // Filled bar
                Container(
                  width: filledW,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      colors: [barColor, barColorEnd],
                    ),
                  ),
                ),
                // Shimmer sweep
                if (filledW > 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: filledW,
                      height: 3.5,
                      child: Transform.translate(
                        offset: Offset(shimmerOffset * filledW, 0),
                        child: FractionallySizedBox(
                          widthFactor: 0.35,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.0),
                                  Colors.white.withValues(alpha: 0.45),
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

// ─────────────────────────────────────────────────────────────────────────────
// Staggered pulsing dots
// ─────────────────────────────────────────────────────────────────────────────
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
