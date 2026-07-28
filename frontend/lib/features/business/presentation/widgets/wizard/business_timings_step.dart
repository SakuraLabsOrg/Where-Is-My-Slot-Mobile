import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../bloc/business_wizard_bloc.dart';

class BusinessTimingsStep extends StatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const BusinessTimingsStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<BusinessTimingsStep> createState() => _BusinessTimingsStepState();
}

class _BusinessTimingsStepState extends State<BusinessTimingsStep> {
  final List<Map<String, String>> _daysOfWeek = const [
    {'short': 'Mon', 'full': 'Monday'},
    {'short': 'Tue', 'full': 'Tuesday'},
    {'short': 'Wed', 'full': 'Wednesday'},
    {'short': 'Thu', 'full': 'Thursday'},
    {'short': 'Fri', 'full': 'Friday'},
    {'short': 'Sat', 'full': 'Saturday'},
    {'short': 'Sun', 'full': 'Sunday'},
  ];

  late List<String> _selectedOpenDaysShort;
  late Map<String, Map<String, String>> _dayTimings;
  bool _showPerDayTimings = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<BusinessWizardBloc>().state;
    _selectedOpenDaysShort = List.from(state.openDays);

    _dayTimings = {};
    if (state.dayTimings.isNotEmpty) {
      state.dayTimings.forEach((key, val) {
        _dayTimings[key] = Map.from(val);
      });
    }
  }

  String get _defaultOpenTime {
    if (_selectedOpenDaysShort.isEmpty) return '09:00 AM';
    final firstFullDay = _daysOfWeek.firstWhere((d) => d['short'] == _selectedOpenDaysShort.first)['full']!;
    return _dayTimings[firstFullDay]?['open'] ?? '09:00 AM';
  }

  String get _defaultCloseTime {
    if (_selectedOpenDaysShort.isEmpty) return '06:00 PM';
    final firstFullDay = _daysOfWeek.firstWhere((d) => d['short'] == _selectedOpenDaysShort.first)['full']!;
    return _dayTimings[firstFullDay]?['close'] ?? '06:00 PM';
  }

  void _toggleDay(String shortDay) {
    setState(() {
      if (_selectedOpenDaysShort.contains(shortDay)) {
        _selectedOpenDaysShort.remove(shortDay);
      } else {
        _selectedOpenDaysShort.add(shortDay);
        final full = _daysOfWeek.firstWhere((d) => d['short'] == shortDay)['full']!;
        _dayTimings.putIfAbsent(full, () => {
          'open': '09:00 AM',
          'close': '06:00 PM',
        });
      }
    });
  }

  Future<void> _pickDefaultTime(bool isOpenTime) async {
    final currentStr = isOpenTime ? _defaultOpenTime : _defaultCloseTime;
    TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);

    try {
      final parts = currentStr.split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) hour += 12;
      if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) hour = 0;
      initial = TimeOfDay(hour: hour, minute: minute);
    } catch (_) {}

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked != null && mounted) {
      final dt = DateTime(2026, 1, 1, picked.hour, picked.minute);
      final formatted = TimeOfDay.fromDateTime(dt).format(context);
      setState(() {
        for (var d in _daysOfWeek) {
          final full = d['full']!;
          if (_dayTimings.containsKey(full)) {
            _dayTimings[full]![isOpenTime ? 'open' : 'close'] = formatted;
          }
        }
      });
    }
  }

  Future<void> _pickTime(String fullDay, bool isOpenTime) async {
    final currentStr = _dayTimings[fullDay]?[isOpenTime ? 'open' : 'close'] ?? (isOpenTime ? '09:00 AM' : '06:00 PM');
    TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);

    try {
      final parts = currentStr.split(' ');
      final timeParts = parts[0].split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      if (parts.length > 1 && parts[1].toUpperCase() == 'PM' && hour < 12) hour += 12;
      if (parts.length > 1 && parts[1].toUpperCase() == 'AM' && hour == 12) hour = 0;
      initial = TimeOfDay(hour: hour, minute: minute);
    } catch (_) {}

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked != null && mounted) {
      final dt = DateTime(2026, 1, 1, picked.hour, picked.minute);
      final formatted = TimeOfDay.fromDateTime(dt).format(context);
      setState(() {
        _dayTimings[fullDay]![isOpenTime ? 'open' : 'close'] = formatted;
      });
    }
  }

  void _applyToAll(String sourceFullDay) {
    final sourceOpen = _dayTimings[sourceFullDay]?['open'] ?? '09:00 AM';
    final sourceClose = _dayTimings[sourceFullDay]?['close'] ?? '06:00 PM';

    setState(() {
      for (var d in _daysOfWeek) {
        final full = d['full']!;
        _dayTimings[full] = {
          'open': sourceOpen,
          'close': sourceClose,
        };
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Applied $sourceOpen - $sourceClose to all open days'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submit() {
    if (_selectedOpenDaysShort.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one open day for your business.'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final firstDayShort = _selectedOpenDaysShort.first;
    final firstFullDay = _daysOfWeek.firstWhere((d) => d['short'] == firstDayShort)['full']!;
    final firstOpen = _dayTimings[firstFullDay]?['open'] ?? '09:00 AM';
    final firstClose = _dayTimings[firstFullDay]?['close'] ?? '06:00 PM';

    context.read<BusinessWizardBloc>().add(
      BusinessWizardTimingsUpdated(
        openDays: _selectedOpenDaysShort,
        dayTimings: _dayTimings,
        openTime: firstOpen,
        closeTime: firstClose,
      ),
    );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Filter list of full day names to display in operational hours editor
    final activeFullDays = _daysOfWeek
        .where((d) => _selectedOpenDaysShort.contains(d['short']))
        .map((d) => d['full']!)
        .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            children: [
              // Title Header
              Text(
                'Operational Hours',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                ),
              ),
              SizedBox(height: 2.5.h),

              // Section 1: Select Open Days
              Row(
                children: [
                  const Icon(Icons.check_rounded, color: AppColors.accentYellow, size: 20),
                  SizedBox(width: 2.w),
                  Text(
                    '1. Select Open Days',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.8.h),

              // Day Selection Circular Toggle Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _daysOfWeek.map((dayObj) {
                    final short = dayObj['short']!;
                    final isSelected = _selectedOpenDaysShort.contains(short);

                    return GestureDetector(
                      onTap: () => _toggleDay(short),
                      child: Container(
                        margin: EdgeInsets.only(right: 2.5.w),
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? AppColors.accentYellow
                              : (isDark ? const Color(0xFF1E1E26) : const Color(0xFFF3F4F6)),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentYellow
                                : (isDark ? AppColors.darkBorder : AppColors.border),
                            width: 2,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.accentYellow.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          short,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? AppColors.primaryText
                                : (isDark ? Colors.white60 : Colors.black54),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 3.5.h),

              // Section 2: Set Operational Hours
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, color: AppColors.accentYellow, size: 20),
                  SizedBox(width: 2.w),
                  Text(
                    '2. Set Operational Hours',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),

              // If no open days are selected, show empty prompt card
              if (_selectedOpenDaysShort.isEmpty)
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E26) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF2D2D38) : const Color(0xFFE5E7EB),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.accentYellow,
                        size: 22,
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Text(
                          'No open days selected yet. Tap on days above (Mon, Tue...) to select your business working days.',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                // Primary Default Timing Card
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E1E26) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? const Color(0xFF2D2D38) : const Color(0xFFE5E7EB),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Default Timing (${activeFullDays.length} Open Days Selected)',
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                      ),
                      SizedBox(height: 1.5.h),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTimeBox(
                              label: 'OPENS',
                              timeValue: _defaultOpenTime,
                              onTap: () => _pickDefaultTime(true),
                              isDark: isDark,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                            child: Text(
                              'to',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _buildTimeBox(
                              label: 'CLOSES',
                              timeValue: _defaultCloseTime,
                              onTap: () => _pickDefaultTime(false),
                              isDark: isDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),

                // Toggle Button to Expand/Hide Per-Day Custom Timings
                InkWell(
                  onTap: () {
                    setState(() {
                      _showPerDayTimings = !_showPerDayTimings;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E26) : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2D2D38) : const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.tune_rounded,
                              size: 18,
                              color: AppColors.accentYellow,
                            ),
                            SizedBox(width: 2.5.w),
                            Text(
                              _showPerDayTimings
                                  ? 'Hide custom hours per day'
                                  : 'Customize hours per day',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w600,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          _showPerDayTimings
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 2.h),

                // Per-Day Timing Cards (ONLY SHOWN WHEN USER CLICKS TO SHOW)
                if (_showPerDayTimings)
                  ...activeFullDays.map((fullDay) {
                    final openVal = _dayTimings[fullDay]?['open'] ?? '09:00 AM';
                    final closeVal = _dayTimings[fullDay]?['close'] ?? '06:00 PM';

                    return Container(
                      margin: EdgeInsets.only(bottom: 2.h),
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E26) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? const Color(0xFF2D2D38) : const Color(0xFFE5E7EB),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Card Header: Day Name + Apply to all
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                fullDay,
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              InkWell(
                                onTap: () => _applyToAll(fullDay),
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.copy_rounded,
                                        size: 14,
                                        color: isDark ? Colors.white60 : Colors.black54,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Apply to all',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          color: isDark ? Colors.white60 : Colors.black54,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 1.5.h),

                          // Time Pickers Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildTimeBox(
                                  label: 'OPENS',
                                  timeValue: openVal,
                                  onTap: () => _pickTime(fullDay, true),
                                  isDark: isDark,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                                child: Text(
                                  'to',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: isDark ? Colors.white54 : Colors.black54,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _buildTimeBox(
                                  label: 'CLOSES',
                                  timeValue: closeVal,
                                  onTap: () => _pickTime(fullDay, false),
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ],
          ),
        ),

        // Navigation Footer Buttons
        Padding(
          padding: EdgeInsets.all(4.w),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: isDark ? Colors.white : AppColors.primaryText,
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    width: 1.2,
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.6.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: SizedBox(
                  height: 5.5.h,
                  child: ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Text(
                      'Continue',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    label: const Icon(Icons.arrow_forward_rounded, size: 20),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentYellow,
                      foregroundColor: AppColors.primaryText,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeBox({
    required String label,
    required String timeValue,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF16161D) : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isDark ? const Color(0xFF333342) : const Color(0xFFD1D5DB),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    timeValue,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ],
            ),
          ),
          Positioned(
            left: 10,
            top: -7,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              color: isDark ? const Color(0xFF1E1E26) : Colors.white,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 9.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: isDark ? Colors.white38 : Colors.black45,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
