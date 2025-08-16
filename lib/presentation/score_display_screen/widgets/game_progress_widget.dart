import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class GameProgressWidget extends StatelessWidget {
  final int currentRound;
  final int totalRounds;
  final bool isHalfwayPoint;
  final String? leadingPlayer;

  const GameProgressWidget({
    Key? key,
    required this.currentRound,
    required this.totalRounds,
    this.isHalfwayPoint = false,
    this.leadingPlayer,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = currentRound / totalRounds;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHalfwayPoint
              ? AppTheme.getWarningColor(Brightness.light)
              : AppTheme.getBorderColor(Brightness.light),
          width: isHalfwayPoint ? 2 : 1,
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
        children: [
          if (isHalfwayPoint) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.getWarningColor(Brightness.light),
                    AppTheme.getWarningColor(Brightness.light)
                        .withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'celebration',
                    color: Colors.white,
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    '¡Mitad del Juego!',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            if (leadingPlayer != null) ...[
              Text(
                '$leadingPlayer va en cabeza',
                style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.getSuccessColor(Brightness.light),
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
            ],
          ],
          Row(
            children: [
              Text(
                'Progreso del Juego',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                'Ronda $currentRound de $totalRounds',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.getTextSecondaryColor(Brightness.light),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(totalRounds, (index) {
                  final roundNumber = index + 1;
                  final isCompleted = roundNumber < currentRound;
                  final isCurrent = roundNumber == currentRound;
                  final isUpcoming = roundNumber > currentRound;

                  return Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? AppTheme.getSuccessColor(Brightness.light)
                          : isCurrent
                              ? AppTheme.lightTheme.primaryColor
                              : AppTheme.lightTheme.colorScheme.surface,
                      border: Border.all(
                        color: isUpcoming
                            ? AppTheme.getBorderColor(Brightness.light)
                            : Colors.transparent,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(4.w),
                    ),
                    child: Center(
                      child: isCompleted
                          ? CustomIconWidget(
                              iconName: 'check',
                              color: Colors.white,
                              size: 4.w,
                            )
                          : Text(
                              roundNumber.toString(),
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: isCurrent
                                    ? Colors.white
                                    : isUpcoming
                                        ? AppTheme.getTextSecondaryColor(
                                            Brightness.light)
                                        : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  );
                }),
              ),
              SizedBox(height: 2.h),
              Container(
                width: double.infinity,
                height: 1.h,
                decoration: BoxDecoration(
                  color: AppTheme.getBorderColor(Brightness.light),
                  borderRadius: BorderRadius.circular(0.5.h),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.lightTheme.primaryColor,
                          AppTheme.getSuccessColor(Brightness.light),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(0.5.h),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
