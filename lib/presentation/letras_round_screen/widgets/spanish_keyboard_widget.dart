import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SpanishKeyboardWidget extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final List<String> availableLetters;
  final String currentWord;

  const SpanishKeyboardWidget({
    Key? key,
    required this.onKeyPressed,
    required this.onBackspace,
    required this.onClear,
    required this.availableLetters,
    required this.currentWord,
  }) : super(key: key);

  static const List<List<String>> _keyboardLayout = [
    ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
    ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', 'Ñ'],
    ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
  ];

  bool _isLetterAvailable(String letter) {
    final letterCount = availableLetters.where((l) => l == letter).length;
    final usedCount =
        currentWord.split('').where((l) => l.toUpperCase() == letter).length;
    return letterCount > usedCount;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._keyboardLayout.asMap().entries.map((entry) {
            final rowIndex = entry.key;
            final row = entry.value;

            return Padding(
              padding: EdgeInsets.symmetric(vertical: 0.5.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (rowIndex == 2)
                    _buildActionKey('BORRAR', onBackspace, isBackspace: true),
                  ...row.map((letter) => _buildLetterKey(letter)),
                  if (rowIndex == 2)
                    _buildActionKey('LIMPIAR', onClear, isClear: true),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildLetterKey(String letter) {
    final isAvailable = _isLetterAvailable(letter);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.3.w),
      child: GestureDetector(
        onTap: isAvailable ? () => onKeyPressed(letter) : null,
        child: Container(
          width: 8.w,
          height: 6.h,
          decoration: BoxDecoration(
            color: isAvailable
                ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1)
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.1),
            border: Border.all(
              color: isAvailable
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.outline,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              letter,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: isAvailable
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.4),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey(String label, VoidCallback onPressed,
      {bool isBackspace = false, bool isClear = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.5.w),
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: isBackspace || isClear ? 15.w : 8.w,
          height: 6.h,
          decoration: BoxDecoration(
            color: isBackspace
                ? AppTheme.getWarningColor(Brightness.light)
                    .withValues(alpha: 0.1)
                : isClear
                    ? AppTheme.lightTheme.colorScheme.error
                        .withValues(alpha: 0.1)
                    : AppTheme.lightTheme.colorScheme.secondary
                        .withValues(alpha: 0.1),
            border: Border.all(
              color: isBackspace
                  ? AppTheme.getWarningColor(Brightness.light)
                  : isClear
                      ? AppTheme.lightTheme.colorScheme.error
                      : AppTheme.lightTheme.colorScheme.secondary,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: isBackspace
                ? CustomIconWidget(
                    iconName: 'backspace',
                    color: AppTheme.getWarningColor(Brightness.light),
                    size: 18,
                  )
                : Text(
                    label,
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: isClear
                          ? AppTheme.lightTheme.colorScheme.error
                          : AppTheme.lightTheme.colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
