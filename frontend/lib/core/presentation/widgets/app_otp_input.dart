import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// AppOtpInput provides a 2026 segmented OTP digit code entry widget with
/// automatic next-field focus, paste support, and active focus glow.
class AppOtpInput extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;

  const AppOtpInput({
    super.key,
    this.length = 6,
    required this.onCompleted,
    this.onChanged,
  });

  @override
  State<AppOtpInput> createState() => _AppOtpInputState();
}

class _AppOtpInputState extends State<AppOtpInput> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      // Handle paste scenario
      final digits = value.split('').take(widget.length).toList();
      for (int i = 0; i < digits.length; i++) {
        _controllers[i].text = digits[i];
      }
      _checkCompletion();
      return;
    }

    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    _checkCompletion();
  }

  void _checkCompletion() {
    final code = _controllers.map((c) => c.text).join();
    if (widget.onChanged != null) {
      widget.onChanged!(code);
    }
    if (code.length == widget.length) {
      widget.onCompleted(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        final isFocused = _focusNodes[index].hasFocus;
        final hasValue = _controllers[index].text.isNotEmpty;

        return SizedBox(
          width: 46,
          height: 56,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCardBackground
                  : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isFocused
                    ? (isDark ? AppColors.accentYellow : AppColors.primary)
                    : (hasValue
                        ? (isDark ? Colors.white38 : AppColors.primary.withValues(alpha: 0.5))
                        : (isDark ? AppColors.darkBorder : AppColors.border)),
                width: isFocused ? 2.0 : 1.0,
              ),
              boxShadow: isFocused
                  ? [
                      BoxShadow(
                        color: (isDark ? AppColors.accentYellow : AppColors.primary)
                            .withValues(alpha: 0.2),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 1,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
              ),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (val) => _onDigitChanged(index, val),
              onTap: () {
                _controllers[index].selection = TextSelection.fromPosition(
                  TextPosition(offset: _controllers[index].text.length),
                );
              },
            ),
          ),
        );
      }),
    );
  }
}
