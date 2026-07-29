import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../theme/app_colors.dart';

/// AppShimmer provides a 2026 loading shimmer placeholder matching
/// card dimensions and rounded border radius.
class AppShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  const AppShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 16.0,
    this.margin,
  });

  const AppShimmer.card({
    super.key,
    this.width = double.infinity,
    this.height = 180.0,
    this.borderRadius = 20.0,
    this.margin,
  });

  const AppShimmer.text({
    super.key,
    this.width = 120.0,
    this.height = 16.0,
    this.borderRadius = 6.0,
    this.margin,
  });

  const AppShimmer.circle({
    super.key,
    required double size,
    this.margin,
  })  : width = size,
        height = size,
        borderRadius = size / 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final baseColor = isDark
        ? AppColors.darkCardBackground
        : Colors.grey.shade200;

    final highlightColor = isDark
        ? const Color(0xFF2A364F)
        : Colors.white;

    Widget child = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );

    if (margin != null) {
      child = Padding(padding: margin!, child: child);
    }

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: child,
    );
  }
}
