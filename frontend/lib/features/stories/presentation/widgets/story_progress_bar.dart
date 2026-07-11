import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class StoryProgressBar extends StatelessWidget {
  final List<double> segmentProgresses;
  final int currentIndex;

  const StoryProgressBar({
    super.key,
    required this.segmentProgresses,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: Row(
        children: List.generate(segmentProgresses.length, (index) {
          double fill = 0.0;
          if (index < currentIndex) {
            fill = 1.0;
          } else if (index == currentIndex) {
            fill = segmentProgresses[index];
          }

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: Stack(
                children: [
                  Container(
                    height: 3.5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: fill,
                    child: Container(
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
