import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/game_rules_card_widget.dart';
import './widgets/player_input_field_widget.dart';
import './widgets/start_game_button_widget.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});

  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final TextEditingController _player1Controller = TextEditingController();
  final TextEditingController _player2Controller = TextEditingController();
  final FocusNode _player1FocusNode = FocusNode();
  final FocusNode _player2FocusNode = FocusNode();

  String? _player1Error;
  String? _player2Error;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Set default names
    _player1Controller.text = 'Jugador 1';
    _player2Controller.text = 'Jugador 2';

    // Force landscape orientation
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    _player1Controller.dispose();
    _player2Controller.dispose();
    _player1FocusNode.dispose();
    _player2FocusNode.dispose();
    super.dispose();
  }

  bool get _areNamesValid {
    return _player1Controller.text.trim().length >= 2 &&
        _player2Controller.text.trim().length >= 2;
  }

  void _validateInputs() {
    setState(() {
      _player1Error = _player1Controller.text.trim().length < 2
          ? 'El nombre debe tener al menos 2 caracteres'
          : null;
      _player2Error = _player2Controller.text.trim().length < 2
          ? 'El nombre debe tener al menos 2 caracteres'
          : null;
    });
  }

  Future<void> _startGame() async {
    if (!_areNamesValid) {
      _validateInputs();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Haptic feedback
    HapticFeedback.mediumImpact();

    // Simulate game initialization
    await Future.delayed(const Duration(milliseconds: 1500));

    // Randomly determine first player
    final Random random = Random();
    final int firstPlayer = random.nextInt(2) + 1;

    // Prepare game state data
    final Map<String, dynamic> gameState = {
      'player1Name': _player1Controller.text.trim(),
      'player2Name': _player2Controller.text.trim(),
      'currentRound': 1,
      'totalRounds': 8,
      'player1Score': 0,
      'player2Score': 0,
      'currentPlayer': firstPlayer,
      'gameType': 'cifras', // First round is always Cifras
      'roundHistory': <Map<String, dynamic>>[],
    };

    setState(() {
      _isLoading = false;
    });

    if (mounted) {
      // Navigate to first Cifras round
      Navigator.pushNamed(
        context,
        '/cifras-round-screen',
        arguments: gameState,
      );
    }
  }

  void _goBack() {
    HapticFeedback.lightImpact();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        elevation: 4.0,
        centerTitle: true,
        leading: IconButton(
          onPressed: _goBack,
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            size: 24.0,
          ),
        ),
        title: Text(
          'Configurar Jugadores',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 2.h),

              // Header section
              Center(
                child: Column(
                  children: [
                    CustomIconWidget(
                      iconName: 'people',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 48.0,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Cifras y Letras',
                      style:
                          AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      'Introduce los nombres de los jugadores',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontSize: 12.sp,
                        color: AppTheme.lightTheme.colorScheme.onSurface
                            .withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Player input fields
              Row(
                children: [
                  Expanded(
                    child: PlayerInputFieldWidget(
                      label: 'Jugador 1',
                      hintText: 'Introduce nombre del jugador 1',
                      controller: _player1Controller,
                      errorText: _player1Error,
                      onChanged: () {
                        if (_player1Error != null) {
                          setState(() {
                            _player1Error = null;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: PlayerInputFieldWidget(
                      label: 'Jugador 2',
                      hintText: 'Introduce nombre del jugador 2',
                      controller: _player2Controller,
                      errorText: _player2Error,
                      onChanged: () {
                        if (_player2Error != null) {
                          setState(() {
                            _player2Error = null;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),

              SizedBox(height: 3.h),

              // Game rules card
              const GameRulesCardWidget(),

              SizedBox(height: 3.h),

              // Start game button
              StartGameButtonWidget(
                isEnabled: _areNamesValid,
                isLoading: _isLoading,
                onPressed: _startGame,
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
