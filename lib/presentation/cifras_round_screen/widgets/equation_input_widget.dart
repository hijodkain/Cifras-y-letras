import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class EquationInputWidget extends StatelessWidget {
  final String equation;
  final bool isValid;
  final String? errorMessage;

  const EquationInputWidget({
    Key? key,
    required this.equation,
    required this.isValid,
    this.errorMessage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border.all(
          color: isValid
              ? AppTheme.getBorderColor(Brightness.light)
              : AppTheme.lightTheme.colorScheme.error,
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(8.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Ecuación: ',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.getTextSecondaryColor(Brightness.light),
                ),
              ),
              Expanded(
                child: Text(
                  equation.isEmpty ? 'Ingresa tu cálculo...' : equation,
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    color: equation.isEmpty
                        ? AppTheme.getTextSecondaryColor(Brightness.light)
                        : AppTheme.lightTheme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
          if (errorMessage != null && !isValid) ...[
            SizedBox(height: 0.5.h),
            Text(
              errorMessage!,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
