import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WordInputWidget extends StatefulWidget {
  final String currentWord;
  final List<String> availableLetters;
  final Function(String) onWordSubmit;
  final bool isTimerActive;

  const WordInputWidget({
    Key? key,
    required this.currentWord,
    required this.availableLetters,
    required this.onWordSubmit,
    required this.isTimerActive,
  }) : super(key: key);

  @override
  State<WordInputWidget> createState() => _WordInputWidgetState();
}

class _WordInputWidgetState extends State<WordInputWidget>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  bool _showError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  bool _isWordValid() {
    if (widget.currentWord.length < 3) return false;

    final wordLetters = widget.currentWord.toUpperCase().split('');
    final availableLettersCopy = List<String>.from(widget.availableLetters);

    for (String letter in wordLetters) {
      if (availableLettersCopy.contains(letter)) {
        availableLettersCopy.remove(letter);
      } else {
        return false;
      }
    }

    return true;
  }

  void _showErrorMessage(String message) {
    setState(() {
      _showError = true;
      _errorMessage = message;
    });

    _shakeController.forward().then((_) {
      _shakeController.reverse();
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showError = false;
          _errorMessage = '';
        });
      }
    });
  }

  void _submitWord() {
    if (!widget.isTimerActive) return;

    if (widget.currentWord.length < 3) {
      _showErrorMessage('La palabra debe tener al menos 3 letras');
      return;
    }

    if (!_isWordValid()) {
      _showErrorMessage('Palabra inválida: usa solo las letras disponibles');
      return;
    }

    widget.onWordSubmit(widget.currentWord);
  }

  @override
  Widget build(BuildContext context) {
    final isValidLength = widget.currentWord.length >= 3;
    final isValidWord = _isWordValid();
    final canSubmit = isValidLength && isValidWord && widget.isTimerActive;

    return Container(
      padding: EdgeInsets.all(3.w),
      child: Column(
        children: [
          Text(
            'Forma tu palabra:',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(_shakeAnimation.value, 0),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    border: Border.all(
                      color: _showError
                          ? AppTheme.lightTheme.colorScheme.error
                          : isValidWord && widget.currentWord.isNotEmpty
                              ? AppTheme.getSuccessColor(Brightness.light)
                              : AppTheme.lightTheme.colorScheme.outline,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.colorScheme.shadow
                            .withValues(alpha: 0.1),
                        blurRadius: 4,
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
                              widget.currentWord.isEmpty
                                  ? 'Escribe aquí tu palabra...'
                                  : widget.currentWord.toUpperCase(),
                              style: AppTheme.lightTheme.textTheme.headlineSmall
                                  ?.copyWith(
                                color: widget.currentWord.isEmpty
                                    ? AppTheme
                                        .lightTheme.colorScheme.onSurfaceVariant
                                    : AppTheme.lightTheme.colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          if (widget.currentWord.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 0.5.h),
                              decoration: BoxDecoration(
                                color: isValidWord
                                    ? AppTheme.getSuccessColor(Brightness.light)
                                        .withValues(alpha: 0.1)
                                    : AppTheme.lightTheme.colorScheme.error
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${widget.currentWord.length} letras',
                                style: AppTheme.lightTheme.textTheme.labelMedium
                                    ?.copyWith(
                                  color: isValidWord
                                      ? AppTheme.getSuccessColor(
                                          Brightness.light)
                                      : AppTheme.lightTheme.colorScheme.error,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (!isValidLength && widget.currentWord.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 1.h),
                          child: Text(
                            'Mínimo 3 letras requeridas',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.getWarningColor(Brightness.light),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (_showError)
            Padding(
              padding: EdgeInsets.only(top: 1.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.error
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.error
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'error',
                      color: AppTheme.lightTheme.colorScheme.error,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        _errorMessage,
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: 3.h),
          ElevatedButton(
            onPressed: canSubmit ? _submitWord : null,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              minimumSize: Size(40.w, 6.h),
              backgroundColor:
                  canSubmit ? AppTheme.getSuccessColor(Brightness.light) : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomIconWidget(
                  iconName: 'send',
                  color: canSubmit
                      ? AppTheme.lightTheme.colorScheme.onPrimary
                      : AppTheme.lightTheme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Enviar Palabra',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: canSubmit
                        ? AppTheme.lightTheme.colorScheme.onPrimary
                        : AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
