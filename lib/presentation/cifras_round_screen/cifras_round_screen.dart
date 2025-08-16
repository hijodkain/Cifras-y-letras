import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/countdown_timer_widget.dart';
import './widgets/equation_input_widget.dart';
import './widgets/number_tile_widget.dart';
import './widgets/numeric_keypad_widget.dart';
import './widgets/target_display_widget.dart';

class CifrasRoundScreen extends StatefulWidget {
  const CifrasRoundScreen({Key? key}) : super(key: key);

  @override
  State<CifrasRoundScreen> createState() => _CifrasRoundScreenState();
}

class _CifrasRoundScreenState extends State<CifrasRoundScreen> {
  // Game state variables
  List<int> availableNumbers = [];
  List<int> selectedNumbers = [];
  int targetNumber = 0;
  String currentEquation = '';
  bool isEquationValid = false;
  String? errorMessage;
  bool isTimerActive = true;
  String currentPlayer = 'Jugador 1';
  int currentRound = 1;

  // New variables for updated game mechanics
  bool _gameEnded = false;
  bool _waitingForResults = false;
  Map<String, int?> _playerResults = {'Jugador 1': null, 'Jugador 2': null};
  int _currentPlayerIndex = 0;
  List<String> _players = ['Jugador 1', 'Jugador 2'];
  bool _needsOperationDescription = false;
  String _winnerPlayer = '';
  String _operationDescription = '';

  // Mock game data
  final List<Map<String, dynamic>> gameState = [
    {
      "currentRound": 1,
      "currentPlayer": "Jugador 1",
      "player1Score": 0,
      "player2Score": 0,
      "roundType": "Cifras",
    }
  ];

  final List<Map<String, dynamic>> playerData = [
    {
      "id": 1,
      "name": "Jugador 1",
      "score": 0,
      "isActive": true,
    },
    {
      "id": 2,
      "name": "Jugador 2",
      "score": 0,
      "isActive": false,
    }
  ];

  @override
  void initState() {
    super.initState();
    _initializeGame();
    _lockOrientation();
  }

  void _lockOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _initializeGame() {
    _generateNumbers();
    _generateTargetNumber();
    setState(() {
      currentPlayer = (playerData.firstWhere(
          (player) => (player["isActive"] as bool)))["name"] as String;
      currentRound = (gameState.first["currentRound"] as int);
    });
  }

  void _generateNumbers() {
    final Random random = Random();
    List<int> numberPool = [];

    // Add numbers 1-10 twice each
    for (int i = 1; i <= 10; i++) {
      numberPool.addAll([i, i]);
    }

    // Add large numbers
    numberPool.addAll([25, 50, 75, 100]);

    // Select 6 random numbers
    availableNumbers.clear();
    for (int i = 0; i < 6; i++) {
      int randomIndex = random.nextInt(numberPool.length);
      availableNumbers.add(numberPool[randomIndex]);
      numberPool.removeAt(randomIndex);
    }
  }

  void _generateTargetNumber() {
    final Random random = Random();
    targetNumber = random.nextInt(899) + 101; // 101-999
  }

