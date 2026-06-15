import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class BusinessStepper extends StatelessWidget {
  final int currentStep; // 1-indexed (1 to 4)

  const BusinessStepper({
    super.key,
    required this.currentStep,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final steps = [
      {'label': 'Basics', 'icon': Icons.business_center_outlined},
      {'label': 'Location', 'icon': Icons.location_on_outlined},
      {'label': 'Details', 'icon': Icons.drive_eta_outlined},
      {'label': 'Media', 'icon': Icons.cloud_upload_outlined},
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(7, (index) {
          final isStep = index % 2 == 0;
          
          if (isStep) {
            final stepIndex = index ~/ 2;
            final stepNum = stepIndex + 1;
            final isCompleted = stepNum < currentStep;
            final isCurrent = stepNum == currentStep;
            final step = steps[stepIndex];

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Step Circle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? theme.colorScheme.primary
                        : isCurrent
                            ? (isDark ? Colors.black : Colors.white)
                            : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF1F5F9)),
                    border: Border.all(
                      color: isCompleted || isCurrent
                          ? theme.colorScheme.primary
                          : (isDark ? const Color(0xFF3F3F46) : const Color(0xFFE2E8F0)),
                      width: 2.5,
                    ),
                    boxShadow: isCurrent
                        ? [
                            BoxShadow(
                              color: theme.colorScheme.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: isCompleted
                          ? Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 15.sp,
                              key: const ValueKey('check'),
                            )
                          : Icon(
                              step['icon'] as IconData,
                              color: isCurrent
                                  ? theme.colorScheme.primary
                                  : (isDark ? Colors.grey[500] : Colors.grey[400]),
                              size: 15.sp,
                              key: ValueKey(stepNum),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Step Label
                SizedBox(
                  width: 68,
                  child: Text(
                    step['label'] as String,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.5.sp,
                      fontWeight: isCurrent || isCompleted
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isCurrent
                          ? theme.colorScheme.primary
                          : isCompleted
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ],
            );
          } else {
            // Connector Line
            final lineIndex = index ~/ 2;
            final isCompleted = lineIndex + 1 < currentStep;

            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(top: 18.5), // Vertical center of the 40px circle
                height: 3,
                color: isCompleted
                    ? theme.colorScheme.primary
                    : (isDark ? const Color(0xFF3F3F46) : const Color(0xFFE2E8F0)),
              ),
            );
          }
        }),
      ),
    );
  }
}
