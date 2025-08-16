import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/countdown_timer_widget.dart';
import './widgets/letter_tiles_widget.dart';
import './widgets/spanish_keyboard_widget.dart';
import './widgets/vowel_selection_widget.dart';
import './widgets/word_input_widget.dart';

class LetrasRoundScreen extends StatefulWidget {
  const LetrasRoundScreen({Key? key}) : super(key: key);

  @override
  State<LetrasRoundScreen> createState() => _LetrasRoundScreenState();
}

class _LetrasRoundScreenState extends State<LetrasRoundScreen> {
  // Game state variables
  String _currentPlayer = 'Jugador 1';
  int _currentRound = 1;
  bool _vowelSelectionComplete = false;
  List<String> _selectedVowels = [];
  List<String> _gameLetters = [];
  String _currentWord = '';
  bool _timerActive = false;
  bool _roundComplete = false;

  // New variables for updated game mechanics
  bool _gameEnded = false;
  bool _waitingForWordLengths = false;
  Map<String, int?> _playerWordLengths = {'Jugador 1': null, 'Jugador 2': null};
  int _currentPlayerIndex = 0;
  List<String> _players = ['Jugador 1', 'Jugador 2'];
  bool _needsWordValidation = false;
  String _playerWithMostLetters = '';
  String _submittedWord = '';

  // Spanish consonants with frequency distribution
  final List<String> _spanishConsonants = [
    'B',
    'C',
    'C',
    'D',
    'D',
    'F',
    'G',
    'H',
    'J',
    'K',
    'L',
    'L',
    'L',
    'M',
    'M',
    'N',
    'N',
    'N',
    'Ñ',
    'P',
    'P',
    'Q',
    'R',
    'R',
    'R',
    'R',
    'S',
    'S',
    'S',
    'T',
    'T',
    'T',
    'V',
    'W',
    'X',
    'Y',
    'Z'
  ];

  // Spanish vowels
  final List<String> _spanishVowels = ['A', 'E', 'I', 'O', 'U'];

  // Mock Spanish RAE dictionary for validation
  final Set<String> _spanishDictionary = {
    'CASA',
    'PERRO',
    'GATO',
    'MESA',
    'SILLA',
    'LIBRO',
    'AGUA',
    'FUEGO',
    'TIERRA',
    'AIRE',
    'AMOR',
    'VIDA',
    'MUERTE',
    'TIEMPO',
    'ESPACIO',
    'MUNDO',
    'PERSONA',
    'TRABAJO',
    'DINERO',
    'FAMILIA',
    'AMIGO',
    'CIUDAD',
    'PAIS',
    'HISTORIA',
    'MUSICA',
    'ARTE',
    'CIENCIA',
    'NATURA',
    'ANIMAL',
    'PLANTA',
    'FLOR',
    'ARBOL',
    'MONTAÑA',
    'RIO',
    'MAR',
    'CIELO',
    'SOL',
    'LUNA',
    'ESTRELLA',
    'DIA',
    'NOCHE',
    'AÑO',
    'MES',
    'SEMANA',
    'HORA',
    'MINUTO',
    'SEGUNDO',
    'GRANDE',
    'PEQUEÑO',
    'ALTO',
    'BAJO',
    'LARGO',
    'CORTO',
    'ANCHO',
    'ESTRECHO',
    'GORDO',
    'DELGADO',
    'FUERTE',
    'DEBIL',
    'RAPIDO',
    'LENTO',
    'CALIENTE',
    'FRIO',
    'NUEVO',
    'VIEJO',
    'JOVEN',
    'BUENO',
    'MALO',
    'BONITO',
    'FEO',
    'FACIL',
    'DIFICIL',
    'RICO',
    'POBRE',
    'FELIZ',
    'TRISTE',
    'ALEGRE',
    'ENFERMO',
    'SANO',
    'CANSADO',
    'DESPIERTO',
    'DORMIDO',
    'HAMBRIENTO',
    'SED',
    'LLENO',
    'VACIO',
    'LIMPIO',
    'SUCIO',
    'ORDEN',
    'CAOS',
    'PAZ',
    'GUERRA',
    'SILENCIO',
    'RUIDO',
    'LUZ',
    'OSCURIDAD',
    'PALABRA',
    'PALABRAS',
    'LETRA',
    'LETRAS',
    'JUEGO',
    'JUEGOS',
    'TIEMPO',
    'RONDA',
    'RONDAS',
    'PUNTO',
    'PUNTOS',
    'GANADOR',
    'GANADORES'
  };

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _initializeGameData();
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

