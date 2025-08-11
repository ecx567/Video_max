import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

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
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _loadingOpacityAnimation;

  bool _isInitializing = true;
  String _initializationStatus = 'Iniciando VideoMax Pro...';
  double _initializationProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startInitialization();
  }

  void _setupAnimations() {
    // Logo animation controller
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Loading animation controller
    _loadingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Logo scale animation
    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.elasticOut,
    ));

    // Logo opacity animation
    _logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
    ));

    // Loading opacity animation
    _loadingOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _loadingAnimationController,
      curve: Curves.easeInOut,
    ));

    // Start logo animation
    _logoAnimationController.forward();
  }

  Future<void> _startInitialization() async {
    try {
      // Start loading animation after logo appears
      await Future.delayed(const Duration(milliseconds: 800));
      _loadingAnimationController.forward();

      // Step 1: Initialize video codecs
      await _initializeVideoCodecs();

      // Step 2: Request storage permissions
      await _requestStoragePermissions();

      // Step 3: Scan device storage
      await _scanDeviceStorage();

      // Step 4: Load user preferences
      await _loadUserPreferences();

      // Step 5: Prepare thumbnail cache
      await _prepareThumbnailCache();

      // Complete initialization
      setState(() {
        _isInitializing = false;
        _initializationStatus = '¡Listo para usar!';
        _initializationProgress = 1.0;
      });

      // Navigate to main app
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToMainApp();
    } catch (e) {
      _handleInitializationError(e);
    }
  }

  Future<void> _initializeVideoCodecs() async {
    setState(() {
      _initializationStatus = 'Configurando codecs de video...';
      _initializationProgress = 0.2;
    });

    // Simulate ExoPlayer setup and VLC fallback configuration
    await Future.delayed(const Duration(milliseconds: 600));

    setState(() {
      _initializationStatus = 'ExoPlayer configurado correctamente';
      _initializationProgress = 0.3;
    });
  }

  Future<void> _requestStoragePermissions() async {
    setState(() {
      _initializationStatus = 'Solicitando permisos de almacenamiento...';
      _initializationProgress = 0.4;
    });

    await Future.delayed(const Duration(milliseconds: 400));

    setState(() {
      _initializationStatus = 'Permisos concedidos';
      _initializationProgress = 0.5;
    });
  }

  Future<void> _scanDeviceStorage() async {
    setState(() {
      _initializationStatus = 'Escaneando videos en el dispositivo...';
      _initializationProgress = 0.6;
    });

    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _initializationStatus = 'Videos encontrados y catalogados';
      _initializationProgress = 0.8;
    });
  }

  Future<void> _loadUserPreferences() async {
    setState(() {
      _initializationStatus = 'Cargando preferencias del usuario...';
      _initializationProgress = 0.9;
    });

    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _prepareThumbnailCache() async {
    setState(() {
      _initializationStatus = 'Preparando caché de miniaturas...';
      _initializationProgress = 0.95;
    });

    await Future.delayed(const Duration(milliseconds: 400));
  }

  void _handleInitializationError(dynamic error) {
    setState(() {
      _isInitializing = false;
      _initializationStatus = 'Error durante la inicialización';
    });

    // Show error dialog and provide options
    _showErrorDialog();
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Error de Inicialización',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          'Hubo un problema al inicializar la aplicación. ¿Deseas intentar de nuevo?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToMainApp();
            },
            child: const Text('Continuar de todos modos'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _restartInitialization();
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  void _restartInitialization() {
    setState(() {
      _isInitializing = true;
      _initializationStatus = 'Reiniciando...';
      _initializationProgress = 0.0;
    });

    _startInitialization();
  }

  void _navigateToMainApp() {
    Navigator.pushReplacementNamed(context, '/main-navigation-hub');
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _loadingAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.black,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1A1A),
                Color(0xFF000000),
                Color(0xFF0D0D0D),
              ],
              stops: [0.0, 0.5, 1.0],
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
                      animation: _logoAnimationController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _logoOpacityAnimation.value,
                          child: Transform.scale(
                            scale: _logoScaleAnimation.value,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // App logo
                                Container(
                                  width: 25.w,
                                  height: 25.w,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4.w),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppTheme.lightTheme.colorScheme.primary,
                                        AppTheme.lightTheme.colorScheme.primary
                                            .withValues(alpha: 0.8),
                                        AppTheme
                                            .lightTheme.colorScheme.secondary,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme
                                            .lightTheme.colorScheme.primary
                                            .withValues(alpha: 0.3),
                                        blurRadius: 20,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: CustomIconWidget(
                                      iconName: 'play_arrow',
                                      color: Colors.white,
                                      size: 12.w,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 3.h),
                                // App name
                                Text(
                                  'VideoMax Pro',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                ),
                                SizedBox(height: 1.h),
                                // App tagline
                                Text(
                                  'Editor y Reproductor Profesional',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color:
                                            Colors.white.withValues(alpha: 0.7),
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Loading section
                Expanded(
                  flex: 1,
                  child: AnimatedBuilder(
                    animation: _loadingAnimationController,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _loadingOpacityAnimation.value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Loading progress bar
                            Container(
                              width: 60.w,
                              height: 0.5.h,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Stack(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 60.w * _initializationProgress,
                                    height: 0.5.h,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme
                                              .lightTheme.colorScheme.primary,
                                          AppTheme
                                              .lightTheme.colorScheme.secondary,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 2.h),
                            // Loading status text
                            Text(
                              _initializationStatus,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 1.h),
                            // Loading percentage
                            Text(
                              '${(_initializationProgress * 100).toInt()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.6),
                                  ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom section with version info
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Column(
                    children: [
                      Text(
                        'Versión 1.0.0',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.5),
                            ),
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Optimizado para dispositivos Samsung Galaxy A-series',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 10.sp,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
