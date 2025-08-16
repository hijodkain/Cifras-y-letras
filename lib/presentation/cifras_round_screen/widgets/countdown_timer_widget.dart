import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class CountdownTimerWidget extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onTimerComplete;

  const CountdownTimerWidget({
    Key? key,
    required this.initialSeconds,
    required this.onTimerComplete,
  }) : super(key: key);

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget>
    with TickerProviderStateMixin {
  late Timer _timer;
  late int _remainingSeconds;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;
    _animationController = AnimationController(
      duration: Duration(seconds: widget.initialSeconds),
      vsync: this,
    );

    _startTimer();
    _animationController.forward();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer.cancel();
          widget.onTimerComplete();
        }
      });
    });
  }

  Color _getTimerColor() {
    double progress = _remainingSeconds / widget.initialSeconds;
    if (progress > 0.5) {
      return AppTheme.getSuccessColor(Brightness.light);
    } else if (progress > 0.25) {
      return AppTheme.getWarningColor(Brightness.light);
    } else {
      return AppTheme.lightTheme.colorScheme.error;
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20.w,
      height: 20.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 18.w,
            height: 18.w,
            child: CircularProgressIndicator(
              value: _remainingSeconds / widget.initialSeconds,
              strokeWidth: 8.0,
              backgroundColor: AppTheme.getBorderColor(Brightness.light),
              valueColor: AlwaysStoppedAnimation<Color>(_getTimerColor()),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _remainingSeconds.toString(),
                style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _getTimerColor(),
                ),
              ),
              Text(
                'seg',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.getTextSecondaryColor(Brightness.light),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
