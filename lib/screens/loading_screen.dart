import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'home_screen.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _rotationController;
  late AnimationController _textController;
  late AnimationController _pulseController;
  late AnimationController _waveController;
  
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;
  
  String _displayText = '';
  final String _fullText = 'Sistem Pendukung Keputusan';
  int _textIndex = 0;
  Timer? _textTimer;
  Timer? _pulseTimer;
  Timer? _waveTimer;

  // Loading progress
  double _loadingProgress = 0.0;

  @override
  void initState() {
    super.initState();
    
    // Main animation controller
    _mainController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Rotation animation controller
    _rotationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    // Text animation controller
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Pulse animation controller
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Wave animation controller
    _waveController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Setup animations
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _startAnimations();
  }

  void _startAnimations() {
    _mainController.forward();
    
    // Start rotation after main animation
    Timer(const Duration(milliseconds: 500), () {
      _rotationController.repeat();
    });

    // Start text typing animation
    Timer(const Duration(seconds: 1), () {
      _startTextAnimation();
    });

    // Start pulse animation
    Timer(const Duration(seconds: 2), () {
      _startPulseAnimation();
    });

    // Start wave animation
    Timer(const Duration(seconds: 1), () {
      _startWaveAnimation();
    });

    // Start loading progress
    _startLoadingProgress();

    // Navigate to home screen
    Timer(const Duration(seconds: 5), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  void _startTextAnimation() {
    _textTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (_textIndex < _fullText.length) {
        setState(() {
          _displayText = _fullText.substring(0, _textIndex + 1);
          _textIndex++;
        });
      } else {
        timer.cancel();
        // Add blinking cursor effect
        _addBlinkingCursor();
      }
    });
  }

  void _addBlinkingCursor() {
    bool showCursor = true;
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted) {
        setState(() {
          _displayText = showCursor ? '$_fullText|' : _fullText;
          showCursor = !showCursor;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _startPulseAnimation() {
    _pulseTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _pulseController.forward().then((_) {
        _pulseController.reverse();
      });
    });
  }

  void _startWaveAnimation() {
    _waveTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _waveController.forward().then((_) {
        _waveController.reverse();
      });
    });
  }

  void _startLoadingProgress() {
    Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (mounted && _loadingProgress < 1.0) {
        setState(() {
          _loadingProgress += 0.02;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _rotationController.dispose();
    _textController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    _textTimer?.cancel();
    _pulseTimer?.cancel();
    _waveTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1976D2), // Blue
              Color(0xFF42A5F5), // Light Blue
              Color(0xFF64B5F6), // Lighter Blue
              Color(0xFF90CAF9), // Very Light Blue
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles
            ...List.generate(20, (index) => _buildParticle(index)),
            
            // Wave effect
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildWaveEffect(),
            ),
            
            // Main content
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  _mainController,
                  _rotationController,
                  _pulseController,
                ]),
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Logo container with rotation and pulse
                          Transform.rotate(
                            angle: _rotationAnimation.value * 2 * 3.14159,
                            child: ScaleTransition(
                              scale: _pulseAnimation,
                              child: Container(
                                padding: const EdgeInsets.all(25),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.3),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.analytics_outlined,
                                  size: 80,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          
                          // App title with glow effect
                          Container(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.5),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Text(
                              'SMART',
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 12,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(2, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Animated subtitle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _displayText,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white70,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          
                          // Method description
                          const Text(
                            'Metode Simple Multi-Attribute Rating Technique',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white60,
                              letterSpacing: 0.5,
                              fontWeight: FontWeight.w300,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 60),
                          
                          // Enhanced progress indicator with dots
                          _buildLoadingIndicator(),
                          const SizedBox(height: 20),
                          
                          // Loading text
                          const Text(
                            'Memuat sistem keputusan...',
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticle(int index) {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        final random = (index * 123) % 100;
        final x = (random / 100) * MediaQuery.of(context).size.width;
        final y = ((index * 456) % 100) * MediaQuery.of(context).size.height / 100;
        final opacity = (0.3 + (index % 3) * 0.2) * _fadeAnimation.value;
        
        return Positioned(
          left: x,
          top: y,
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(opacity),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveEffect() {
    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(MediaQuery.of(context).size.width, 100),
          painter: WavePainter(
            animation: _waveAnimation,
            color: Colors.white.withOpacity(0.1),
          ),
        );
      },
    );
  }

  Widget _buildLoadingIndicator() {
    return Column(
      children: [
        // Progress bar
        Container(
          width: 200,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(2),
          ),
          child: LinearProgressIndicator(
            value: _loadingProgress,
            backgroundColor: Colors.transparent,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15),
        
        // Animated dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                final delay = index * 0.2;
                final animation = Tween<double>(
                  begin: 0.0,
                  end: 1.0,
                ).animate(CurvedAnimation(
                  parent: _pulseController,
                  curve: Interval(delay, delay + 0.6, curve: Curves.easeInOut),
                ));
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8 + (animation.value * 4),
                  height: 8 + (animation.value * 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}

class WavePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  WavePainter({required this.animation, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final y1 = sin(animation.value * 2 * pi);
    final y2 = sin((animation.value * 2 * pi) + pi / 2);
    final y3 = sin((animation.value * 2 * pi) + pi);

    final startPointY = size.height * (0.5 + 0.3 * y1);
    final controlPoint1Y = size.height * (0.5 + 0.3 * y2);
    final controlPoint2Y = size.height * (0.5 + 0.3 * y3);
    final endPointY = size.height * (0.5 + 0.3 * y1);

    path.moveTo(0, startPointY);
    path.cubicTo(
      size.width * 0.25,
      controlPoint1Y,
      size.width * 0.75,
      controlPoint2Y,
      size.width,
      endPointY,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) => true;
}