  void _initializeGameData() {
    // Get game data passed from previous screen or use defaults
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _currentPlayer = args['currentPlayer'] ?? 'Jugador 1';
      _currentRound = args['currentRound'] ?? 1;
    }
  }

  void _onVowelCountSelected(int vowelCount) {
    _generateRandomVowelsAndLetters(vowelCount);
    setState(() {
      _vowelSelectionComplete = true;
      _timerActive = true;
    });

    // Provide haptic feedback
    HapticFeedback.mediumImpact();
  }

  void _generateRandomVowelsAndLetters(int vowelCount) {
    final random = Random();
    final letters = <String>[];

    // Generate random vowels
    _selectedVowels.clear();
    for (int i = 0; i < vowelCount; i++) {
      final randomVowel = _spanishVowels[random.nextInt(_spanishVowels.length)];
      _selectedVowels.add(randomVowel);
      letters.add(randomVowel);
    }

    // Add random consonants to make 9 letters total
    final consonantsNeeded = 9 - vowelCount;
    final availableConsonants = List<String>.from(_spanishConsonants);

    for (int i = 0; i < consonantsNeeded; i++) {
      final randomIndex = random.nextInt(availableConsonants.length);
      letters.add(availableConsonants[randomIndex]);
    }

    // Shuffle the letters
    letters.shuffle(random);

    setState(() {
      _gameLetters = letters;
    });
  }

  void _onKeyPressed(String letter) {
    if (!_timerActive || _roundComplete || _gameEnded || _waitingForWordLengths)
      return;

    final letterCount = _gameLetters.where((l) => l == letter).length;
    final usedCount =
        _currentWord.split('').where((l) => l.toUpperCase() == letter).length;

    if (letterCount > usedCount) {
      setState(() {
        _currentWord += letter.toLowerCase();
      });
      HapticFeedback.lightImpact();
    }
  }

  void _onBackspace() {
    if (!_timerActive ||
        _roundComplete ||
        _currentWord.isEmpty ||
        _gameEnded ||
        _waitingForWordLengths) return;

    setState(() {
      _currentWord = _currentWord.substring(0, _currentWord.length - 1);
    });
    HapticFeedback.lightImpact();
  }

  void _onClear() {
    if (!_timerActive || _roundComplete || _gameEnded || _waitingForWordLengths)
      return;

    setState(() {
      _currentWord = '';
    });
    HapticFeedback.mediumImpact();
  }

  void _onWordSubmit(String word) {
    if (!_timerActive || _roundComplete || _gameEnded || _waitingForWordLengths)
      return;

    final isValidWord = _spanishDictionary.contains(word.toUpperCase());

    setState(() {
      _timerActive = false;
      _roundComplete = true;
    });

    HapticFeedback.heavyImpact();

    // Navigate to score display with results
    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.pushNamed(
        context,
        '/score-display-screen',
        arguments: {
          'currentPlayer': _currentPlayer,
          'currentRound': _currentRound,
          'submittedWord': word.toUpperCase(),
          'isValidWord': isValidWord,
          'wordLength': word.length,
          'gameLetters': _gameLetters,
          'isLetrasRound': true,
        },
      );
    });
  }

  void _onTimerComplete() {
    if (_roundComplete || _gameEnded) return;

    setState(() {
      _timerActive = false;
      _gameEnded = true;
      _waitingForWordLengths = true;
    });

    HapticFeedback.heavyImpact();
    _showWordLengthInputDialog();
  }

  void _showWordLengthInputDialog() {
    String inputLength = '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Número de letras - ${_players[_currentPlayerIndex]}',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ingresa cuántas letras tiene tu palabra',
                    style: AppTheme.lightTheme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: 2.h),
                  TextField(
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      inputLength = value;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Número de letras',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    final length = int.tryParse(inputLength);
                    if (length != null && length > 0 && length <= 9) {
                      _playerWordLengths[_players[_currentPlayerIndex]] =
                          length;
                      Navigator.of(context).pop();

                      if (_currentPlayerIndex < _players.length - 1) {
                        // Next player's turn
                        setState(() {
                          _currentPlayerIndex++;
                        });
                        _showWordLengthInputDialog();
                      } else {
                        // All players entered lengths, determine who has the most letters
                        _determinePlayerWithMostLetters();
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

  void _determinePlayerWithMostLetters() {
    // Find player with most letters
    String? playerWithMost;
    int maxLetters = 0;
    bool isTie = false;

    _playerWordLengths.forEach((player, length) {
      if (length != null) {
        if (length > maxLetters) {
          maxLetters = length;
          playerWithMost = player;
          isTie = false;
        } else if (length == maxLetters && length > 0) {
          isTie = true;
        }
      }
    });

    if (playerWithMost != null && !isTie) {
      setState(() {
        _playerWithMostLetters = playerWithMost!;
        _needsWordValidation = true;
      });

      _showWordValidationDialog();
    } else {
      // Handle tie or no valid words
      _showFinalResults();
    }
  }

  void _showWordValidationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            '¡Felicidades $_playerWithMostLetters!',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tienes el mayor número de letras.',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              SizedBox(height: 2.h),
              Text(
                'Escribe tu palabra para validarla:',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              SizedBox(height: 1.h),
              TextField(
                onChanged: (value) {
                  _submittedWord = value.toUpperCase();
                },
                decoration: const InputDecoration(
                  labelText: 'Tu palabra',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _validateWordAndShowResults();
              },
              child: const Text('Validar palabra'),
            ),
          ],
        );
      },
    );
  }

  void _validateWordAndShowResults() {
    final isValidWord = _spanishDictionary.contains(_submittedWord);
    final expectedLength = _playerWordLengths[_playerWithMostLetters] ?? 0;
    final actualLength = _submittedWord.length;

    // Check if word uses only available letters
    bool usesValidLetters = true;
    if (isValidWord && actualLength == expectedLength) {
      List<String> tempGameLetters = List.from(_gameLetters);
      for (String letter in _submittedWord.split('')) {
        if (tempGameLetters.contains(letter)) {
          tempGameLetters.remove(letter);
        } else {
          usesValidLetters = false;
          break;
        }
      }
    }

    final isCompletelyValid =
        isValidWord && actualLength == expectedLength && usesValidLetters;

    _showWordValidationResults(isCompletelyValid);
  }

  void _showWordValidationResults(bool isValid) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            isValid ? '✅ Palabra Válida' : '❌ Palabra Inválida',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: isValid ? Colors.green : Colors.red,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Palabra: $_submittedWord'),
              Text('Letras: ${_submittedWord.length}'),
              SizedBox(height: 1.h),
              if (isValid)
                Text(
                  '¡La palabra existe en el diccionario RAE y usa las letras correctas!',
                  style: TextStyle(color: Colors.green),
                )
              else
                Text(
                  'La palabra no es válida, no existe en el diccionario, no tiene el número correcto de letras, o no usa solo las letras disponibles.',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showFinalResults();
              },
              child: const Text('Ver resultados'),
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
              Text('Letras disponibles: ${_gameLetters.join(', ')}'),
              SizedBox(height: 1.h),
              ..._playerWordLengths.entries.map((entry) {
                final hasMaxLetters = entry.key == _playerWithMostLetters;
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.5.h),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${entry.key}: ${entry.value} letras',
                          style: TextStyle(
                            fontWeight: hasMaxLetters
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: hasMaxLetters
                                ? AppTheme.lightTheme.colorScheme.primary
                                : null,
                          ),
                        ),
                      ),
                      if (hasMaxLetters)
                        const Icon(Icons.star, color: Colors.amber),
                    ],
                  ),
                );
              }).toList(),
              if (_submittedWord.isNotEmpty) ...[
                SizedBox(height: 2.h),
                Text(
                  'Palabra de $_playerWithMostLetters: $_submittedWord',
                  style: AppTheme.lightTheme.textTheme.titleSmall,
                ),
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

  void _proceedToNextRound() {
    Navigator.pushNamed(context, '/score-display-screen', arguments: {
      'currentPlayer': _currentPlayer,
      'currentRound': _currentRound,
      'gameLetters': _gameLetters,
      'playerWordLengths': _playerWordLengths,
      'playerWithMostLetters': _playerWithMostLetters,
      'submittedWord': _submittedWord,
      'isLetrasRound': true,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Cifras y Letras',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        elevation: 4,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header with player and round info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer
                    .withValues(alpha: 0.1),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Turno actual:',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _currentPlayer,
                        style:
                            AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.secondary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Ronda $_currentRound de 8',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Main game content
            Expanded(
              child: !_vowelSelectionComplete
                  ? VowelSelectionWidget(
                      onVowelCountSelected: _onVowelCountSelected,
                    )
                  : SingleChildScrollView(
                      child: Column(
                        children: [
                          if (_waitingForWordLengths)
                            Container(
                              width: double.infinity,
                              margin: EdgeInsets.all(2.w),
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: AppTheme
                                    .lightTheme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Text(
                                '⏱️ Tiempo terminado - Ingresando número de letras...',
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                          SizedBox(height: 2.h),

                          // Timer
                          if (_timerActive && !_waitingForWordLengths)
                            CountdownTimerWidget(
                              initialSeconds: 30,
                              onTimerComplete: _onTimerComplete,
                              startImmediately: true,
                            ),

                          // Letter tiles
                          LetterTilesWidget(
                            letters: _gameLetters,
                            showAnimation: true,
                          ),

                          SizedBox(height: 2.h),

                          // Word input
                          if (!_waitingForWordLengths)
                            WordInputWidget(
                              currentWord: _currentWord,
                              availableLetters: _gameLetters,
                              onWordSubmit: _onWordSubmit,
                              isTimerActive: _timerActive,
                            ),

                          SizedBox(height: 2.h),

                          // Spanish keyboard
                          if (!_waitingForWordLengths)
                            SpanishKeyboardWidget(
                              onKeyPressed: _onKeyPressed,
                              onBackspace: _onBackspace,
                              onClear: _onClear,
                              availableLetters: _gameLetters,
                              currentWord: _currentWord,
                            ),

                          SizedBox(height: 2.h),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
