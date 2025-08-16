import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PlayerResultCardWidget extends StatelessWidget {
  final String playerName;
  final Map<String, dynamic> roundResult;
  final String roundType;
  final bool isWinner;

  const PlayerResultCardWidget({
    Key? key,
    required this.playerName,
    required this.roundResult,
    required this.roundType,
    this.isWinner = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42.w,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWinner
              ? AppTheme.getSuccessColor(Brightness.light)
              : AppTheme.getBorderColor(Brightness.light),
          width: isWinner ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  playerName,
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isWinner
                        ? AppTheme.getSuccessColor(Brightness.light)
                        : AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isWinner)
                CustomIconWidget(
                  iconName: 'emoji_events',
                  color: AppTheme.getSuccessColor(Brightness.light),
                  size: 6.w,
                ),
            ],
          ),
          SizedBox(height: 2.h),
          if (roundType == 'cifras') _buildCifrasResult(),
          if (roundType == 'letras') _buildLetrasResult(),
          SizedBox(height: 2.h),
          _buildPointsDisplay(),
        ],
      ),
    );
  }

  Widget _buildCifrasResult() {
    final equation = roundResult['equation'] as String? ?? '';
    final result = roundResult['result'] as int? ?? 0;
    final target = roundResult['target'] as int? ?? 0;
    final difference = (result - target).abs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Operación:',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.getTextSecondaryColor(Brightness.light),
          ),
        ),
        SizedBox(height: 0.5.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border.all(
              color: AppTheme.getBorderColor(Brightness.light),
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            equation.isNotEmpty ? equation : 'Sin respuesta',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resultado:',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.getTextSecondaryColor(Brightness.light),
                  ),
                ),
                Text(
                  result.toString(),
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Objetivo:',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.getTextSecondaryColor(Brightness.light),
                  ),
                ),
                Text(
                  target.toString(),
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        if (difference > 0)
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Text(
              'Diferencia: $difference',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.getWarningColor(Brightness.light),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLetrasResult() {
    final word = roundResult['word'] as String? ?? '';
    final isValid = roundResult['isValid'] as bool? ?? false;
    final letterCount = word.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Palabra:',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppTheme.getTextSecondaryColor(Brightness.light),
          ),
        ),
        SizedBox(height: 0.5.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: isValid
                ? AppTheme.getSuccessColor(Brightness.light)
                    .withValues(alpha: 0.1)
                : AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1),
            border: Border.all(
              color: isValid
                  ? AppTheme.getSuccessColor(Brightness.light)
                  : AppTheme.lightTheme.colorScheme.error,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                word.isNotEmpty ? word.toUpperCase() : 'SIN RESPUESTA',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(width: 2.w),
              CustomIconWidget(
                iconName: isValid ? 'check_circle' : 'cancel',
                color: isValid
                    ? AppTheme.getSuccessColor(Brightness.light)
                    : AppTheme.lightTheme.colorScheme.error,
                size: 5.w,
              ),
            ],
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Letras: $letterCount',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              isValid ? 'Válida' : 'Inválida',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: isValid
                    ? AppTheme.getSuccessColor(Brightness.light)
                    : AppTheme.lightTheme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPointsDisplay() {
    final points = roundResult['points'] as int? ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'stars',
            color: AppTheme.lightTheme.primaryColor,
            size: 5.w,
          ),
          SizedBox(width: 2.w),
          Text(
            '$points puntos',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
