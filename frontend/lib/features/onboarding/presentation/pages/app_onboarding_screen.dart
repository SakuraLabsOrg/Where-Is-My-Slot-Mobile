import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/storage/secure_storage_service.dart';

class AppOnboardingScreen extends StatefulWidget {
  const AppOnboardingScreen({super.key});

  @override
  State<AppOnboardingScreen> createState() => _AppOnboardingScreenState();
}

class _AppOnboardingScreenState extends State<AppOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingSlide> _slides = [
    const OnboardingSlide(
      title: 'Explore Nearby Deals',
      description: 'Discover real-time flash sales and exclusive discounts from nearby stores in your city.',
      imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?auto=format&fit=crop&q=80&w=1000',
      color: Color(0xFF7C3AED),
    ),
    const OnboardingSlide(
      title: 'Crowdsourced Parking',
      description: 'Find active parking availability updates or submit live reports to earn contribution points.',
      imageUrl: 'https://images.unsplash.com/photo-1506015391300-4802dc74de2e?auto=format&fit=crop&q=80&w=1000',
      color: Color(0xFF22C55E),
    ),
    const OnboardingSlide(
      title: 'Grow Your Visibility',
      description: 'Transition into a business account, construct campaigns, and engage directly with local crowds.',
      imageUrl: 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?auto=format&fit=crop&q=80&w=1000',
      color: Color(0xFFFACC15),
    ),
  ];

  Future<void> _completeOnboarding() async {
    await getIt<SecureStorageService>().setOnboardingCompleted(true);
    if (mounted) {
      context.go('/home');
    }
  }

  void _onNextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? theme.scaffoldBackgroundColor
          : const Color(0xFFE8E8EA),
      body: Stack(
        children: [
          // Background PageView slider
          Positioned.fill(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _slides.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return _OnboardingSlideWidget(
                  slide: _slides[index],
                  isActive: _currentPage == index,
                );
              },
            ),
          ),

          // Top Skip Button Action Overlay
          Positioned(
            top: 2.h,
            right: 4.w,
            child: SafeArea(
              child: TextButton(
                onPressed: _completeOnboarding,
                style: TextButton.styleFrom(
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: 0.06),
                  shape: const StadiumBorder(),
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.8.h),
                ),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF111827),
                  ),
                ),
              ),
            ),
          ),

          // Bottom Navigation, Indicators & Next Trigger Action
          Positioned(
            left: 8.w,
            right: 8.w,
            bottom: 4.h,
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(_slides.length, (index) {
                      final isCurrent = _currentPage == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: isCurrent ? 24 : 8,
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? const Color(0xFFFACC15)
                              : Colors.white24,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  SizedBox(
                    height: 6.h,
                    width: 14.h,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: theme.brightness == Brightness.light
                            ? const LinearGradient(
                                colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              )
                            : null,
                        color: theme.brightness == Brightness.dark
                            ? theme.colorScheme.primary
                            : null,
                        borderRadius: BorderRadius.circular(16.sp),
                      ),
                      child: ElevatedButton(
                        onPressed: _onNextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.sp),
                          ),
                        ),
                        child: Text(
                          _currentPage == _slides.length - 1 ? 'Start' : 'Next',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingSlide {
  final String title;
  final String description;
  final String imageUrl;
  final Color color;

  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.color,
  });
}

class _OnboardingSlideWidget extends StatefulWidget {
  final OnboardingSlide slide;
  final bool isActive;
  const _OnboardingSlideWidget({required this.slide, required this.isActive});

  @override
  State<_OnboardingSlideWidget> createState() => _OnboardingSlideWidgetState();
}

class _OnboardingSlideWidgetState extends State<_OnboardingSlideWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOut),
    );

    if (widget.isActive) {
      _scaleController.forward();
    }
  }

  @override
  void didUpdateWidget(covariant _OnboardingSlideWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _scaleController.forward(from: 0.0);
      } else {
        _scaleController.stop();
      }
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        // Background Image with Scale Animation (Ken Burns Effect)
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _scaleAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              );
            },
            child: CachedNetworkImage(
              imageUrl: widget.slide.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
                child: const Icon(Icons.broken_image, size: 50),
              ),
            ),
          ),
        ),
        
        // Gradient overlay (for readability)
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: isDark ? 0.15 : 0.35),
                  Colors.black.withValues(alpha: isDark ? 0.65 : 0.70),
                  isDark
                      ? theme.scaffoldBackgroundColor
                      : const Color(0xFFE8E8EA),
                ],
                stops: const [0.0, 0.42, 0.82],
              ),
            ),
          ),
        ),

        // Text & Slide Contents (Slide-up & Fade-in animations)
        Positioned(
          left: 8.w,
          right: 8.w,
          bottom: 15.h,
          child: AnimatedOpacity(
            opacity: widget.isActive ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeIn,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: widget.isActive ? 25.0 : 0.0, end: 0.0),
              duration: const Duration(milliseconds: 600),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(0, value),
                  child: child,
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    widget.slide.title,
                    style: theme.textTheme.displayMedium?.copyWith(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF111827),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    widget.slide.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14.5.sp,
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.75)
                          : const Color(0xFF374151),
                      height: 1.45,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
