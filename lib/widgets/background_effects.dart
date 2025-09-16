import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedGradient extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final Duration duration;

  const AnimatedGradient({
    super.key,
    required this.child,
    required this.colors,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<AnimatedGradient> createState() => _AnimatedGradientState();
}

class _AnimatedGradientState extends State<AnimatedGradient>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: widget.colors,
              stops: [
                _animation.value * 0.5,
                (_animation.value + 0.5) % 1.0,
                (_animation.value + 1.0) % 1.0,
              ],
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

class AnimatedRadialGradient extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final Duration duration;

  const AnimatedRadialGradient({
    super.key,
    required this.child,
    required this.colors,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<AnimatedRadialGradient> createState() => _AnimatedRadialGradientState();
}

class _AnimatedRadialGradientState extends State<AnimatedRadialGradient>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(
                sin(_animation.value * 2 * pi),
                cos(_animation.value * 2 * pi),
              ),
              radius: 0.8 + _animation.value * 0.4,
              colors: widget.colors,
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}

class GeometricPattern extends StatefulWidget {
  final Widget child;
  final Color patternColor;
  final Duration duration;

  const GeometricPattern({
    super.key,
    required this.child,
    this.patternColor = Colors.white,
    this.duration = const Duration(seconds: 10),
  });

  @override
  State<GeometricPattern> createState() => _GeometricPatternState();
}

class _GeometricPatternState extends State<GeometricPattern>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: GeometricPatternPainter(
                animation: _animation.value,
                color: widget.patternColor,
              ),
            );
          },
        ),
      ],
    );
  }
}

class GeometricPatternPainter extends CustomPainter {
  final double animation;
  final Color color;

  GeometricPatternPainter({
    required this.animation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius =
        sqrt(size.width * size.width + size.height * size.height) / 2;

    // Draw rotating triangles
    for (int i = 0; i < 6; i++) {
      final angle = (i * pi / 3) + (animation * 2 * pi);
      final radius = maxRadius * 0.3;

      final points = [
        Offset(
          center.dx + radius * cos(angle),
          center.dy + radius * sin(angle),
        ),
        Offset(
          center.dx + radius * cos(angle + 2 * pi / 3),
          center.dy + radius * sin(angle + 2 * pi / 3),
        ),
        Offset(
          center.dx + radius * cos(angle + 4 * pi / 3),
          center.dy + radius * sin(angle + 4 * pi / 3),
        ),
      ];

      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);
      path.lineTo(points[1].dx, points[1].dy);
      path.lineTo(points[2].dx, points[2].dy);
      path.close();

      canvas.drawPath(path, paint);
    }

    // Draw expanding circles
    for (int i = 0; i < 3; i++) {
      final radius = maxRadius * 0.2 * (1 + animation + i * 0.3);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(GeometricPatternPainter oldDelegate) => true;
}

class WaveBackground extends StatefulWidget {
  final Widget child;
  final Color waveColor;
  final Duration duration;

  const WaveBackground({
    super.key,
    required this.child,
    this.waveColor = Colors.white,
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CustomPaint(
                size: Size(MediaQuery.of(context).size.width, 150),
                painter: WavePainter(
                  animation: _animation.value,
                  color: widget.waveColor,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class WavePainter extends CustomPainter {
  final double animation;
  final Color color;

  WavePainter({
    required this.animation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final path = Path();
    final y1 = sin(animation * 2 * pi);
    final y2 = sin((animation * 2 * pi) + pi / 2);
    final y3 = sin((animation * 2 * pi) + pi);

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

class ParticleBackground extends StatefulWidget {
  final Widget child;
  final int particleCount;
  final Color particleColor;
  final Duration duration;

  const ParticleBackground({
    super.key,
    required this.child,
    this.particleCount = 50,
    this.particleColor = Colors.white,
    this.duration = const Duration(seconds: 8),
  });

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final List<Offset> particles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    _initializeParticles();
    _controller.repeat();
  }

  void _initializeParticles() {
    particles.clear();
    for (int i = 0; i < widget.particleCount; i++) {
      particles.add(Offset(
        random.nextDouble(),
        random.nextDouble(),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: ParticleBackgroundPainter(
                particles: particles,
                animation: _animation.value,
                color: widget.particleColor,
              ),
            );
          },
        ),
      ],
    );
  }
}

class ParticleBackgroundPainter extends CustomPainter {
  final List<Offset> particles;
  final double animation;
  final Color color;

  ParticleBackgroundPainter({
    required this.particles,
    required this.animation,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];
      final x = particle.dx * size.width;
      final y = particle.dy * size.height + (animation * 100 * (i % 3 - 1));

      final paint = Paint()
        ..color = color.withOpacity(0.3)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x, y),
        2 + (i % 3) * 1.0,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ParticleBackgroundPainter oldDelegate) => true;
}
