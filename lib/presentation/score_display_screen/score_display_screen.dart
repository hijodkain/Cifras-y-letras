import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/game_progress_widget.dart';
import './widgets/player_result_card_widget.dart';
import './widgets/round_header_widget.dart';
import './widgets/running_score_widget.dart';

class ScoreDisplayScreen extends StatefulWidget {
  const ScoreDisplayScreen({Key? key}) : super(key: key);

  @override
  State<ScoreDisplayScreen> createState() => _ScoreDisplayScreenState();
}

class _ScoreDisplayScreenState extends State<ScoreDisplayScreen>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _scoreController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scoreAnimation;

  // Mock game data
  final Map<String, dynamic> mockGameData = {
    "currentRound": 3,
    "totalRounds": 8,
    "roundType": "cifras", // "cifras" or "letras"
    "player1": {
      "name": "María",
      "totalScore": 24,
      "roundResult": {
        "equation": "100 + 75 - 50 + 25 = 150",
        "result": 150,
        "target": 147,
        "points": 7,
      }
    },
    "player2": {
      "name": "Carlos",
      "totalScore": 31,
      "roundResult": {
        "equation": "75 + 50 + 25 - 3 = 147",
        "result": 147,
        "target": 147,
        "points": 10,
      }
    }
  };

  // Alternative mock data for letras round
  final Map<String, dynamic> mockLetrasData = {
    "currentRound": 4,
    "totalRounds": 8,
    "roundType": "letras",
    "player1": {
      "name": "María",
      "totalScore": 31,
      "roundResult": {
        "word": "PALABRAS",
        "isValid": true,
        "points": 8,
      }
    },
    "player2": {
      "name": "Carlos",
      "totalScore": 36,
      "roundResult": {
        "word": "LETRAS",
        "isValid": true,
        "points": 6,
      }
    }
  };

  bool _autoAdvanceEnabled = true;
  int _countdownSeconds = 5;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
    _startAutoAdvanceCountdown();
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scoreController,
      curve: Curves.elasticOut,
    ));
  }

  void _startAnimations() {
    _slideController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      _scoreController.forward();
      _triggerHapticFeedback();
    });
  }

  void _triggerHapticFeedback() {
    HapticFeedback.lightImpact();
    Future.delayed(const Duration(milliseconds: 200), () {
      HapticFeedback.selectionClick();
    });
  }

  void _startAutoAdvanceCountdown() {
    if (!_autoAdvanceEnabled) return;

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _countdownSeconds > 0) {
        setState(() {
          _countdownSeconds--;
        });
        if (_countdownSeconds > 0) {
          _startAutoAdvanceCountdown();
        } else {
          _navigateToNextRound();
        }
      }
    });
  }

  void _navigateToNextRound() {
    final currentRound = mockGameData["currentRound"] as int;
    final totalRounds = mockGameData["totalRounds"] as int;

    if (currentRound >= totalRounds) {
      // Navigate to game over screen (final round completed)
      Navigator.pushReplacementNamed(context, '/home-screen');
    } else {
      // Navigate to next round
      final nextRoundType = (currentRound % 2 == 0) ? 'letras' : 'cifras';
      if (nextRoundType == 'cifras') {
        Navigator.pushReplacementNamed(context, '/cifras-round-screen');
      } else {
        Navigator.pushReplacementNamed(context, '/letras-round-screen');
      }
    }
  }

  Map<String, dynamic> _getCurrentGameData() {
    // Alternate between cifras and letras data for demonstration
    return mockGameData["roundType"] == "letras"
        ? mockLetrasData
        : mockGameData;
  }

  String _getLeadingPlayer() {
    final gameData = _getCurrentGameData();
    final player1Score = gameData["player1"]["totalScore"] as int;
    final player2Score = gameData["player2"]["totalScore"] as int;
    final player1Name = gameData["player1"]["name"] as String;
    final player2Name = gameData["player2"]["name"] as String;

    if (player1Score > player2Score) {
      return player1Name;
    } else if (player2Score > player1Score) {
      return player2Name;
    }
    return "";
  }

  bool _isRoundWinner(String playerKey) {
    final gameData = _getCurrentGameData();
    final player1Points = gameData["player1"]["roundResult"]["points"] as int;
    final player2Points = gameData["player2"]["roundResult"]["points"] as int;

    if (playerKey == "player1") {
      return player1Points > player2Points;
    } else {
      return player2Points > player1Points;
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameData = _getCurrentGameData();
    final currentRound = gameData["currentRound"] as int;
    final totalRounds = gameData["totalRounds"] as int;
    final roundType = gameData["roundType"] as String;
    final isHalfwayPoint = currentRound == 4;
    final leadingPlayer = _getLeadingPlayer();

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(4.w),
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    // Round Header
                    RoundHeaderWidget(
                      currentRound: currentRound,
                      totalRounds: totalRounds,
                    ),

                    SizedBox(height: 3.h),

                    // Player Results
                    Row(
                      children: [
                        Expanded(
                          child: PlayerResultCardWidget(
                            playerName: gameData["player1"]["name"] as String,
                            roundResult: gameData["player1"]["roundResult"]
                                as Map<String, dynamic>,
                            roundType: roundType,
                            isWinner: _isRoundWinner("player1"),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: PlayerResultCardWidget(
                            playerName: gameData["player2"]["name"] as String,
                            roundResult: gameData["player2"]["roundResult"]
                                as Map<String, dynamic>,
                            roundType: roundType,
                            isWinner: _isRoundWinner("player2"),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 4.h),

                    // Running Score
                    ScaleTransition(
                      scale: _scoreAnimation,
                      child: RunningScoreWidget(
                        player1Name: gameData["player1"]["name"] as String,
                        player2Name: gameData["player2"]["name"] as String,
                        player1Score: gameData["player1"]["totalScore"] as int,
                        player2Score: gameData["player2"]["totalScore"] as int,
                      ),
                    ),

                    SizedBox(height: 4.h),

                    // Game Progress
                    GameProgressWidget(
                      currentRound: currentRound,
                      totalRounds: totalRounds,
                      isHalfwayPoint: isHalfwayPoint,
                      leadingPlayer:
                          leadingPlayer.isNotEmpty ? leadingPlayer : null,
                    ),

                    SizedBox(height: 4.h),

                    // Continue Button with Auto-advance
                    Container(
                      width: double.infinity,
                      child: Column(
                        children: [
                          if (_autoAdvanceEnabled && _countdownSeconds > 0) ...[
                            Text(
                              'Continuando automáticamente en $_countdownSeconds segundos',
                              style: AppTheme.lightTheme.textTheme.bodySmall
                                  ?.copyWith(
                                color: AppTheme.getTextSecondaryColor(
                                    Brightness.light),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 2.h),
                            LinearProgressIndicator(
                              value: (5 - _countdownSeconds) / 5,
                              backgroundColor:
                                  AppTheme.getBorderColor(Brightness.light),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.lightTheme.primaryColor,
                              ),
                            ),
                            SizedBox(height: 2.h),
                          ],
                          ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _autoAdvanceEnabled = false;
                              });
                              _navigateToNextRound();
                            },
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              minimumSize: Size(double.infinity, 6.h),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  currentRound >= totalRounds
                                      ? 'Ver Resultados Finales'
                                      : 'Continuar',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleMedium
                                      ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                CustomIconWidget(
                                  iconName: currentRound >= totalRounds
                                      ? 'emoji_events'
                                      : 'arrow_forward',
                                  color: Colors.white,
                                  size: 5.w,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
