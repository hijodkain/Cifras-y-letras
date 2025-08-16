import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class NumericKeypadWidget extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onClear;
  final VoidCallback onConfirm;
  final bool canConfirm;

  const NumericKeypadWidget({
    Key? key,
    required this.onKeyPressed,
    required this.onClear,
    required this.onConfirm,
    required this.canConfirm,
  }) : super(key: key);

  Widget _buildKeypadButton(String text,
      {bool isOperator = false, bool isAction = false}) {
    return Expanded(
      child: Container(
        height: 6.h,
        margin: EdgeInsets.all(0.5.w),
        child: ElevatedButton(
          onPressed: () => onKeyPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: isOperator
                ? AppTheme.lightTheme.colorScheme.secondary
                : isAction
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.surface,
            foregroundColor: isOperator || isAction
                ? AppTheme.lightTheme.colorScheme.onPrimary
                : AppTheme.lightTheme.colorScheme.onSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            elevation: 2.0,
          ),
          child: Text(
            text,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onPressed,
      {bool enabled = true}) {
    return Expanded(
      child: Container(
        height: 6.h,
        margin: EdgeInsets.all(0.5.w),
        child: ElevatedButton(
          onPressed: enabled ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: enabled
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.getDisabledColor(Brightness.light),
            foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            elevation: enabled ? 2.0 : 0.0,
          ),
          child: Text(
            text,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppTheme.getBorderColor(Brightness.light),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          // First row: 7, 8, 9, +
          Row(
            children: [
              _buildKeypadButton('7'),
              _buildKeypadButton('8'),
              _buildKeypadButton('9'),
              _buildKeypadButton('+', isOperator: true),
            ],
          ),
          // Second row: 4, 5, 6, -
          Row(
            children: [
              _buildKeypadButton('4'),
              _buildKeypadButton('5'),
              _buildKeypadButton('6'),
              _buildKeypadButton('-', isOperator: true),
            ],
          ),
          // Third row: 1, 2, 3, ×
          Row(
            children: [
              _buildKeypadButton('1'),
              _buildKeypadButton('2'),
              _buildKeypadButton('3'),
              _buildKeypadButton('×', isOperator: true),
            ],
          ),
          // Fourth row: (, 0, ), ÷
          Row(
            children: [
              _buildKeypadButton('(', isOperator: true),
              _buildKeypadButton('0'),
              _buildKeypadButton(')', isOperator: true),
              _buildKeypadButton('÷', isOperator: true),
            ],
          ),
          SizedBox(height: 1.h),
          // Action buttons row
          Row(
            children: [
              _buildActionButton('Borrar', onClear),
              SizedBox(width: 2.w),
              _buildActionButton('Confirmar', onConfirm, enabled: canConfirm),
            ],
          ),
        ],
      ),
    );
  }
}