  void _onNumberTilePressed(int number) {
    if (!isTimerActive || _gameEnded || _waitingForResults) return;

    setState(() {
      if (selectedNumbers.contains(number)) {
        selectedNumbers.remove(number);
      } else {
        selectedNumbers.add(number);
      }
    });

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  void _onKeypadPressed(String key) {
    if (!isTimerActive || _gameEnded || _waitingForResults) return;

    setState(() {
      currentEquation += key;
      _validateEquation();
    });

    HapticFeedback.lightImpact();
  }

  void _onClearPressed() {
    if (_gameEnded || _waitingForResults) return;

    setState(() {
      currentEquation = '';
      selectedNumbers.clear();
      isEquationValid = false;
      errorMessage = null;
    });

    HapticFeedback.mediumImpact();
  }

  void _onConfirmPressed() {
    if (!isEquationValid || !isTimerActive || _gameEnded || _waitingForResults)
      return;

    _submitAnswer();
    HapticFeedback.heavyImpact();
  }

  void _validateEquation() {
    if (currentEquation.isEmpty) {
      isEquationValid = false;
      errorMessage = null;
      return;
    }

    // Basic validation - check if equation contains only valid characters
    RegExp validChars = RegExp(r'^[0-9+\-×÷()\s]+$');
    if (!validChars.hasMatch(currentEquation)) {
      isEquationValid = false;
      errorMessage = 'Caracteres no válidos en la ecuación';
      return;
    }

    // Check if numbers used are available
    List<String> numbersInEquation = currentEquation
        .replaceAll(RegExp(r'[+\-×÷()\s]'), ' ')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .toList();
    List<int> usedNumbers = [];

    try {
      for (String numStr in numbersInEquation) {
        int num = int.parse(numStr);
        usedNumbers.add(num);
      }

      // Check if all used numbers are available
      List<int> tempAvailable = List.from(availableNumbers);
      for (int num in usedNumbers) {
        if (tempAvailable.contains(num)) {
          tempAvailable.remove(num);
        } else {
          isEquationValid = false;
          errorMessage = 'Número \$num no disponible o ya usado';
          return;
        }
      }

      isEquationValid = true;
      errorMessage = null;
    } catch (e) {
      isEquationValid = false;
      errorMessage = 'Formato de ecuación inválido';
    }
  }

  int _evaluateEquation(String equation) {
    try {
      // Simple evaluation - replace symbols and calculate
      String processedEquation =
          equation.replaceAll('×', '*').replaceAll('÷', '/');

      // This is a simplified evaluation - in a real app, you'd use a proper expression parser
      // For demo purposes, we'll return a mock result
      return targetNumber - Random().nextInt(20) + 10;
    } catch (e) {
      return 0;
    }
  }

  void _submitAnswer() {
    int result = _evaluateEquation(currentEquation);
    int points = _calculatePoints(result);

    // Show scoring dialog
    _showScoringDialog(result, points);
  }

  int _calculatePoints(int result) {
    int difference = (result - targetNumber).abs();
    if (difference == 0) {
      return 10; // Exact match
    } else if (difference <= 5) {
      return 7; // Close match
    } else if (difference <= 10) {
      return 5; // Reasonable match
    } else {
      return 0; // No points
    }
  }

  void _showScoringDialog(int result, int points) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Resultado - $currentPlayer',
            style: AppTheme.lightTheme.textTheme.titleLarge,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tu resultado: $result',
                style: AppTheme.lightTheme.textTheme.bodyLarge,
              ),
              Text(
                'Objetivo: $targetNumber',
                style: AppTheme.lightTheme.textTheme.bodyLarge,
              ),
              SizedBox(height: 2.h),
              Text(
                'Puntos obtenidos: $points',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _proceedToNextRound();
              },
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );
  }

  void _proceedToNextRound() {
    // Navigate to next screen (Letras round or score display)
    Navigator.pushNamed(context, '/letras-round-screen');
  }

  void _onTimerComplete() {
    setState(() {
      isTimerActive = false;
      _gameEnded = true;
      _waitingForResults = true;
    });

    _showResultInputDialog();
  }

  void _showResultInputDialog() {
    String inputResult = '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Ingresa tu resultado - ${_players[_currentPlayerIndex]}',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Objetivo: $targetNumber',
                    style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      inputResult = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Tu resultado',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    final result = int.tryParse(inputResult);
                    if (result != null) {
                      _playerResults[_players[_currentPlayerIndex]] = result;
                      Navigator.of(context).pop();

                      if (_currentPlayerIndex < _players.length - 1) {
                        // Next player's turn
                        setState(() {
                          _currentPlayerIndex++;
                        });
                        _showResultInputDialog();
                      } else {
                        // All players entered results, determine winner
                        _determineWinnerAndShowOperations();
                      }
                    }
                  },
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _determineWinnerAndShowOperations() {
    // Find the closest result to target
    String? closestPlayer;
    int? closestResult;
    int smallestDifference = 999999;

    _playerResults.forEach((player, result) {
      if (result != null) {
        int difference = (result - targetNumber).abs();
        if (difference < smallestDifference) {
          smallestDifference = difference;
          closestPlayer = player;
          closestResult = result;
        }
      }
    });

    if (closestPlayer != null) {
      setState(() {
        _winnerPlayer = closestPlayer!;
        _needsOperationDescription = true;
      });

      _showOperationInputDialog();
    }
  }

  void _showOperationInputDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            '¡Felicidades $_winnerPlayer!',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tu resultado fue el más cercano al objetivo.',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 2.h),
              Text(
                'Describe las operaciones que realizaste:',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              SizedBox(height: 1.h),
              TextField(
                maxLines: 3,
                onChanged: (value) {
                  _operationDescription = value;
                },
                decoration: const InputDecoration(
                  labelText: 'Ejemplo: 100 + 75 - 50 + 25 = 150',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showFinalResults();
              },
              child: const Text('Continuar'),
            ),
          ],
        );
      },
    );
  }

  void _showFinalResults() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Resultados de la ronda'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Objetivo: $targetNumber'),
              SizedBox(height: 1.h),
              ..._playerResults.entries.map((entry) {
                final isWinner = entry.key == _winnerPlayer;
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.5.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: TextStyle(
                            fontWeight:
                                isWinner ? FontWeight.bold : FontWeight.normal,
                            color: isWinner
                                ? AppTheme.lightTheme.colorScheme.primary
                                : null,
                          ),
                        ),
                      ),
                      if (isWinner) const Icon(Icons.star, color: Colors.amber),
                    ],
                  ),
                );
              }).toList(),
              if (_operationDescription.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  'Operaciones de $_winnerPlayer:',
                  style: AppTheme.lightTheme.textTheme.titleSmall,
                ),
                Text(_operationDescription),
              ],
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _proceedToNextRound();
              },
              child: const Text('Continuar al siguiente juego'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Cifras y Letras - Ronda $currentRound',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        elevation: 4.0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(2.w),
            child: Column(
              children: [
                // Current player and timer row
                if (!_waitingForResults && !_gameEnded)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 1.h),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Text(
                            'Turno: $currentPlayer',
                            style: AppTheme.lightTheme.textTheme.titleLarge
                                ?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      CountdownTimerWidget(
                        initialSeconds: 40,
                        onTimerComplete: _onTimerComplete,
                      ),
                    ],
                  ),

                if (_waitingForResults)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primaryContainer
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      '⏱️ Tiempo terminado - Ingresando resultados...',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                SizedBox(height: 2.h),

                // Target number display
                TargetDisplayWidget(targetNumber: targetNumber),

                SizedBox(height: 2.h),

                // Available numbers
                Container(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  child: Column(
                    children: [
                      Text(
                        'Números disponibles:',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: availableNumbers.map((number) {
                          return NumberTileWidget(
                            number: number,
                            isSelected: selectedNumbers.contains(number),
                            onTap: () => _onNumberTilePressed(number),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 2.h),

                // Equation input
                EquationInputWidget(
                  equation: currentEquation,
                  isValid: isEquationValid,
                  errorMessage: errorMessage,
                ),

                SizedBox(height: 2.h),

                // Numeric keypad
                NumericKeypadWidget(
                  onKeyPressed: _onKeypadPressed,
                  onClear: _onClearPressed,
                  onConfirm: _onConfirmPressed,
                  canConfirm:
                      isEquationValid && isTimerActive && !_waitingForResults,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
