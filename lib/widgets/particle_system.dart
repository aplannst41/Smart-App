import 'package:flutter/material.dart';
import 'dart:math';

class Particle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  double opacity;
  Color color;

  Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.opacity,
    required this.color,
  });

  void update(double deltaTime) {
    x += vx * deltaTime;
    y += vy * deltaTime;

    // Bounce off edges
    if (x <= 0 || x >= 400) vx = -vx;
    if (y <= 0 || y >= 800) vy = -vy;

    // Fade out over time
    opacity = (opacity - 0.001).clamp(0.0, 1.0);
  }
}

class ParticleSystem extends StatefulWidget {
  final int particleCount;
  final Color particleColor;
  final double animationSpeed;

  const ParticleSystem({
    super.key,
    this.particleCount = 50,
    this.particleColor = Colors.white,
    this.animationSpeed = 1.0,
  });

  @override
  State<ParticleSystem> createState() => _ParticleSystemState();
}

class _ParticleSystemState extends State<ParticleSystem>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Particle> particles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );

    _initializeParticles();
    _controller.repeat();
  }

  void _initializeParticles() {
    particles.clear();
    for (int i = 0; i < widget.particleCount; i++) {
      particles.add(Particle(
        x: random.nextDouble() * 400,
        y: random.nextDouble() * 800,
        vx: (random.nextDouble() - 0.5) * 50 * widget.animationSpeed,
        vy: (random.nextDouble() - 0.5) * 50 * widget.animationSpeed,
        size: random.nextDouble() * 4 + 1,
        opacity: random.nextDouble() * 0.5 + 0.3,
        color: widget.particleColor,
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Update particles
        for (var particle in particles) {
          particle.update(0.016); // 60 FPS
        }

        return CustomPaint(
          size: Size.infinite,
          painter: ParticlePainter(particles: particles),
        );
      },
    );
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;

  ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(particle.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(particle.x, particle.y),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}

class FloatingParticles extends StatefulWidget {
  final Widget child;
  final int particleCount;

  const FloatingParticles({
    super.key,
    required this.child,
    this.particleCount = 30,
  });

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Offset> particles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    );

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
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              size: Size.infinite,
              painter: FloatingParticlePainter(
                particles: particles,
                animation: _controller.value,
              ),
            );
          },
        ),
      ],
    );
  }
}

class FloatingParticlePainter extends CustomPainter {
  final List<Offset> particles;
  final double animation;

  FloatingParticlePainter({
    required this.particles,
    required this.animation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < particles.length; i++) {
      final particle = particles[i];
      final x = particle.dx * size.width;
      final y = particle.dy * size.height + (animation * 100 * (i % 3 - 1));

      final paint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x, y),
        2 + (i % 3) * 1.0,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(FloatingParticlePainter oldDelegate) => true;
}
