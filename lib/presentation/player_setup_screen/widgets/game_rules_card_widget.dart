import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class GameRulesCardWidget extends StatelessWidget {
  const GameRulesCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        maxHeight: 20.h,
      ),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'info_outline',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20.0,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Reglas del Juego',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 2.h),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRuleItem(
                      '• 8 rondas alternando Cifras y Letras',
                      context,
                    ),
                    SizedBox(height: 1.h),
                    _buildRuleItem(
                      '• Cifras: 40 segundos para resolver operaciones matemáticas',
                      context,
                    ),
                    SizedBox(height: 1.h),
                    _buildRuleItem(
                      '• Letras: 30 segundos para formar palabras',
                      context,
                    ),
                    SizedBox(height: 1.h),
                    _buildRuleItem(
                      '• Puntuación: 10 puntos exacto, 7 puntos aproximado (Cifras)',
                      context,
                    ),
                    SizedBox(height: 1.h),
                    _buildRuleItem(
                      '• Puntuación: Puntos igual a longitud de palabra (Letras)',
                      context,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleItem(String text, BuildContext context) {
    return Text(
      text,
      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
        fontSize: 12.sp,
        color: AppTheme.lightTheme.colorScheme.onSurface,
        height: 1.4,
      ),
    );
  }
}
