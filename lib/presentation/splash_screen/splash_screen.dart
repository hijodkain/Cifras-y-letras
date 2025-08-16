import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _loadingAnimationController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _loadingOpacityAnimation;

  bool _isLoading = true;
  String _loadingText = "Cargando...";
  double _loadingProgress = 0.0;
  bool _hasError = false;

  // Mock dictionary data for initialization
  final List<String> _mockDictionaryWords = [
    "casa",
    "perro",
    "gato",
    "mesa",
    "silla",
    "libro",
    "agua",
    "fuego",
    "tierra",
    "cielo",
    "amor",
    "vida",
    "tiempo",
    "mundo",
    "persona",
    "trabajo",
    "familia",
    "amigo",
    "ciudad",
    "país",
    "música",
    "arte",
    "historia",
    "ciencia",
    "naturaleza",
    "montaña",
    "océano",
    "bosque",
    "flor",
    "árbol",
    "sol",
    "luna",
    "estrella",
    "viento",
    "lluvia",
    "nieve",
    "calor",
    "frío",
    "luz",
    "sombra",
    "color",
    "sonido",
    "silencio",
    "movimiento",
    "quietud",
    "fuerza",
    "debilidad",
    "altura",
    "profundidad",
    "anchura",
    "longitud",
    "peso",
    "velocidad",
    "lentitud"
  ];

  // Spanish letter frequency distribution
  final Map<String, double> _spanishLetterFrequency = {
    'A': 12.53,
    'E': 13.68,
    'I': 6.25,
    'O': 8.68,
    'U': 3.93,
    'B': 1.42,
    'C': 4.68,
    'D': 5.86,
    'F': 0.69,
    'G': 1.01,
    'H': 0.70,
    'J': 0.44,
    'K': 0.02,
    'L': 4.97,
    'M': 3.15,
    'N': 6.71,
    'Ñ': 0.31,
    'P': 2.51,
    'Q': 0.88,
    'R': 6.87,
    'S': 7.98,
    'T': 4.63,
    'V': 0.90,
    'W': 0.02,
    'X': 0.22,
    'Y': 0.90,
    'Z': 0.52
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeApp();
  }

  void _initializeAnimations() {
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _loadingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.elasticOut,
    ));

    _loadingOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingAnimationController,
      curve: Curves.easeInOut,
    ));

    // Start logo animation
    _logoAnimationController.forward();

    // Start loading animation after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _loadingAnimationController.repeat(reverse: true);
      }
    });
  }

  Future<void> _initializeApp() async {
    try {
      // Set landscape orientation lock
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      // Hide status bar for full-screen experience
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

      // Simulate dictionary loading with progress updates
      await _loadDictionary();

      // Simulate game assets caching
      await _cacheGameAssets();

      // Simulate letter frequency distribution preparation
      await _prepareLetterDistribution();

      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadingText = "¡Listo para jugar!";
        });

        // Navigate to home screen after successful loading
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/home-screen');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _loadingText = "Error al cargar. Toca para reintentar.";
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadDictionary() async {
    setState(() {
      _loadingText = "Cargando diccionario RAE...";
      _loadingProgress = 0.0;
    });

    // Simulate loading dictionary words with progress
    for (int i = 0; i < _mockDictionaryWords.length; i++) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() {
          _loadingProgress = (i + 1) / _mockDictionaryWords.length * 0.6;
        });
      }
    }
  }

  Future<void> _cacheGameAssets() async {
    setState(() {
      _loadingText = "Preparando recursos del juego...";
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      setState(() {
        _loadingProgress = 0.8;
      });
    }
  }

  Future<void> _prepareLetterDistribution() async {
    setState(() {
      _loadingText = "Configurando distribución de letras...";
    });

    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() {
        _loadingProgress = 1.0;
      });
    }
  }

  void _retryInitialization() {
    setState(() {
      _hasError = false;
      _isLoading = true;
      _loadingProgress = 0.0;
      _loadingText = "Cargando...";
    });
    _initializeApp();
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _loadingAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.lightTheme.colorScheme.primary,
              AppTheme.lightTheme.colorScheme.primaryContainer,
              AppTheme.lightTheme.colorScheme.secondary,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo section
              Expanded(
                flex: 3,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _logoScaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _logoScaleAnimation.value,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Game show logo
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    "CIFRAS",
                                    style: AppTheme
                                        .lightTheme.textTheme.headlineLarge
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 4,
                                      fontSize: 6.sp,
                                    ),
                                  ),
                                  Text(
                                    "Y",
                                    style: AppTheme
                                        .lightTheme.textTheme.titleLarge
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.secondary,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 4.sp,
                                    ),
                                  ),
                                  Text(
                                    "LETRAS",
                                    style: AppTheme
                                        .lightTheme.textTheme.headlineLarge
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 4,
                                      fontSize: 6.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              "El Juego de la Televisión",
                              style: AppTheme.lightTheme.textTheme.titleMedium
                                  ?.copyWith(
                                color:
                                    AppTheme.lightTheme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Loading section
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_isLoading && !_hasError) ...[
                      // Loading progress bar
                      Container(
                        width: 60.w,
                        height: 0.8.h,
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.onPrimary
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _loadingProgress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.onPrimary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 2.h),

                      // Loading indicator
                      AnimatedBuilder(
                        animation: _loadingOpacityAnimation,
                        builder: (context, child) {
                          return Opacity(
                            opacity: _loadingOpacityAnimation.value,
                            child: SizedBox(
                              width: 6.w,
                              height: 6.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.lightTheme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 2.h),
                    ],

                    // Loading text or error message
                    GestureDetector(
                      onTap: _hasError ? _retryInitialization : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.h,
                        ),
                        decoration: _hasError
                            ? BoxDecoration(
                                color: AppTheme.lightTheme.colorScheme.error
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppTheme.lightTheme.colorScheme.error,
                                  width: 1,
                                ),
                              )
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_hasError) ...[
                              CustomIconWidget(
                                iconName: 'refresh',
                                color: AppTheme.lightTheme.colorScheme.error,
                                size: 20,
                              ),
                              SizedBox(width: 2.w),
                            ],
                            Flexible(
                              child: Text(
                                _loadingText,
                                style: AppTheme.lightTheme.textTheme.bodyLarge
                                    ?.copyWith(
                                  color: _hasError
                                      ? AppTheme.lightTheme.colorScheme.error
                                      : AppTheme
                                          .lightTheme.colorScheme.onPrimary,
                                  fontWeight: FontWeight.w400,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_loadingProgress > 0 &&
                        _loadingProgress < 1 &&
                        !_hasError) ...[
                      SizedBox(height: 1.h),
                      Text(
                        "${(_loadingProgress * 100).toInt()}%",
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onPrimary
                              .withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
